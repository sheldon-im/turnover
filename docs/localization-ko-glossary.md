# TurnOver 한국어 현지화 1:1 용어집 및 작업 기준 (센스리더 도움말 기반)

이 문서는 macOS용 오픈소스 스크린리더 **TurnOver**를 한국어로 현지화(`Resources/Localizable.xcstrings`, `Resources/InfoPlist.xcstrings`, `Guides/ko/`)할 때 사용하는 1:1 용어 기준표입니다.
기존 한국인 시각장애인에게 가장 익숙한 **센스리더(Sense Reader)**의 실제 도움말·설정 문자열(`C:\Program Files\XVision\Sense Reader\help\data\`, `backup\sndandstr.ini`, `backup\general.ini`, `backup\brl.ini`)을 기준으로 삼되, macOS VoiceOver 및 NVDA의 관용 표현과 충돌하지 않도록 조율했습니다.

> [!NOTE]
> 이 문서는 한국어 현지화 브랜치(`ko-localization`)의 Mac 후속 작업을 위한 기준 자료입니다. 업스트림 PR 제출 시에는 프로젝트 규칙에 따라 `Resources/Localizable.xcstrings`, `Resources/InfoPlist.xcstrings`, `Guides/ko/`, `make-guides.py`, `build.sh` 등 실제 현지화 산출물만 남기거나, 메인테이너와 상의해 보관 여부를 결정합니다.

---

## 0. 현지화 핵심 원칙

1. **음성 피드백은 짧고 명료하게, 설정 UI는 행동 중심으로 씁니다.**
   - 항목 이름 뒤에 붙어 반복해서 들리는 역할(`button`, `check box`)과 상태(`checked`, `unavailable`)는 한국어 스크린리더 사용자가 고속 배속에서도 바로 구분할 수 있게 2~4음절 내외로 간결하게 잡습니다.
   - 설정 창(`TurnOverSettings`)의 토글과 안내 문구는 러시아어 PR 사례([2ab28d7](../../commit/2ab28d706945abf5af0d215e60fb9cc67b2f9f39))처럼 수동형 직역 대신 "무엇을 켜고 끄는지" 동작이 바로 드러나게 씁니다.
2. **센스리더·NVDA·VoiceOver 용어 충돌 시 기준**
   - **기본 골격은 센스리더와 NVDA 한국어 관용어**를 따릅니다. (예: `체크상자`, `편집창`, `콤보상자`, `라디오버튼`, `연속 읽기`, `객체 탐색`, `기능키 무시`).
   - **macOS 고유 UI·개념**(`disclosure triangle`, `sheet`, `popover/pop up button`, `VoiceOver`, `Command/Option`, `Quick Nav`, `Rotor`)은 VoiceOver 한국어 사용자도 혼동하지 않도록 표준 macOS/VoiceOver 용어를 병기·채택합니다.
   - **검토가 필요한 결정 포인트**는 각 항목 뒤에 `[검토 필요]`로 표시해 두었습니다. Mac에서 실제 음성으로 들어본 뒤 최종 확정하면 됩니다.
3. **어순, 조사, 자리표시자(`%@`, `%lld`) 규칙**
   - 영어 문자열을 코드에서 이어 붙이지 않고 한 문장 단위로 번역합니다(`CONTRIBUTING.md`).
   - 한국어는 받침 유무에 따라 조사(`을/를`, `이/가`, `은/는`)가 달라지므로 `%@` 뒤에는 가능하면 조사를 피하거나 어순을 조정합니다. (예: `"%1$@을(를) 강제 종료하시겠습니까?"`보다 `"%@ 강제 종료하기"` 또는 `"%@ 앱을 강제 종료하시겠습니까?"`)
   - `Phrases.position` (`"%@ of %@"`)은 `Phrases.isPosition`이 정규식으로 역파싱하므로 **숫자가 아닌 기호/공백을 단순하게 유지**해야 합니다. 터키어처럼 `"%1$@ / %2$@"` 형식을 쓰면 센스리더(`3/10`)와도 일치하고 숫자 인식도 안전합니다.
4. **다국어 코드 내 비교 안전성**
   - TurnOver 코드는 역할/상태 비교를 영문 enum으로 처리하지만, `Localizable.xcstrings` 키 자체는 영어 원문 그대로 두어야 하며 `defaultValue`가 있는 키(`symbol.*`, `key.*`)만 `key` 이름을 유지하고 한국어 `value`를 채웁니다.

---

## 1. 핵심 개념 1:1 대응

- `Focus` → **포커스** | 센스리더: `포커스` (`chapter5`, `chapter6`) | 비고: 키보드 입력 초점
- `Caret` / `Insertion point` → **캐럿** (텍스트 안내 문장에서는 필요 시 `커서` 병용) | 센스리더: `캐럿` (`chapter8-4`, `sndandstr.ini`) | 비고: 센스리더는 `캐럿`과 `읽기 포인터`를 명확히 구분함. TurnOver도 `caret`과 `review cursor`가 구분되므로 `캐럿` 유지 권장
- `Review cursor` / `TurnOver cursor` → **리뷰 커서** / **TurnOver 커서** | 센스리더: `읽기 포인터` (`뷰 포인터` / `마우스 포인터`, `chapter6-5`) | 비고: NVDA 한국어는 `리뷰 커서` 사용. `[검토 필요: "리뷰 커서" vs "읽기 커서"]`
- `Object navigation` → **객체 탐색** | 센스리더: `객체 탐색` (`chapter8-5`: 이전/다음/상위/첫 하위 객체) | 비고: 1:1 완전 일치
- `Browse mode` → **브라우즈 모드** (또는 **탐색 모드**) | 센스리더: `가상 커서` (`chapter6-7`, `chapter10`, `interkey.txt`) | 비고: TurnOver가 NVDA 설계(`BrowseMode`)를 따르므로 `브라우즈 모드` 또는 `탐색 모드`가 직관적이나, 센스리더식 `가상 커서`를 선호할 수도 있음. `[검토 필요]`
- `Focus mode` (inside browse mode) → **포커스 모드** (또는 **입력 모드**) | 센스리더: `입력 모드` / `기능키 모드` (`chapter10-3`, `interkey.txt`) | 비고: `Browse mode`가 켜졌을 때 편집창 등에서 입력으로 전환되는 상태
- `Quick navigation` / `Quick Nav` → **빠른 탐색** | 센스리더: `간편 이동키` / `브라우저 탭키 환경` (`interkey.txt`) | 비고: VoiceOver `Quick Nav` 한국어 공식 명칭은 `빠른 탐색`
- `Say all` → **연속 읽기** | 센스리더: `연속 읽기` (`F11`, `chapter8-20-7`) | 비고: NVDA `모두 말하기`보다 센스리더 `연속 읽기`가 한국 사용자에게 훨씬 익숙함
- `TurnOver layer` (`Command Control Comma`) → **TurnOver 레이어** | 센스리더: 해당 없음 (기능키 조합) | 비고: 설정/메뉴/가이드 진입 전용 단일 계층
- `CoExist` → **CoExist(공존 모드)** | 센스리더: 해당 없음 | 비고: VoiceOver를 끄지 않고 오디오만 음소거해 병행 실행하는 실험 기능
- `Screen Curtain` → **스크린 커튼** | 센스리더: `스크린 커튼` (`Ctrl+Alt+\`, `chapter8-20-25`) | 비고: 1:1 완전 일치
- `Audio ducking` → **오디오 덕킹** (또는 **다른 앱 소리 줄이기**) | 센스리더: 해당 없음 | 비고: 설정 UI에서는 `TurnOver가 말할 때 다른 소리 줄이기`로 풀어서 설명함
- `Announcement history` → **음성 출력 기록** (또는 **출력 내용 다시 읽기**) | 센스리더: `출력 내용 다시 읽기` (`F12`, `chapter8-20-8`) | 비고: 1:1 개념 일치
- `Pass next key` (`VO-Tab`, `NVDA+F2`) → **다음 키 통과** (또는 **기능키 무시**) | 센스리더: `기능키 무시` (`Ctrl+Shift+N`, `chapter8-20-10`) | 비고: 센스리더 `기능키 무시`와 1:1 대응
- `Sleep mode` (`NVDA+Shift+Z`) → **잠자기 모드** (또는 **TurnOver 일시 정지**) | 센스리더: `프로그램 사용 토글` (`Alt+Shift+\`) | 비고: NVDA 한국어 관용어는 `잠자기 모드`
- `Speech mode` (`talk, beeps, off, on demand`) → **음성 모드** (`말하기`, `비프음`, `끄기`, `요청 시에만`) | 센스리더: `음성 사용 토글` (`Alt+Shift+Backspace`)
- `Typing echo` → **입력 문자 읽기** / **타이핑 에코** | 센스리더: `입력 문자 읽기` (`Ctrl+Shift+C`, `chapter7-3`) | 비고: 센스리더 메뉴명과 1:1 대응
- `Keyboard help` / `Input help` → **키보드 도움말** / **입력 도움말** | 센스리더: `기능 검색` / 키 도움말 | 비고: VoiceOver/NVDA 공용 표현
- `Item Chooser` (`VO-I`) → **항목 선택기** | 센스리더: `버튼 목록` / `링크 목록` 등 개별 목록 | 비고: VoiceOver 한국어 공식 명칭 `항목 선택기`
- `Rotor` (`VO-U`) → **로터** | 센스리더: 목록/이동 요소 전환 | 비고: VoiceOver 한국어 공식 명칭 `로터`
- `Screen recognition` → **화면 인식** (또는 **문자 인식**) | 센스리더: `문자 인식` (`chapter8-20`, `thenext.html`) | 비고: 텍스트뿐 아니라 macOS Vision으로 컨트롤도 인식하므로 `화면 인식`이 정확함
- `Verbosity` → **상세도** (또는 **항목 상세 정보**) | 센스리더: `컨트롤 종류 읽기`, `항목 개수 알림` 등 (`chapter7-3`) | 비고: VoiceOver에서는 `상세도`, TurnOver 설정 탭명은 `Item details`
- `Hot spot` → **핫 스팟** (또는 **위치 기억**) | 센스리더: `위치 기억` (`Alt+Numpad/`, `chapter8-14`) | 비고: VoiceOver 용어는 `핫 스팟`, 센스리더는 `위치 기억`

---

## 2. 컨트롤 역할 (`Role` 전체 73종 1:1 대응)

`Sources/Core/Objects/ControlTypes.swift`(61종)와 `Resources/Localizable.xcstrings`의 웹 탐색 겸용 역할(12종) 전체입니다. 센스리더의 `backup\sndandstr.ini` 실제 음성 출력명을 오른쪽에 대조했습니다.

### 2-1. 기본 및 컨테이너 역할 (`A role, spoken after an item's name`)

- `application` → **응용 프로그램** | 센스리더: 프로그램 | 비고: macOS AppKit 표준
- `browser` → **브라우저** (또는 **컬럼 보기**) | 센스리더: 브라우저 | 비고: macOS `AXBrowser`(Finder 컬럼 뷰 등)
- `busy indicator` → **작업 중 표시기** (또는 **진행 표시기**) | 센스리더: — | 비고: 회전 로딩 스피너
- `cell` → **셀** | 센스리더: `셀` (`chapter11`) | 비고: 표·엑셀 셀
- `check menu item` → **체크 메뉴 항목** | 센스리더: `메뉴항목` + 선택/해제 | 비고: 메뉴 안 체크 항목
- `color chooser` → **색상 선택기** | 센스리더: — | 비고: `AXColorWell`
- `column` → **열** | 센스리더: `열` (`chapter11`) | 비고: `AXColumn`
- `date editor` → **날짜 편집창** (또는 **날짜 입력창**) | 센스리더: — | 비고: `AXDateField`
- `dialog` → **대화상자** | 센스리더: `대화상자` (`18NAME=대화상자`) | 비고: 센스리더 띄어쓰기 없이 `대화상자` 사용
- `disclosure triangle` → **펼침 삼각형** | 센스리더: `트리버튼` (`64NAME=트리버튼`) | 비고: VoiceOver 한국어는 `펼침 삼각형`
- `dock item` → **Dock 항목** | 센스리더: — | 비고: macOS Dock 아이콘
- `document` → **문서** | 센스리더: `문서` (`15NAME=문서`) | 비고: 1:1 일치
- `drawer` → **드로어** | 센스리더: — | 비고: macOS `AXDrawer`
- `drop down list` → **드롭다운 목록** | 센스리더: `드롭다운` (`47NAME=드롭다운`) | 비고: `dropDownList`
- `edit` → **편집창** | 센스리더: `편집창` (`42NAME=편집창`) | 비고: NVDA `편집창`, 센스리더 `편집창` 완전 일치 (VoiceOver `텍스트 필드`보다 간결)
- `grid` → **그리드** | 센스리더: — | 비고: `AXGrid`
- `grouping` → **그룹** | 센스리더: 그룹 | 비고: `AXGroup`, `AXRadioGroup`
- `handle` → **핸들** (또는 **조절점**) | 센스리더: — | 비고: `AXHandle`
- `header` → **머리글** (또는 **헤더**) | 센스리더: `제목` / `헤더` | 비고: `tableHeader` (`AXTableHeader`)
- `image` → **이미지** | 센스리더: `이미지` (`131072NAME=이미지`) | 비고: `graphic`과 구분 주의 (`graphic` 참고)
- `label` → **레이블** | 센스리더: 레이블 | 비고: UI 레이블
- `layout area` → **레이아웃 영역** | 센스리더: — | 비고: `AXLayoutArea`
- `layout item` → **레이아웃 항목** | 센스리더: — | 비고: `AXLayoutItem`
- `level indicator` → **수준 표시기** | 센스리더: — | 비고: `AXLevelIndicator` (배터리·별점 등)
- `math` → **수식** | 센스리더: 수식 | 비고: MathML 등
- `matte` → **매트** (또는 **배경 영역**) | 센스리더: — | 비고: `AXMatte`
- `menu button` → **메뉴 버튼** | 센스리더: `버튼메뉴` (`57NAME=버튼메뉴`) / `드롭다운버튼` (`56NAME=드롭다운버튼`) | 비고: 한국어 사용자에게는 `메뉴 버튼`이 더 자연스러움
- `menu item` → **메뉴 항목** | 센스리더: `메뉴항목` (`12NAME=메뉴항목`) | 비고: 1:1 일치
- `page` → **페이지** | 센스리더: `페이지` | 비고: Preview PDF 페이지 등
- `pane` → **창 영역** (또는 **패널**) | 센스리더: 창 | 비고: `silentOnFocus`에 포함되지만 탐색 시 읽힐 수 있음
- `password edit` → **암호 편집창** | 센스리더: `편집창` + `암호` (`42_10NAME=암호`) | 비고: 1:1 대응
- `placeholder` → **자리 표시자** | 센스리더: — | 비고: Pages 등의 placeholder
- `pop up button` → **팝업 버튼** | 센스리더: `콤보상자` / `드롭다운버튼` | 비고: macOS AppKit 표준 명칭 `팝업 버튼`
- `popup menu` → **팝업 메뉴** | 센스리더: `팝업메뉴` (`11NAME=팝업메뉴`) | 비고: 컨텍스트 메뉴 등
- `progress bar` → **진행률 표시줄** (또는 **프로그레스바**) | 센스리더: `프로그레스바` (`chapter8-6-7`) | 비고: `[검토 필요: "프로그레스바" vs "진행률 표시줄"]`
- `radio menu item` → **라디오 메뉴 항목** | 센스리더: `메뉴항목` | 비고: 상호배타 메뉴 항목
- `row` → **행** | 센스리더: `행` (`chapter11`) | 비고: `AXRow`
- `ruler` → **눈금자** | 센스리더: 눈금자 | 비고: `AXRuler`
- `scroll bar` → **스크롤바** | 센스리더: `스크롤바` (`3NAME=스크롤바`) | 비고: 센스리더·NVDA 공용
- `scroll pane` → **스크롤 영역** | 센스리더: — | 비고: `AXScrollArea`
- `section` → **섹션** (또는 **구역**) | 센스리더: 구역 | 비고: `AXSection`
- `sheet` → **시트** | 센스리더: — | 비고: macOS 창 상단에서 내려오는 모달 시트 (`AXSheet`)
- `slider` → **슬라이더** | 센스리더: `슬라이더` (`51NAME=슬라이더`) | 비고: 1:1 일치
- `spin button` → **스핀 버튼** | 센스리더: `스핀버튼` (`52NAME=스핀버튼`) | 비고: 1:1 일치
- `split pane` → **분할 영역** | 센스리더: — | 비고: `AXSplitGroup`
- `status bar` → **상태표시줄** | 센스리더: `상태표시줄` (`chapter8-6-4`) | 비고: 1:1 일치
- `stepper` → **스테퍼** (또는 **증감 버튼**) | 센스리더: `스핀버튼` | 비고: macOS `AXIncrementor`
- `switch` → **스위치** | 센스리더: `스위치` / `체크상자` | 비고: macOS `AXSwitch` (시스템 설정)
- `tab control` → **탭 컨트롤** (또는 **페이지 탭 목록**) | 센스리더: `페이지 탭 목록` (`60NAME=페이지 탭 목록`) | 비고: `AXTabGroup`
- `terminal` → **터미널** | 센스리더: 터미널 | 비고: 1:1 일치
- `text` → **텍스트** | 센스리더: `텍스트` | 비고: `AXStaticText`
- `text frame` → **텍스트 프레임** | 센스리더: `프레임` | 비고: `textFrame`
- `time editor` → **시간 편집창** | 센스리더: — | 비고: `AXTimeField`
- `toggle button` → **토글 버튼** | 센스리더: `버튼` + 누름/눌리지 않음 | 비고: `AXToggleButton`
- `tool bar` → **도구모음** | 센스리더: `도구모음` (`22NAME=도구모음`) | 비고: 1:1 일치
- `tool tip` → **툴팁** | 센스리더: `툴팁` (`13NAME=툴팁`) | 비고: 1:1 일치
- `tree view` → **트리뷰** | 센스리더: `트리뷰` (`35NAME=트리뷰`) | 비고: `AXOutline` 포함
- `tree view button` → **트리뷰 버튼** | 센스리더: `트리버튼` (`64NAME=트리버튼`) | 비고: `treeViewButton`
- `tree view item` → **트리뷰 항목** | 센스리더: 트리 항목 | 비고: `AXOutlineRow`
- `unknown` → **알 수 없음** | 센스리더: 알 수 없음 | 비고: 역할 미보고 요소
- `value indicator` → **값 표시기** | 센스리더: — | 비고: `AXValueIndicator`

### 2-2. 탐색 대상 겸용 역할 (`A kind of thing to find, after next or previous` + `A role, spoken after an item's name`, 12종)

이 12개 키는 항목 뒤의 역할로도 쓰이고, `no next <kind>` / `no previous <kind>`에도 그대로 들어갑니다. 따라서 **"다음 <역할>이(가) 없습니다" / "다음 <역할> 없음"** 형태가 자연스럽도록 번역해야 합니다.

- `button` → **버튼** | 센스리더: `버튼` (`43NAME=버튼`)
- `check box` → **체크상자** | 센스리더: `체크상자` (`44NAME=체크상자`)
- `combo box` → **콤보상자** | 센스리더: `콤보상자` (`46NAME=콤보상자`)
- `embedded object` → **외부 개체** | 센스리더: `외부 개체` (`interkey.txt`: 다음 외부 개체로 `E`) | 비고: 센스리더의 정확한 대응어 존재
- `graphic` → **그래픽** | 센스리더: `그래픽` (`40NAME=그래픽`) | 비고: `image`(`이미지`)와 구분
- `heading` → **헤딩** | 센스리더: `헤딩` (`196608NAME=헤딩1`, `interkey.txt`: 다음 헤딩으로 `H`) | 비고: NVDA/VoiceOver에서는 `제목`이나, 센스리더에서는 `헤딩`을 표준으로 사용. `[검토 필요: "헤딩" vs "제목"]`
- `landmark` → **랜드마크** | 센스리더: `랜드마크` (`interkey.txt`: 다음 랜드마크로 `J`) | 비고: 1:1 완전 일치
- `link` → **링크** | 센스리더: `링크` (`30NAME=링크`) | 비고: 1:1 완전 일치
- `list` → **목록** | 센스리더: `목록` (`interkey.txt`: 다음 목록으로 `S`, `목록상자`는 `listBox`) | 비고: 1:1 완전 일치
- `list item` → **목록 항목** | 센스리더: `목록항목` (`interkey.txt`: 다음 목록항목으로 `I`) | 비고: `목록항목` 또는 `목록 항목`
- `radio button` → **라디오버튼** | 센스리더: `라디오버튼` (`45NAME=라디오버튼`) | 비고: 1:1 완전 일치
- `separator` → **구분선** | 센스리더: 구분선 | 비고: 메뉴·툴바 구분선

---

## 3. 상태 및 부정 상태 (`State` 22종 전체)

`ControlTypes.swift` 기준 상태는 역할 뒤에 붙어 발화됩니다. 센스리더는 `해제` / `선택`을 체크상자·라디오버튼에 쓰고 `사용 불가`를 비활성화에 씁니다.

### 3-1. 기본 상태 (`A state, spoken after an item's role`)

- `busy` → **사용 중** (또는 **바쁨**) | 센스리더: `작업중` (`chapter8-3-1`) | 비고: 로딩 중인 페이지/앱
- `checked` → **선택** (또는 **선택됨**) | 센스리더: `선택` (`44_3NAME=선택`, `45_3NAME=선택`) | 비고: `[검토 필요: 센스리더식 "선택"/"해제" vs NVDA식 "선택됨"/"선택 안 됨"]`
- `collapsed` → **축소됨** | 센스리더: `축소됨` (`36_8NAME=축소됨`) | 비고: 1:1 완전 일치
- `default` → **기본** (또는 **디폴트**) | 센스리더: `디폴트 버튼` (`chapter8-6-5`) | 비고: `defaultButton`
- `editable` → **편집 가능** | 센스리더: — | 비고: `silentOnFocus`에 포함
- `expanded` → **확장됨** | 센스리더: `확장됨` (`36_7NAME=확장됨`) | 비고: 1:1 완전 일치
- `focusable` → **포커스 가능** | 센스리더: — | 비고: `silentOnFocus`에 포함
- `focused` → **포커스됨** | 센스리더: — | 비고: `silentOnFocus`에 포함
- `half checked` → **중간 선택** | 센스리더: `중간선택` (`44_16NAME=중간선택`) | 비고: 3상태 체크상자
- `invalid entry` → **잘못된 입력** | 센스리더: — | 비고: `aria-invalid`
- `invisible` → **보이지 않음** | 센스리더: — | 비고: `silentOnFocus`에 포함
- `modal` → **모달** | 센스리더: — | 비고: `silentOnFocus`에 포함
- `multi line` → **멀티라인** | 센스리더: `멀티라인` (`42_12NAME=멀티라인`) | 비고: 센스리더와 1:1 일치
- `on` → **켬** | 센스리더: `선택` | 비고: `switch` 및 `Phrases.onOff`에서도 공용 사용 (`"굵게 켬"`, `"Quick Nav 켬"`)
- `off` → **끔** | 센스리더: `해제` | 비고: `Phrases.onOff` 및 부정 상태(`switch` 꺼짐) 공용
- `pressed` → **눌림** | 센스리더: 눌림 | 비고: `toggleButton`
- `protected` → **보호됨** | 센스리더: 보호됨 | 비고: Excel 보호 셀 등
- `read only` → **읽기 전용** | 센스리더: `읽기전용` (`42_9NAME=읽기전용`) | 비고: 1:1 완전 일치
- `required` → **필수** | 센스리더: 필수 | 비고: 폼 필수 입력 항목
- `selectable` → **선택 가능** | 센스리더: — | 비고: `silentOnFocus`에 포함
- `selected` → **선택됨** | 센스리더: `선택` (`12_3NAME=선택`) | 비고: 목록/탭 선택 상태
- `sorted` → **정렬됨** | 센스리더: 정렬됨 | 비고: 표 머리글 정렬 상태
- `submenu` (`hasPopup`) → **하위 메뉴** | 센스리더: `풀다운` (`12_6NAME=풀다운`) / 팝업 | 비고: 메뉴 항목 뒤에 붙어 하위 메뉴 존재를 알림
- `unavailable` → **사용 불가** | 센스리더: `사용 불가` (`12_2NAME=사용 불가`, `43_2NAME=사용불가`) | 비고: 1:1 완전 일치 (VoiceOver `흐리게`)

### 3-2. 부정 상태 (`A state that is absent`)

- `not checked` → **해제** (또는 **선택 안 됨**) | 센스리더: `해제` (`44_4NAME=해제`) | 비고: `checked`와 쌍을 맞춤 (`선택`/`해제` vs `선택됨`/`선택 안 됨`)
- `not pressed` → **눌리지 않음** | 센스리더: — | 비고: `toggleButton` 기본 상태
- `not selected` → **선택 안 됨** | 센스리더: `선택안됨` (`34_4NAME=선택안됨`) | 비고: 1:1 일치
- `not %@` → **%@ 아님** | 센스리더: — | 비고: 기타 부정 상태 폴백

---

## 4. 구두점·기호 및 키 이름 (`Symbols` 52종 + `Keys` 51종)

### 4-1. 구두점·기호 (`symbol.*`, `Symbols.swift` 52종)

센스리더 도움말과 한국어 TTS 발음 관용(예: `appendix1.html`, `chapter7-2`, `chapter7-4`)을 참고했습니다. 특히 `,`(콤마 vs 쉼표), `.`(쩜 vs 마침표), `-`(대시 vs 붙임표) 등은 사용자 취향 확인이 필요합니다.

- `symbol.and` (`&`) → **앰퍼샌드** (또는 **엔드**) | 센스리더/관용: 앤드 / 앰퍼샌드
- `symbol.apostrophe` (`'`) → **아포스트로피** (또는 **작은따옴표**) | 센스리더: `어퍼스트러피` (`interkey.txt`)
- `symbol.at` (`@`) → **골뱅이** (또는 **앳**) | 한국어 관용: `골뱅이` / `앳` `[검토 필요]`
- `symbol.backslash` (`\`) → **역슬래시** (또는 **백슬래시**) | 센스리더: `백슬래시` (`chapter8-20-11`)
- `symbol.bar` (`|`) → **세로줄** (또는 **수직선** / **바**) | 한국어 관용: `세로선` / `파이프`
- `symbol.bullet` (`•`) → **글머리 기호** (또는 **불릿**) | 한국어 관용: `불릿` / `글머리 기호`
- `symbol.caret` (`^`) → **캐럿** (또는 **삿갓표**) | 한국어 관용: `캐럿` / `거듭제곱`
- `symbol.colon` (`:`) → **콜론** (또는 **쌍점**) | 센스리더: `콜론` (`chapter7-5`)
- `symbol.comma` (`,`) → **콤마** (또는 **쉼표**) | 센스리더: `콤마` / `컴마` (`chapter7-4-9`: 기본 `콤마`, 변경 예 `쉼표`)
- `symbol.copyright` (`©`) → **저작권 기호** | 한국어 표준: 저작권 기호
- `symbol.dash` (`-`) → **대시** (또는 **다시** / **마이너스**) | 센스리더: `대시` (`chapter7-2-2`: `"대시대시대시"`, `appendix1`)
- `symbol.degrees` (`°`) → **도** | 한국어 표준: 도
- `symbol.dollar` (`$`) → **달러** | 한국어 표준: 달러
- `symbol.ellipsis` (`…`) → **말줄임표** | 한국어 표준: 말줄임표
- `symbol.em dash` (`—`) → **긴 대시** (또는 **엠 대시**) | 한국어 표준: 긴 대시
- `symbol.en dash` (`–`) → **짧은 대시** (또는 **엔 대시**) | 한국어 표준: 짧은 대시
- `symbol.equals` (`=`) → **등호** (또는 **이콜**) | 센스리더: `이콜` (`appendix1`)
- `symbol.euro` (`€`) → **유로** | 한국어 표준: 유로
- `symbol.exclamation` (`!`) → **느낌표** | 한국어 표준: 느낌표
- `symbol.grave` (`` ` ``) → **그레이브** (또는 **백틱**) | 센스리더: `그레이브` (`appendix1-21`)
- `symbol.greater than` (`>`) → **보다 큼** (또는 **오른쪽 꺾쇠**) | 개발자 관용: `보다 큼` / `크다`
- `symbol.left brace` (`{`) → **왼쪽 중괄호** (또는 **중괄호 열고**) | 센스리더식: `중괄호 열고` / 표준: `왼쪽 중괄호`
- `symbol.left bracket` (`[`) → **왼쪽 대괄호** (또는 **대괄호 열고**) | 센스리더: `대괄호 열고` (`appendix1-21`)
- `symbol.left paren` (`(`) → **왼쪽 소괄호** (또는 **괄호 열고**) | 한국어 관용: `왼쪽 괄호` / `괄호 열고`
- `symbol.left quote` (`“`) → **왼쪽 큰따옴표** | 한국어 표준: 왼쪽 큰따옴표
- `symbol.left single quote` (`‘`) → **왼쪽 작은따옴표** | 한국어 표준: 왼쪽 작은따옴표
- `symbol.less than` (`<`) → **보다 작음** (또는 **왼쪽 꺾쇠**) | 개발자 관용: `보다 작음` / `작다`
- `symbol.middle dot` (`·`) → **가운뎃점** | 한국어 표준: 가운뎃점
- `symbol.number` (`#`) → **샵** (또는 **우물정**) | 한국어 관용: `샵` / `번호 기호`
- `symbol.percent` (`%`) → **퍼센트** | 한국어 표준: 퍼센트
- `symbol.period` (`.`) → **마침표** (또는 **쩜**) | 센스리더: `쩜` / `점` / `마침표` (`chapter8-4`: 마침표, `appendix1`: 쩜)
- `symbol.pilcrow` (`¶`) → **문단 기호** | 한국어 표준: 문단 기호
- `symbol.plus` (`+`) → **더하기** (또는 **플러스**) | 센스리더: `플러스` / `더하기`
- `symbol.pound` (`£`) → **파운드** | 한국어 표준: 파운드
- `symbol.question mark` (`?`) → **물음표** | 한국어 표준: 물음표
- `symbol.quote` (`"`) → **큰따옴표** | 한국어 표준: 큰따옴표
- `symbol.registered` (`®`) → **등록상표 기호** | 한국어 표준: 등록상표 기호
- `symbol.right brace` (`}`) → **오른쪽 중괄호** (또는 **중괄호 닫고**) | 센스리더식: `중괄호 닫고`
- `symbol.right bracket` (`]`) → **오른쪽 대괄호** (또는 **대괄호 닫고**) | 센스리더: `대괄호 닫고` (`appendix1-21`)
- `symbol.right paren` (`)`) → **오른쪽 소괄호** (또는 **괄호 닫고**) | 한국어 관용: `오른쪽 괄호` / `괄호 닫고`
- `symbol.right quote` (`”`) → **오른쪽 큰따옴표** | 한국어 표준: 오른쪽 큰따옴표
- `symbol.right single quote` (`’`) → **오른쪽 작은따옴표** | 한국어 표준: 오른쪽 작은따옴표
- `symbol.section` (`§`) → **섹션 기호** | 한국어 표준: 섹션 기호
- `symbol.semicolon` (`;`) → **세미콜론** | 센스리더: `세미콜론` (`appendix1`)
- `symbol.slash` (`/`) → **슬래시** | 센스리더: `슬래시` (`appendix1`)
- `symbol.space` (공백) → **스페이스** (또는 **공백**) | 센스리더: `스페이스` / `빈칸` (`chapter7-2-3`)
- `symbol.star` (`*`) → **별표** (또는 **스타**) | 센스리더: `스타` (`appendix1`)
- `symbol.tab` (`\t`) → **탭** | 센스리더: `탭` (`chapter7-2-3`)
- `symbol.tilde` (`~`) → **물결표** (또는 **틸드**) | 한국어 관용: `물결표`
- `symbol.trademark` (`™`) → **상표 기호** | 한국어 표준: 상표 기호
- `symbol.underscore` (`_`) → **밑줄** (또는 **언더바**) | 한국어 관용: `밑줄` / `언더스코어`
- `symbol.yen` (`¥`) → **엔** | 한국어 표준: 엔

### 4-2. 키 및 보조키 이름 (`key.*` 47종 + 오른쪽 보조키 4종)

- `key.backspace` → **백스페이스** (또는 **Delete(백스페이스)**) | 센스리더: `백스페이스` (`chapter7-2-3`) | 비고: Mac 키보드에는 `Delete`로 적혀 있으나 TurnOver 내부 키명은 `backspace`(뒤로 지우기)와 `delete`(앞으로 지우기, `fn+delete`)를 구분함
- `key.delete` (`forward delete`) → **앞으로 삭제(Delete)** (또는 **딜리트**) | 센스리더: `딜리트` | 비고: `backspace`와 음성으로 구별되어야 함
- `key.capsLock` → **Caps Lock** | 센스리더: `캡스락` (`brailleedge.txt`)
- `key.command` / `right command` → **Command** / **오른쪽 Command** | macOS 표준: `Command` (또는 한국어 `커맨드`)
- `key.control` / `right control` → **Control** / **오른쪽 Control** | 센스리더: `컨트롤` / `오른쪽 컨트롤`
- `key.option` / `right option` → **Option** / **오른쪽 Option** | macOS 표준: `Option` (또는 `옵션`)
- `key.shift` / `right shift` → **Shift** / **오른쪽 Shift** | 센스리더: `시프트` / `오른쪽 시프트`
- `key.enter` → **Return** (또는 **엔터**) | 센스리더: `엔터` / `리턴` (`chapter7-2-3`)
- `key.escape` → **Escape** (또는 **ESC**) | 센스리더: `이스케이프` (`chapter7-2-3`)
- `key.function` → **Fn** | macOS 표준: `Fn` (`function`)
- `key.help` → **도움말 키** | 비고: 확장 키보드의 Help 키
- `key.home` / `key.end` → **Home** / **End** | 센스리더: `홈` / `엔드`
- `key.pageUp` / `key.pageDown` → **Page Up** / **Page Down** | 센스리더: `페이지업` / `페이지다운`
- `key.upArrow` / `key.downArrow` / `key.leftArrow` / `key.rightArrow` → **위쪽 화살표** / **아래쪽 화살표** / **왼쪽 화살표** / **오른쪽 화살표** | 센스리더: `위쪽 화살표`, `아래쪽 화살표`, `왼쪽 화살표`, `오른쪽 화살표` (`appendix1` 완전 일치)
- `key.space` / `key.tab` → **스페이스** / **탭** | 센스리더: `스페이스` / `탭`
- `key.mute` / `key.volumeUp` / `key.volumeDown` → **소리 끔** / **소리 크게** / **소리 작게**
- `key.section` → **섹션 키** (`§` 키)
- `key.numpad0`~`9` → **숫자 패드 0**~**9** | 센스리더: `넘패드 0`~`9` 또는 `키패드 0`~`9`
- `key.numpadClear` / `numpadDecimal` / `numpadDivide` / `numpadEnter` / `numpadEquals` / `numpadMinus` / `numpadMultiply` / `numpadPlus` → **숫자 패드 Clear** / **소수점** / **나누기** / **엔터** / **등호** / **빼기** / **곱하기** / **더하기** | 센스리더: `키패드 ...`

---

## 5. 웹 탐색·가상커서·로터·랜드마크

### 5-1. 웹 탐색 대상 (`A kind of thing to find, after next or previous`, 25종)

모두 `no next <kind>` / `no previous <kind>` 패턴과 공유됩니다.

- `annotation` → **주석**
- `block quote` / `blockquote` → **인용문**
- `blockquote of the same level` → **같은 수준의 인용문**
- `bold text` → **굵은 글씨**
- `colour change` → **색상 변경**
- `different item` → **다른 항목**
- `edit field` → **편집창** | 센스리더: `편집창` (`interkey.txt`: 다음 편집창으로 `F2`)
- `font change` → **글꼴 변경**
- `form control` → **폼 컨트롤** | 센스리더: `폼 컨트롤` (`chapter10-2`: 폼 컨트롤 이동)
- `form field` → **폼 필드** (또는 **입력 양식**)
- `heading at the same level` → **같은 수준의 헤딩**
- `italic text` → **기울임꼴**
- `item of the same type` → **같은 종류의 항목**
- `misspelt word` → **맞춤법 오류 단어**
- `paragraph` → **문단**
- `plain text` → **일반 텍스트**
- `radio group` → **라디오 그룹**
- `style change` → **스타일 변경**
- `text after links` → **링크 다음 텍스트** | 센스리더: `텍스트 이동` (`F4`, non-link text)
- `text field` → **텍스트 필드** (또는 **편집창**)
- `tracked change` → **변경 내용 추적** (Word)
- `underlined text` → **밑줄 글씨**
- `unvisited link` → **방문하지 않은 링크** | 센스리더: `방문한` (`30_17NAME=방문한`)의 반대
- `visited link` → **방문한 링크** | 센스리더: `방문한 링크` (`interkey.txt`: `K`)

### 5-2. 로터 항목 (`A rotor kind`, 14종)

- `Buttons` / `buttons` → **버튼**
- `Comments` / `comments` → **메모** (Word/Pages) / **댓글**
- `Form controls` → **폼 컨트롤**
- `Images` / `images` → **이미지**
- `check boxes` → **체크상자**
- `landmarks` → **랜드마크**
- `lists` → **목록**
- `misspelled words` → **맞춤법 오류**
- `pages` → **페이지**
- `text fields` → **편집창** (또는 **텍스트 필드**)
- `tracked changes` → **변경 내용 추적**

### 5-3. 웹 랜드마크 (`A web page's landmark`, 7종)

- `banner landmark` → **배너 랜드마크**
- `complementary landmark` → **보조 랜드마크**
- `content info landmark` → **콘텐츠 정보 랜드마크**
- `main landmark` → **본문 랜드마크** (또는 **메인 랜드마크**)
- `navigation landmark` → **탐색 랜드마크**
- `region` → **영역**
- `search landmark` → **검색 랜드마크**

---

## 6. 음성 링·문서 서식·점자·단축키 그룹

### 6-1. 음성 설정 링 (`A speech setting in the speech settings ring`, 7종)

센스리더 `Ⅷ-9-1. 음성 출력 설정`(`Insert+좌/우/상/하 방향키`)의 `음성 속성 선택`과 정확히 대응합니다.

- `voice` → **음성** | 센스리더: `음성 엔진`
- `rate` → **속도** | 센스리더: `속도` (`chapter7-2-1`)
- `pitch` → **높이** | 센스리더: `높이` (`chapter7-2-1`)
- `volume` → **크기** (또는 **음량**) | 센스리더: `크기` (`chapter7-2-1`)
- `punctuation` → **구두점** | 센스리더: `구두점 읽기` (`chapter7-2-3`)
- `Kokoro speed` → **자연스러운 음성 속도** (또는 **Kokoro 속도**)
- `sync with VoiceOver` → **VoiceOver와 동기화**

### 6-2. 문서 서식·정렬·줄간격 (`Paragraph alignment`, `Text formatting`, `Paragraph line spacing`)

- `bold` / `italic` / `underlined` / `strikethrough` / `superscript` / `subscript` → **굵게** / **기울임꼴** / **밑줄** / **취소선** / **위 첨자** / **아래 첨자** | 센스리더: `진하게` / `기울임` / `언더라인` (`chapter8-19-3`)
- `aligned left` / `left aligned` → **왼쪽 맞춤**
- `aligned right` / `right aligned` → **오른쪽 맞춤**
- `aligned centre` / `centred` → **가운데 맞춤**
- `aligned justified` / `justified` → **양쪽 맞춤**
- `distributed` → **배분 정렬**
- `single spacing` / `1.5 line spacing` / `double spacing` / `exact line spacing` / `line spacing at least` → **1줄 간격** / **1.5줄 간격** / **2줄 간격** / **고정 줄 간격** / **최소 줄 간격**

### 6-3. 항목 읽기 요소 8종 (`A piece of an item's announcement, in the reading order`)

- `Name` → **이름**
- `Kind, such as button or link` → **컨트롤 종류 (버튼, 링크 등)** | 센스리더: `컨트롤 종류 읽기` (`chapter7-3`)
- `Value` → **값**
- `State, such as checked or expanded` → **상태 (선택, 확장됨 등)**
- `Help text` → **도움말 텍스트** (또는 **툴팁**)
- `Keyboard shortcut` → **단축키**
- `Position, such as 3 of 10` → **항목 위치 (10개 중 3 등)** | 센스리더: `항목 개수 알림` (`chapter7-3`)
- `Level, in a tree or outline` → **수준 (트리나 개요 깊이)**

### 6-4. 점자 디스플레이 키 및 점자 명령 (`Braille`, 16 + 5 + 47종)

- **점자 디스플레이 키**: `Display key 1/2/3/5` → **점자 키 1/2/3/5**, `Pan left key` / `Pan right key` → **이전/다음 셀 이동 키**, `Joystick up/down/left/right/pressed in` → **조이스틱 위/아래/왼쪽/오른쪽/누르기**
- **점자 코드 명령 핵심어**:
  - `contracted or uncontracted braille` → **약자/정자 점자 전환** (`chapter7-5-3`: `한글 그레이드2`, `영어 그레이드2`)
  - `pan left` / `pan right` → **왼쪽/오른쪽 셀 이동**
  - `perform action` → **실행**
  - `start interacting` / `stop interacting` → **상호작용 시작** / **상호작용 중지** (VoiceOver 용어)
  - `read from the top` / `read the current item` → **처음부터 읽기** / **현재 항목 읽기**
  - `where you are: page and line` → **현재 위치 (페이지와 줄)**
  - `text attributes` → **글자 속성** (센스리더: `글자 속성 알림`)
  - `translate` → **점자 번역** (`chapter7-5-3`)

---

## 7. TurnOver 메뉴·레이어·설정 창 전체 용어

### 7-1. TurnOver 메뉴 최상위 항목 (`TurnOverMenu.swift`) & 레이어(`Command Control Comma`)

- `TurnOver menu` → **TurnOver 메뉴**
- `This app` → **현재 앱**
- `Settings` → **설정**
- `Keys` → **키**
- `Tools` → **도구**
- `Help` → **도움말**
- `Support TurnOver` → **TurnOver 후원**
- `Quit` → **종료**
- 레이어 목록 15개 (`A letter's command, as the TurnOver layer lists them`):
  - `A ask for this app` → **A 이 앱 개선 요청**
  - `C copy last spoken` → **C 마지막 음성 출력 복사** (센스리더: `마지막 음성 출력 내용을 클립보드에 복사`)
  - `D direct` → **D 직접 입력 모드**
  - `E screen interface` → **E 화면 인터페이스**
  - `G gesture control` → **G 제스처 제어**
  - `H guide` → **H 가이드**
  - `I describe image` → **I 이미지 설명**
  - `J that was wrong` → **J 방금 읽은 내용 오류 신고**
  - `K keyboard style` → **K 키보드 스타일**
  - `M menu` → **M 메뉴**
  - `R recognition` → **R 화면 인식**
  - `S settings` → **S 설정**
  - `Slash shortcuts` → **슬래시(/) 단축키**
  - `T switch reader` → **T 스크린리더 전환**
  - `V copy VoiceOver settings` → **V VoiceOver 설정 가져오기**

### 7-2. 설정 창 11개 섹션 (`TurnOverSettings`)

1. `General` → **일반** (`Starting` → **시작**, `Open TurnOver at login` → **로그인 시 TurnOver 열기**, `Show TurnOver in the menu bar` → **메뉴 막대에 TurnOver 표시**, `Alerts` → **알림**, `Screen Curtain while TurnOver reads` → **TurnOver가 읽는 동안 스크린 커튼 사용**)
2. `Speech` → **음성** (`Voice` → **음성**, `Natural voices` → **자연스러운 음성**, `Mac voices` → **Mac 음성**, `Rate` → **속도**, `Pitch` → **높이**, `Volume` → **음량**, `Bass/Middle/Treble` → **저음/중음/고음**, `Punctuation` → **구두점** [`None` 없음 / `Some` 일부 / `Most` 대부분 / `All` 모두], `Switch language when text says it is in another` → **문서 언어에 따라 음성 자동 전환**, `Where speech plays` → **음성 출력 장치**, `Capitals` → **대문자**, `Say cap before a capital` → **대문자 앞에 "대문자" 읽기**, `Raise the pitch for a capital` → **대문자 음높이 올리기**, `Deleted text` → **삭제한 텍스트**)
3. `Sounds` → **소리** (`Whose sounds` → **효과음 종류**, `Sounds as I move and press` → **이동 및 실행 시 효과음 재생**, `When TurnOver takes over from VoiceOver` → **VoiceOver에서 전환될 때 알림**, `Progress bars` → **진행률 표시줄** [`Beep` 비프음 / `Speak the percentage` 백분율 말하기 / `Beep and speak` 비프음과 말하기 / `Off` 끔], `Lower other sounds while TurnOver speaks` → **말하는 동안 다른 앱 소리 줄이기**)
4. `Braille` → **점자** (`Panning moves the cursor` → **셀 이동 시 커서 따라가기** [`Line by line` 줄 단위 / `To the text shown` 표시된 텍스트 위치로 / `Off` 끔])
5. `Keyboard` → **키보드** (`Keyboard style` → **키보드 스타일** [`VoiceOver keys` VoiceOver 키 / `NVDA keys` NVDA 키 / `JAWS keys` JAWS 키], `TurnOver key` → **TurnOver 키**, `Keyboard layout` → **키보드 배열** [`Laptop` 노트북 / `Desktop...` 데스크톱], `Typing echo` → **입력 문자 읽기**, `Characters` → **글자**, `Words` → **단어**, `New line on Return` → **줄 바꿈 시 새 줄 말하기**, `Command keys, as you press them` → **누른 명령 키 말하기**, `Moving around` → **탐색**, `The keypad` → **숫자 패드**)
6. `Item details` → **항목 상세 정보** (`What is said about an item, in order` → **항목 정보 읽기 순서**, `Hints after a pause` → **잠시 후 힌트 읽기**, `Read what is under the mouse pointer as it moves` → **마우스 포인터 아래 내용 읽기**, `Heading, link and button: when to say them` → **헤딩·링크·버튼 위치 말하기** [`By keyboard style` 키보드 스타일에 따름 / `Before the words, as NVDA` 내용 앞에 말하기(NVDA 방식) / `After the words, as VoiceOver` 내용 뒤에 말하기(VoiceOver 방식)])
7. `Web pages` → **웹 페이지** (`Type into a field as soon as it has the focus` → **편집창 포커스 시 즉시 입력 모드로 전환**, `Automatic focus mode for caret movement` → **캐럿 이동 시 자동 포커스 모드 전환**, `Read a page through as it opens` → **새 페이지 열릴 때 자동 전체 읽기** [센스리더: `새 페이지 자동 읽기`], `Single-letter keys go round the page` → **단일 문자 이동 시 페이지 순환**, `Links and buttons in the line, as on screen` → **화면 배치대로 한 줄에 링크·버튼 표시**, `Name undescribed pictures by their file name` → **설명 없는 이미지 파일 이름 읽기**, `Longest line` → **한 줄 최대 길이**)
8. `Documents` → **문서** (`Headings` **헤딩**, `Links` **링크**, `Lists` **목록**, `Tables` **표**, `Landmarks` **랜드마크**, `Graphics` **그래픽**, `Block quotes` **인용문**, `Spelling errors` **맞춤법 오류**; 선택지: `Said` **말하기**, `A sound` **소리**, `Nothing` **읽지 않음**; `Say heading levels` → **헤딩 수준 말하기**, `Row and column headers` → **행·열 머리글 읽기**, `Cell positions` → **셀 위치 읽기**, `Fonts, said as the caret moves into new formatting` → **서식 변경 시 글꼴 정보 읽기**)
9. `Screen recognition` → **화면 인식** (`Recognise again when the screen changes, while a result is open` → **화면이 바뀌면 자동으로 다시 인식**, `Read the whole result as it opens` → **인식 결과 열릴 때 전체 읽기**, `After Return clicks something, recognise again` → **Return으로 클릭한 뒤 다시 인식**)
10. `Other apps' speech` → **다른 앱의 음성 출력** (`Read Steam's Big Picture` → **Steam Big Picture 읽기**, `Restart Steam` → **Steam 다시 시작**)
11. `Screen reader behaviour` → **스크린리더 동작** (`TurnOver and VoiceOver swap: one comes on as the other goes off` → **TurnOver와 VoiceOver 자동 교대**, `Experimental: readers per app, CoExist` → **실험실: 앱별 리더 지정 및 공존 모드**)

---

## 8. `InfoPlist.xcstrings` (macOS 권한 요청 안내 4종 초안)

macOS가 처음 권한을 물을 때 시스템 팝업에 표시되는 문구입니다. `Resources/InfoPlist.xcstrings`에 `"ko"`로 추가합니다.

- `NSAppleEventsUsageDescription`:
  "TurnOver가 현재 읽고 있는 위치의 몇 단어를 VoiceOver에 요청해 확인하거나, Microsoft Word에서 페이지·줄 번호를, Keynote 발표 중 현재 슬라이드 텍스트를 읽어오기 위해 필요합니다."
- `NSAudioCaptureUsageDescription`:
  "TurnOver가 읽는 동안 VoiceOver의 소리가 겹치지 않도록 음량을 줄이는 데만 사용합니다. 어떤 소리도 녹음·저장·전송하지 않습니다."
- `NSBluetoothAlwaysUsageDescription`:
  "VoiceOver와 마찬가지로 블루투스 점자 디스플레이에 연결하기 위해 필요합니다."
- `NSInputMonitoringUsageDescription`:
  "TurnOver가 활성화된 앱에서 VoiceOver 또는 NVDA 단축키 입력을 감지해 화면을 읽고 탐색하기 위해 필요합니다."

---

## 9. 자주 쓰는 구문 패턴 (`Phrases.swift`)

- `"%@ of %@"` → **`"%1$@ / %2$@"`** (센스리더 `3/10` 형식과 일치하고 `Phrases.isPosition` 정규식과 호환됨)
- `"level %@"` → **`"수준 %@"`**
- `"heading level %@"` → **`"헤딩 %@"`** 또는 **`"헤딩 수준 %@"`** (`[검토 필요: 센스리더식 "헤딩 2" vs "헤딩 수준 2"]`)
- `"page %@"` → **`"%@페이지"`** 또는 **`"페이지 %@"`**
- `"row %@"` / `"column %@"` → **`"%@행"`** / **`"%@열"`** (또는 **`"행 %@"`** / **`"열 %@"`**)
- `"1 character"` / `"%@ characters"` → **`"1자"`** / **`"%@자"`** (또는 **`"%@글자"`**)
- `"1 item"` / `"%@ items"` → **`"항목 1개"`** / **`"항목 %@개"`**
- `"no next %@"` / `"no previous %@"` → **`"다음 %@ 없음"`** / **`"이전 %@ 없음"`** (받침에 따른 조사 문제 원천 회피)
- `"deleted %@"` → **`"%@ 삭제됨"`**
- `"%@ percent"` → **`"%@퍼센트"`**
- `"rate %@"` → **`"속도 %@"`**
- `"blank"` → **`"빈 줄"`** 또는 **`"공백"`** (`SayAll`에서는 빈 문단 표시 외에 `"blank"`라는 단어 자체가 들어 있는 줄을 구분하므로 `빈 줄` 또는 `빈 칸` 권장)

---

## 10. 사용자 가이드(`Guides/ko/`) 목차 대응

현재 `Guides/`의 15개 파일(`00`~`13` + `index.md`)을 번역할 때 `make-guides.py`의 `TITLES`에 `"ko": "TurnOver: 사용 설명서"`를 추가하고 `build.sh`의 번들 언어 선택 분기(`ru` 사례 커밋 `35745c8` 참고)에 `ko`를 추가합니다.

- `index.md`: TurnOver 가이드 목차
- `00-how-to-use-turnover.md`: TurnOver 사용법 요약
- `01-getting-started.md`: 시작하기
- `02-the-turnover-layer.md`: TurnOver 레이어
- `03-reading-and-say-all.md`: 화면 읽기와 연속 읽기
- `04-the-apps.md`: 앱별 지원 안내
- `05-keyboard-styles.md`: 키보드 스타일 (VoiceOver / NVDA / JAWS)
- `06-coexist.md`: TurnOver와 VoiceOver 함께 쓰기
- `07-troubleshooting-and-feedback.md`: 문제 해결 및 피드백 보내기
- `08-privacy-and-security.md`: 개인정보 보호와 보안
- `09-keys-voiceover.md`: VoiceOver 키 전체 목록
- `10-keys-nvda.md`: NVDA 키 전체 목록
- `11-keys-jaws.md`: JAWS 키 전체 목록
- `12-plugins.md`: 플러그인
- `13-helping-turnover.md`: TurnOver 기여하기

---

## 11. 추후 Mac에서 이어갈 작업 체크리스트

1. **용어 최종 확정**: 위 표에서 `[검토 필요]` 항목(`리뷰 커서 vs 읽기 포인터`, `브라우즈 모드 vs 가상 커서`, `헤딩 vs 제목`, `선택/해제 vs 선택됨/선택 안 됨`, `사용 불가 vs 흐리게`) 결정.
2. **번역 파일 작성**:
   - `Resources/InfoPlist.xcstrings`에 `"ko"` 추가 (4개).
   - `Resources/Localizable.xcstrings`에 `"ko"` 추가 (2,920개 키를 카테고리별로 일괄 작성).
   - (선택) `Guides/ko/*.md` 작성 및 `make-guides.py`, `build.sh` 반영.
3. **Mac에서 컴파일 및 실제 청취 검증**:
   - `./build.sh --no-install` 실행 (`make-strings.py sync`·`compile` 및 전체 단위 테스트 통과 확인).
   - `./build.sh`로 `/Applications/TurnOver Developer.app` 설치 후 한국어 macOS 시스템 언어 + 한국어 음성(Yuna/Sora 등)으로 **설정 창, TurnOver 메뉴, Safari 브라우즈 모드, Word/TextEdit 타이핑·탐색**을 직접 들으며 어색한 어순·조사·속도감 교정.
   - 특히 `Languages.swift`의 한국어 감지(`ko`)와 한글 2벌식 IME 입력 에코 동작을 `~/Library/Application Support/TurnOver/logs/` 로그로 함께 확인.
4. **DCO 커밋 및 PR 정리**:
   - 모든 커밋에 `git commit -s` 필수.
   - 업스트림 PR 전, 이 준비용 문서(`docs/localization-ko-glossary.md`)를 PR에 포함할지 제외할지 정리.
