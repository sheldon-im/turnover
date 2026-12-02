// SPDX-License-Identifier: GPL-3.0-or-later
import Foundation
import TurnOverCore

func imeTypingEchoTests() {
    func snap(_ text: String, windowStart: Int = 0) -> IMEFieldSnapshot {
        IMEFieldSnapshot(caret: windowStart + text.utf16.count, windowStart: windowStart, textBeforeCaret: text)
    }

    test("ime: detects composing input mode type and rejects plain keyboard layouts") {
        check(IMETypingEcho.isInputMode(sourceType: "TISTypeKeyboardInputMode", expectedModeType: "TISTypeKeyboardInputMode"), "keyboard input mode detected")
        check(!IMETypingEcho.isInputMode(sourceType: "TISTypeKeyboardLayout", expectedModeType: "TISTypeKeyboardInputMode"), "keyboard layout rejected")
        check(!IMETypingEcho.isInputMode(sourceType: nil, expectedModeType: "TISTypeKeyboardInputMode"), "nil source type rejected")
        check(!IMETypingEcho.isInputMode(sourceType: "", expectedModeType: "TISTypeKeyboardInputMode"), "empty source type rejected")
    }

    test("ime: Korean Hangul 2-Set syllable composition and word echo on space") {
        let s0 = snap("")
        let s1 = snap("ㅎ")
        let s2 = snap("하")
        let s3 = snap("한")
        let s4 = snap("한ㄱ")
        let s5 = snap("한그")
        let s6 = snap("한글")
        let s7 = snap("한글 ")

        expect(IMETypingEcho.diff(from: s0, to: s1), .inserted("ㅎ"))
        expect(IMETypingEcho.diff(from: s1, to: s2), .replaced(removed: "ㅎ", inserted: "하"))
        expect(IMETypingEcho.diff(from: s2, to: s3), .replaced(removed: "하", inserted: "한"))
        expect(IMETypingEcho.diff(from: s3, to: s4), .inserted("ㄱ"))
        expect(IMETypingEcho.diff(from: s4, to: s5), .replaced(removed: "ㄱ", inserted: "그"))
        expect(IMETypingEcho.diff(from: s5, to: s6), .replaced(removed: "그", inserted: "글"))
        expect(IMETypingEcho.diff(from: s6, to: s7), .inserted(" "))

        let d1 = IMETypingEcho.decide(diff: .inserted("ㅎ"), key: "g", snapshot: s1, wasBackspace: false,
                                      echoCharacters: true, echoWords: true, macStyle: true, mode: .live)
        expect(d1.spokenText, "ㅎ")
        expect(d1.kindLabel, "inserted")

        let d2 = IMETypingEcho.decide(diff: .replaced(removed: "ㅎ", inserted: "하"), key: "k", snapshot: s2, wasBackspace: false,
                                      echoCharacters: true, echoWords: true, macStyle: true, mode: .live)
        expect(d2.spokenText, "하")
        expect(d2.kindLabel, "composed")

        // VoiceOver style: word echo on space suppresses trailing "space".
        let dWordMac = IMETypingEcho.decide(diff: .inserted(" "), key: " ", snapshot: s7, wasBackspace: false,
                                            echoCharacters: true, echoWords: true, macStyle: true, mode: .live)
        expect(dWordMac.wordCompleted, "한글")
        expect(dWordMac.spokenText, nil)
        expect(dWordMac.kindLabel, "wordEnd")

        // NVDA/JAWS style: word echo on space keeps trailing space when character echo is on.
        let dWordWin = IMETypingEcho.decide(diff: .inserted(" "), key: " ", snapshot: s7, wasBackspace: false,
                                            echoCharacters: true, echoWords: true, macStyle: false, mode: .live)
        expect(dWordWin.wordCompleted, "한글")
        expect(dWordWin.spokenText, " ")
        expect(dWordWin.kindLabel, "wordEnd")
    }

    test("ime: Korean syllable boundary split (dokkaebibul) in live and commitOnly modes") {
        let before = snap("한")
        let after = snap("하느")
        let d = IMETypingEcho.diff(from: before, to: after)
        expect(d, .replaced(removed: "한", inserted: "하느"))

        let live = IMETypingEcho.decide(diff: d, key: "m", snapshot: after, wasBackspace: false,
                                        echoCharacters: true, echoWords: true, macStyle: true, mode: .live)
        expect(live.spokenText, "느")
        expect(live.kindLabel, "split")

        let commitOnly = IMETypingEcho.decide(diff: d, key: "m", snapshot: after, wasBackspace: false,
                                              echoCharacters: true, echoWords: true, macStyle: true, mode: .commitOnly)
        expect(commitOnly.spokenText, "하")
        expect(commitOnly.kindLabel, "split")
    }

    test("ime: Korean Backspace decomposes composing syllable before deleting it") {
        let sHan = snap("한")
        let sHa = snap("하")
        let sH = snap("ㅎ")
        let sEmpty = snap("")

        let d1 = IMETypingEcho.diff(from: sHan, to: sHa)
        expect(d1, .replaced(removed: "한", inserted: "하"))
        let dec1 = IMETypingEcho.decide(diff: d1, key: "\u{8}", snapshot: sHa, wasBackspace: true,
                                        echoCharacters: true, echoWords: true, macStyle: true)
        expect(dec1.spokenText, "하")
        expect(dec1.isDeletion, true)
        expect(dec1.kindLabel, "decomposed")

        let d2 = IMETypingEcho.diff(from: sH, to: sEmpty)
        expect(d2, .deleted("ㅎ"))
        let dec2 = IMETypingEcho.decide(diff: d2, key: "\u{8}", snapshot: sEmpty, wasBackspace: true,
                                        echoCharacters: true, echoWords: true, macStyle: true)
        expect(dec2.spokenText, "ㅎ")
        expect(dec2.isDeletion, true)
        expect(dec2.kindLabel, "deleted")
    }

    test("ime: Japanese and Chinese multi-character conversion echoes converted text") {
        // Japanese: にほん -> 日本
        let jpBefore = snap("にほん")
        let jpAfter = snap("日本")
        let jpDiff = IMETypingEcho.diff(from: jpBefore, to: jpAfter)
        expect(jpDiff, .replaced(removed: "にほん", inserted: "日本"))
        let jpDec = IMETypingEcho.decide(diff: jpDiff, key: " ", snapshot: jpAfter, wasBackspace: false,
                                         echoCharacters: true, echoWords: true, macStyle: true)
        expect(jpDec.spokenText, "日本")
        expect(jpDec.kindLabel, "converted")

        // Chinese Pinyin: ni -> 你
        let zhBefore = snap("ni")
        let zhAfter = snap("你")
        let zhDiff = IMETypingEcho.diff(from: zhBefore, to: zhAfter)
        expect(zhDiff, .replaced(removed: "ni", inserted: "你"))
        let zhDec = IMETypingEcho.decide(diff: zhDiff, key: " ", snapshot: zhAfter, wasBackspace: false,
                                         echoCharacters: true, echoWords: true, macStyle: true)
        expect(zhDec.spokenText, "你")
        expect(zhDec.kindLabel, "converted")
    }

    test("ime: sliding pre-caret window aligns UTF-16 offsets and resets on large jumps") {
        let base = String(repeating: "a", count: 80)
        let prev = IMEFieldSnapshot(caret: 90, windowStart: 10, textBeforeCaret: base)
        let nextText = String(base.dropFirst()) + "한"
        let next = IMEFieldSnapshot(caret: 91, windowStart: 11, textBeforeCaret: nextText)
        expect(IMETypingEcho.diff(from: prev, to: next), .inserted("한"))

        let jumped = IMEFieldSnapshot(caret: 200, windowStart: 120, textBeforeCaret: base)
        expect(IMETypingEcho.diff(from: prev, to: jumped), .reset)
    }

    test("ime: Hangul compatibility jamo is recognised as Korean script") {
        let runs = Languages.scriptRuns("ㅎ")
        expect(runs.count, 1)
        expect(runs.first?.script ?? nil, "ko")
    }

    test("ime: standalone Hangul jamo uses short Korean spoken names while syllables pass through") {
        expect(IMETypingEcho.hangulJamoName(for: "\u{1100}"), "기역")
        expect(IMETypingEcho.hangulJamoName(for: "\u{1101}"), "쌍기역")
        expect(IMETypingEcho.hangulJamoName(for: "\u{1112}"), "히읗")
        expect(IMETypingEcho.hangulJamoName(for: "\u{1161}"), "아")
        expect(IMETypingEcho.hangulJamoName(for: "\u{1175}"), "이")
        expect(IMETypingEcho.hangulJamoName(for: "\u{11A8}"), "기역")
        expect(IMETypingEcho.hangulJamoName(for: "\u{11B0}"), "리을기역")
        expect(IMETypingEcho.hangulJamoName(for: "\u{11C2}"), "히읗")
        expect(IMETypingEcho.hangulJamoName(for: "ㄱ"), "기역")
        expect(IMETypingEcho.hangulJamoName(for: "ㄲ"), "쌍기역")
        expect(IMETypingEcho.hangulJamoName(for: "ㄺ"), "리을기역")
        expect(IMETypingEcho.hangulJamoName(for: "ㅎ"), "히읗")
        expect(IMETypingEcho.hangulJamoName(for: "ㅏ"), "아")
        expect(IMETypingEcho.hangulJamoName(for: "ㅢ"), "의")
        expect(IMETypingEcho.hangulJamoName(for: "ㅣ"), "이")
        expect(IMETypingEcho.hangulJamoName(for: "한"), nil)
        expect(IMETypingEcho.hangulJamoName(for: "\u{1100}\u{1161}"), nil, "NFD syllable is not a standalone jamo")
        expect(IMETypingEcho.hangulJamoName(for: "a"), nil)
        expect(Symbols.name(of: "\u{1100}", sayCap: false), "기역")
        expect(Symbols.name(of: "ㅎ", sayCap: false), "히읗")
        expect(Symbols.name(of: "한", sayCap: false), "한")
    }
}
