// SPDX-License-Identifier: GPL-3.0-or-later
// CJK / IME typing echo (2 Dec 2026, experimental trial skeleton).
//
// Why this exists: under macOS Input Method Kit (IMK) input modes such as Korean 2-Set/3-Set,
// Japanese Hiragana/Katakana, and Chinese Pinyin/Zhuyin, CGEventTap sees the physical Latin key
// (e.g. "g", "k", "s") before IMK composes or converts the syllable in the text field. Echoing
// the raw CGEvent character reads English letters instead of the composed CJK text, and
// Backspace during Hangul composition ("한" -> "하") reads the whole syllable as deleted even
// though only the trailing jamo was removed.
//
// How it works:
// - When the active keyboard input source is an input mode (`kTISTypeKeyboardInputMode`),
//   typing echo watches a bounded 80-UTF-16-unit window before the caret in the focused editable
//   control instead of echoing the raw CGEvent character.
// - Pure grapheme-cluster diffing handles CJK composition, Korean syllable splitting
//   ("한" -> "하느"), Backspace jamo decomposition ("한" -> "하"), Japanese/Chinese candidate
//   conversion ("にほん" -> "日本"), and word echo on space/punctuation/Return.
// - Non-IME layouts (ABC, Turkish, Russian, Arabic, etc.) bypass this completely.
// - Typed characters and field text are NEVER written to logs; only counts and transition kinds
//   are logged, matching TurnOver's privacy rules.
//
// Local Mac trial switches (no rebuild required):
// - Turn off IME echo for A/B comparison:
//     defaults write com.turnover.reader imeTypingEcho -bool false
// - Switch composition echo between live syllable updates (default) and committed-only:
//     defaults write com.turnover.reader imeEchoMode commitOnly
//     defaults delete com.turnover.reader imeEchoMode
import Foundation
import ApplicationServices
import Carbon
import TurnOverAX

/// How IME character echo speaks while a syllable or phrase is still composing.
nonisolated public enum IMECompositionEchoMode: String, Sendable {
    /// Speak each live composition update (e.g. "ㅎ" -> "하" -> "한" -> "느" -> "늘").
    case live
    /// Speak only text finalized before the active composition (quieter for fast typists).
    case commitOnly
}

/// A bounded snapshot of text immediately before the caret (UTF-16 offsets matching TextInfo).
nonisolated public struct IMEFieldSnapshot: Equatable, Sendable {
    public let caret: Int
    public let windowStart: Int
    public let textBeforeCaret: String

    public init(caret: Int, windowStart: Int, textBeforeCaret: String) {
        self.caret = caret
        self.windowStart = windowStart
        self.textBeforeCaret = textBeforeCaret
    }
}

/// Difference between two bounded pre-caret snapshots across a single typing or Backspace step.
nonisolated public enum IMEDiff: Equatable, Sendable {
    case unchanged
    case inserted(String)
    case replaced(removed: String, inserted: String)
    case deleted(String)
    case reset
}

/// What the IME echo policy decided to speak (or skip) for a transition.
nonisolated public struct IMEEchoDecision: Equatable, Sendable {
    public let spokenText: String?
    public let wordCompleted: String?
    public let endingDelimiter: Character?
    public let isDeletion: Bool
    /// Privacy-safe transition kind for Log.io; never contains user text.
    public let kindLabel: String

    public init(spokenText: String? = nil, wordCompleted: String? = nil, endingDelimiter: Character? = nil,
                isDeletion: Bool = false, kindLabel: String) {
        self.spokenText = spokenText
        self.wordCompleted = wordCompleted
        self.endingDelimiter = endingDelimiter
        self.isDeletion = isDeletion
        self.kindLabel = kindLabel
    }
}

public enum IMETypingEcho {
    /// Maximum UTF-16 units read before the caret so large documents are never fetched.
    nonisolated public static let windowUTF16Limit = 80
    /// Maximum UTF-16 caret jump treated as a single typing/conversion step (larger jumps reset).
    nonisolated public static let maxStepDeltaUTF16 = 32

    /// Test seam: forces IME detection on or off without touching macOS TIS state.
    package static var testOverrideIsIME: Bool?
    /// Test seam: forces composition echo mode without touching UserDefaults.
    package static var testOverrideMode: IMECompositionEchoMode?

    /// Enabled by default on this branch; set `defaults write com.turnover.reader imeTypingEcho -bool false` to compare.
    public static var isEnabled: Bool {
        if UserDefaults.standard.object(forKey: "imeTypingEcho") != nil {
            return UserDefaults.standard.bool(forKey: "imeTypingEcho")
        }
        return true
    }

    public static var compositionMode: IMECompositionEchoMode {
        if let override = testOverrideMode { return override }
        if let raw = UserDefaults.standard.string(forKey: "imeEchoMode"),
           let mode = IMECompositionEchoMode(rawValue: raw) {
            return mode
        }
        return .live
    }

    // MARK: - Hangul Jamo short spoken names

    // Apple's Korean voices often read standalone Hangul jamo with verbose Unicode names
    // ("한글 초성 기역", "한글 자모 ..."). Mapping single jamo scalars to standard short
    // Korean names matches NVDA and Sense Reader while leaving composed syllables untouched.
    nonisolated private static let choseongNames: [String] = [
        "기역", "쌍기역", "니은", "디귿", "쌍디귿", "리을", "미음", "비읍", "쌍비읍",
        "시옷", "쌍시옷", "이응", "지읒", "쌍지읒", "치읓", "키읔", "티읕", "피읖", "히읗",
    ]
    nonisolated private static let vowelNames: [String] = [
        "아", "애", "야", "얘", "어", "에", "여", "예", "오", "와", "왜",
        "외", "요", "우", "워", "웨", "위", "유", "으", "의", "이",
    ]
    nonisolated private static let jongseongNames: [String] = [
        "기역", "쌍기역", "기역시옷", "니은", "니은지읒", "니은히읗", "디귿", "리을",
        "리을기역", "리을미음", "리을비읍", "리을시옷", "리을티읕", "리을피읖", "리을히읗",
        "미음", "비읍", "비읍시옷", "시옷", "쌍시옷", "이응", "지읒", "치읓",
        "키읔", "티읕", "피읖", "히읗",
    ]
    nonisolated private static let compatConsonantNames: [String] = [
        "기역", "쌍기역", "기역시옷", "니은", "니은지읒", "니은히읗", "디귿", "쌍디귿", "리을",
        "리을기역", "리을미음", "리을비읍", "리을시옷", "리을티읕", "리을피읖", "리을히읗",
        "미음", "비읍", "쌍비읍", "비읍시옷", "시옷", "쌍시옷", "이응", "지읒", "쌍지읒",
        "치읓", "키읔", "티읕", "피읖", "히읗",
    ]

    /// Standard short Korean spoken name for a standalone Hangul jamo character, or nil for
    /// composed syllables (NFC or NFD) and non-jamo characters.
    nonisolated public static func hangulJamoName(for character: Character) -> String? {
        guard character.unicodeScalars.count == 1, let u = character.unicodeScalars.first?.value else { return nil }
        switch u {
        case 0x1100...0x1112: return choseongNames[Int(u - 0x1100)]
        case 0x1161...0x1175: return vowelNames[Int(u - 0x1161)]
        case 0x11A8...0x11C2: return jongseongNames[Int(u - 0x11A8)]
        case 0x3131...0x314E: return compatConsonantNames[Int(u - 0x3131)]
        case 0x314F...0x3163: return vowelNames[Int(u - 0x314F)]
        default: return nil
        }
    }

    // MARK: - Input source detection

    /// Pure check for whether a TIS input source type represents a composing input mode (CJK IMK).
    nonisolated public static func isInputMode(sourceType: String?, expectedModeType: String) -> Bool {
        guard let sourceType, !sourceType.isEmpty else { return false }
        return sourceType == expectedModeType
    }

    /// True when the active macOS keyboard input source is an input mode (Korean, Japanese, Chinese IMK, etc.).
    public static var isActiveInputMethod: Bool {
        if let override = testOverrideIsIME { return override }
        guard let src = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue(),
              let ptr = TISGetInputSourceProperty(src, kTISPropertyInputSourceType) else { return false }
        let sourceType = Unmanaged<CFString>.fromOpaque(ptr).takeUnretainedValue() as String
        return isInputMode(sourceType: sourceType, expectedModeType: kTISTypeKeyboardInputMode as String)
    }

    /// True when TurnOver should route typing echo through IME field observation instead of raw CGEvent characters.
    public static func shouldHandle(in obj: TurnOverObject) -> Bool {
        guard isEnabled, isActiveInputMethod else { return false }
        guard obj.hasNavigableText, !obj.states.contains(.readOnly) else { return false }
        guard obj.role != .passwordEdit, !Speech.typingIntoSecretField else { return false }
        return true
    }

    // MARK: - Pure diff & echo policy (CJK-agnostic)

    /// Computes the grapheme-cluster diff between two bounded pre-caret snapshots.
    nonisolated public static func diff(from previous: IMEFieldSnapshot, to current: IMEFieldSnapshot) -> IMEDiff {
        if previous == current { return .unchanged }
        if abs(current.caret - previous.caret) > maxStepDeltaUTF16 { return .reset }

        let oldText: String
        if current.windowStart == previous.windowStart {
            oldText = previous.textBeforeCaret
        } else if current.windowStart > previous.windowStart {
            let shift = current.windowStart - previous.windowStart
            guard let trimmed = dropLeadingUTF16(shift, from: previous.textBeforeCaret) else { return .reset }
            oldText = trimmed
        } else {
            // Window moved backward (caret moved left across window boundary, or unrelated edit).
            return .reset
        }

        let oldChars = Array(oldText)
        let newChars = Array(current.textBeforeCaret)
        var prefix = 0
        while prefix < oldChars.count, prefix < newChars.count, oldChars[prefix] == newChars[prefix] {
            prefix += 1
        }
        let removed = String(oldChars[prefix...])
        let inserted = String(newChars[prefix...])
        if removed.isEmpty && inserted.isEmpty { return .unchanged }
        if removed.isEmpty { return .inserted(inserted) }
        if inserted.isEmpty { return .deleted(removed) }
        return .replaced(removed: removed, inserted: inserted)
    }

    /// Decides what to speak for a single IME field diff, respecting character/word echo and keyboard style.
    nonisolated public static func decide(
        diff: IMEDiff,
        key: Character?,
        snapshot: IMEFieldSnapshot,
        wasBackspace: Bool,
        echoCharacters: Bool,
        echoWords: Bool,
        macStyle: Bool,
        mode: IMECompositionEchoMode = .live
    ) -> IMEEchoDecision {
        switch diff {
        case .unchanged:
            return IMEEchoDecision(kindLabel: "unchanged")
        case .reset:
            return IMEEchoDecision(kindLabel: "reset")

        case .deleted(let gone):
            if wasBackspace {
                return IMEEchoDecision(spokenText: gone, isDeletion: true, kindLabel: "deleted")
            }
            return IMEEchoDecision(kindLabel: "deleted")

        case .replaced(let removed, let inserted):
            if wasBackspace {
                // Hangul jamo decomposition on Backspace (e.g. "한" -> "하" -> "ㅎ"): speak the remaining syllable.
                let spoken = inserted.last.map(String.init) ?? inserted
                return IMEEchoDecision(spokenText: spoken, isDeletion: true, kindLabel: "decomposed")
            }
            // Check whether a word delimiter was committed together with a final composition update.
            if let last = inserted.last, isWordDelimiter(last), inserted.count >= 2 {
                let word = echoWords ? wordBeforeTrailingDelimiter(in: snapshot.textBeforeCaret) : nil
                let charEcho = characterEchoForDelimiter(last, wordEchoed: word != nil, echoCharacters: echoCharacters, macStyle: macStyle)
                return IMEEchoDecision(spokenText: charEcho, wordCompleted: word, endingDelimiter: last, kindLabel: "wordEnd")
            }
            if removed.count == 1 && inserted.count == 1 {
                // Single-syllable live composition update (e.g. "ㅎ" -> "하" -> "한").
                return IMEEchoDecision(spokenText: (echoCharacters && mode == .live) ? inserted : nil, kindLabel: "composed")
            }
            if removed.count == 1 && inserted.count == 2 {
                // Korean syllable boundary split (도깨비불, e.g. "한" -> "하느"):
                // first char is now committed; second char is the new active composition.
                let chars = Array(inserted)
                let chosen: String? = echoCharacters ? String(mode == .live ? chars[1] : chars[0]) : nil
                return IMEEchoDecision(spokenText: chosen, kindLabel: "split")
            }
            // Multi-character conversion (e.g. Japanese "にほん" -> "日本", Chinese "ni" -> "你").
            return IMEEchoDecision(spokenText: echoCharacters ? inserted : nil, kindLabel: "converted")

        case .inserted(let added):
            if let last = added.last, added.count == 1, isWordDelimiter(last) {
                let word = echoWords ? wordBeforeTrailingDelimiter(in: snapshot.textBeforeCaret) : nil
                let charEcho = characterEchoForDelimiter(last, wordEchoed: word != nil, echoCharacters: echoCharacters, macStyle: macStyle)
                return IMEEchoDecision(spokenText: charEcho, wordCompleted: word, endingDelimiter: last, kindLabel: "wordEnd")
            }
            if let key, isWordDelimiter(key), let last = added.last, isWordDelimiter(last) {
                let word = echoWords ? wordBeforeTrailingDelimiter(in: snapshot.textBeforeCaret) : nil
                let charEcho = characterEchoForDelimiter(last, wordEchoed: word != nil, echoCharacters: echoCharacters, macStyle: macStyle)
                return IMEEchoDecision(spokenText: charEcho, wordCompleted: word, endingDelimiter: last, kindLabel: "wordEnd")
            }
            // Pure insertion (e.g. "" -> "ㅎ", "한" -> "한ㄱ", "" -> "に", "日本" -> "日本語").
            // In commitOnly mode, defer single-character Hangul jamo/syllable starts until finalized.
            if mode == .commitOnly, added.count == 1, isHangulScalar(added) {
                return IMEEchoDecision(spokenText: nil, kindLabel: "inserted")
            }
            return IMEEchoDecision(spokenText: echoCharacters ? added : nil, kindLabel: "inserted")
        }
    }

    nonisolated private static func dropLeadingUTF16(_ units: Int, from s: String) -> String? {
        guard units >= 0 else { return nil }
        var remaining = units
        var idx = s.startIndex
        while remaining > 0, idx < s.endIndex {
            let next = s.index(after: idx)
            let width = s[idx..<next].utf16.count
            if width > remaining { return nil }
            remaining -= width
            idx = next
        }
        guard remaining == 0 else { return nil }
        return String(s[idx...])
    }

    nonisolated static func isWordDelimiter(_ ch: Character) -> Bool {
        if ch == " " || ch == "\u{a0}" || ch == "\t" || ch.isNewline { return true }
        return !ch.isLetter && !ch.isNumber && ch != "'" && ch != "’"
    }

    nonisolated private static func isHangulScalar(_ s: String) -> Bool {
        s.unicodeScalars.allSatisfy { u in
            (0x1100...0x11FF).contains(u.value)
                || (0x3130...0x318F).contains(u.value)
                || (0xAC00...0xD7AF).contains(u.value)
        }
    }

    nonisolated static func wordBeforeTrailingDelimiter(in text: String) -> String? {
        let chars = Array(text)
        guard !chars.isEmpty else { return nil }
        var end = chars.count
        while end > 0, isWordDelimiter(chars[end - 1]) { end -= 1 }
        var start = end
        while start > 0, !isWordDelimiter(chars[start - 1]) { start -= 1 }
        return start < end ? String(chars[start..<end]) : nil
    }

    nonisolated private static func characterEchoForDelimiter(
        _ delimiter: Character,
        wordEchoed: Bool,
        echoCharacters: Bool,
        macStyle: Bool
    ) -> String? {
        if delimiter == "\t" || delimiter.isNewline { return nil }
        if delimiter == " " || delimiter == "\u{a0}" {
            if wordEchoed && macStyle { return nil }
            return echoCharacters ? " " : nil
        }
        // Punctuation ending a word is echoed when either character echo or word echo is enabled,
        // matching Speech.speakTypedCharacter.
        return String(delimiter)
    }

    // MARK: - Live field observer (MainActor)

    private static var trackedElement: AXUIElement?
    private static var lastSnapshot: IMEFieldSnapshot?
    private static var pendingWork: DispatchWorkItem?
    private static var pollGeneration: UInt64 = 0
    private static var pendingContext: PendingPoll?

    private struct PendingPoll {
        let generation: UInt64
        weak var obj: TurnOverObject?
        let baseline: IMEFieldSnapshot
        let key: Character?
        let wasBackspace: Bool
        let editable: Bool
        let startedAt: Date
        var attempt: Int
    }

    /// Resets tracked IME state (called on focus change, caret navigation, or input source switch).
    public static func reset(reason: String? = nil) {
        pendingWork?.cancel()
        pendingWork = nil
        pendingContext = nil
        pollGeneration &+= 1
        trackedElement = nil
        lastSnapshot = nil
        if let reason { Log.debug("ime: reset (\(reason))") }
    }

    /// Seeds the baseline snapshot when an editable object gains focus.
    public static func focused(_ obj: TurnOverObject) {
        reset()
        guard shouldHandle(in: obj) else { return }
        trackedElement = obj.element
        lastSnapshot = captureSnapshot(in: obj)
        Log.debug("ime: seeded baseline on focus (caret \(lastSnapshot?.caret ?? -1))")
    }

    /// Reads a bounded pre-caret text window from the object without ever fetching the full document.
    public static func captureSnapshot(in obj: TurnOverObject) -> IMEFieldSnapshot? {
        guard let info = try? obj.makeTextInfo(.caret) else { return nil }
        let caret = max(0, info.start)
        let from = max(0, caret - windowUTF16Limit)
        let text = info.characterTextRange(from, caret)
        return IMEFieldSnapshot(caret: caret, windowStart: from, textBeforeCaret: text)
    }

    /// Handles a passed-through typing key while a CJK/IMK input mode is active.
    public static func handleTypedCharacter(_ ch: Character, in obj: TurnOverObject) {
        // Ensure a fresh baseline for a new element; otherwise reuse the last settled snapshot so
        // fast keys that already updated the field before this event ran are still diffed cleanly.
        let sameElement = trackedElement.map { $0.isSame(obj.element) } ?? false
        let baseline: IMEFieldSnapshot
        if sameElement, let prev = lastSnapshot {
            baseline = prev
        } else {
            trackedElement = obj.element
            guard let snap = captureSnapshot(in: obj) else {
                Log.io("ime: no caret snapshot available; falling back to key echo")
                Speech.speakTypedCharacter(ch, inEditable: obj.hasNavigableText && !obj.states.contains(.readOnly))
                return
            }
            baseline = snap
            lastSnapshot = snap
        }

        let editable = obj.hasNavigableText && !obj.states.contains(.readOnly)
        startPoll(obj: obj, baseline: baseline, key: ch, wasBackspace: false, editable: editable)
    }

    /// Handles plain character Backspace while an IME is active so Hangul decomposition ("한" -> "하")
    /// speaks the remaining syllable rather than falsely announcing the whole syllable as deleted.
    /// Returns true if IME echo took ownership of the key.
    public static func handleBackspace(_ gesture: KeyboardGesture, in obj: EditableText) -> Bool {
        guard shouldHandle(in: obj) else { return false }
        // Multi-character selections keep EditableText's normal selection-deletion path.
        if let sel = try? obj.makeTextInfo(.selection), !sel.isCollapsed { return false }
        guard let baseline = captureSnapshot(in: obj) else { return false }
        if baseline.caret == 0 && baseline.textBeforeCaret.isEmpty {
            // Empty field: let EditableText play its normal edge bump.
            return false
        }

        trackedElement = obj.element
        lastSnapshot = baseline
        gesture.send()
        Speech.noteBackspace()
        startPoll(obj: obj, baseline: baseline, key: "\u{8}", wasBackspace: true, editable: true)
        return true
    }

    /// Called by EditableText on AX value/text/caret notifications so an active IME poll wakes immediately.
    public static func fieldDidChange(in obj: TurnOverObject) {
        guard let ctx = pendingContext, ctx.obj === obj else { return }
        pendingWork?.cancel()
        pendingWork = nil
        stepPoll(generation: ctx.generation)
    }

    private static func startPoll(obj: TurnOverObject, baseline: IMEFieldSnapshot, key: Character?, wasBackspace: Bool, editable: Bool) {
        pendingWork?.cancel()
        pendingWork = nil
        pollGeneration &+= 1
        let gen = pollGeneration
        pendingContext = PendingPoll(
            generation: gen,
            obj: obj,
            baseline: baseline,
            key: key,
            wasBackspace: wasBackspace,
            editable: editable,
            startedAt: Date(),
            attempt: 0
        )
        // Check once on the next run-loop turn (10 ms) so the app's IMK handler has processed the event.
        schedulePoll(generation: gen, delay: 0.01)
    }

    private static func schedulePoll(generation: UInt64, delay: TimeInterval) {
        let work = DispatchWorkItem { stepPoll(generation: generation) }
        pendingWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    private static func stepPoll(generation: UInt64) {
        guard var ctx = pendingContext, ctx.generation == generation, let obj = ctx.obj else { return }
        guard API.focusObject?.isSameElement(as: obj) == true else { reset(reason: "focus changed during poll"); return }

        if let current = captureSnapshot(in: obj) {
            let d = diff(from: ctx.baseline, to: current)
            if d != .unchanged {
                pendingContext = nil
                pendingWork = nil
                lastSnapshot = current
                let elapsedMs = Int(Date().timeIntervalSince(ctx.startedAt) * 1000)
                apply(diff: d, snapshot: current, context: ctx, elapsedMs: elapsedMs)
                return
            }
        }

        ctx.attempt += 1
        pendingContext = ctx
        if ctx.attempt < 10 {
            schedulePoll(generation: generation, delay: 0.01)
            return
        }

        // Timed out after ~100 ms with no observed field change (e.g. non-producing key or slow/opaque field).
        pendingContext = nil
        pendingWork = nil
        if let latest = captureSnapshot(in: obj) { lastSnapshot = latest }
        Log.io("ime: no field change after 100 ms (backspace: \(ctx.wasBackspace))")
    }

    private static func apply(diff: IMEDiff, snapshot: IMEFieldSnapshot, context: PendingPoll, elapsedMs: Int) {
        let charMode = config.keyboard.speakTypedCharacters
        let wordMode = config.keyboard.speakTypedWords
        let echoChars = charMode == .always || (charMode == .editControls && context.editable)
        let echoWords = wordMode == .always || (wordMode == .editControls && context.editable)
        let decision = decide(
            diff: diff,
            key: context.key,
            snapshot: snapshot,
            wasBackspace: context.wasBackspace,
            echoCharacters: echoChars,
            echoWords: echoWords,
            macStyle: config.general.macKeys,
            mode: compositionMode
        )

        // Privacy rule: log only kind and character counts, never any typed text.
        switch diff {
        case .inserted(let s):
            Log.io("ime: \(decision.kindLabel) (+\(s.count) chars, \(elapsedMs) ms)")
        case .replaced(let r, let i):
            Log.io("ime: \(decision.kindLabel) (-\(r.count)/+\(i.count) chars, \(elapsedMs) ms)")
        case .deleted(let r):
            Log.io("ime: \(decision.kindLabel) (-\(r.count) chars, \(elapsedMs) ms)")
        case .unchanged, .reset:
            Log.io("ime: \(decision.kindLabel) (\(elapsedMs) ms)")
        }

        if let word = decision.wordCompleted {
            Speech.speakIMEEchoWord(word, trailing: decision.spokenText)
            return
        }
        if let text = decision.spokenText, !text.isEmpty {
            Speech.speakIMEEcho(text, isDeletion: decision.isDeletion)
        }
    }
}
