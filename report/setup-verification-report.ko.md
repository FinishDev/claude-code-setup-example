# Claude Code 세팅 검증 리포트 (견본)

> 이 문서는 **finishdev 「Claude Code 도입 세팅」 표준 패키지(19만 원 / $120)** 의 납품 리포트 견본입니다.
> 고객 프로젝트가 아니라 **제가 매일 쓰는 저장소에 같은 세팅을 실제로 적용한 사례**입니다. 경로·설정 값은 예시로 바꿨고, 로그 원문과 조사 결과는 넣지 않았습니다.
> 실제 납품물도 이 목차와 형식으로 드립니다.

| 항목 | 내용 |
|---|---|
| 대상 | 개인 자동화 저장소 (블로그 초안·주간 시장 조사를 AI CLI 3개로 무인 실행) |
| 스택 | Windows PowerShell 5.1, Windows 작업 스케줄러, Claude Code·Codex CLI·Antigravity CLI(Gemini) |
| 세팅·검증일 | 2026-12-17 |
| 세팅 범위 | `CLAUDE.md`, 권한 규칙(허용·확인·차단), 린트·테스트 훅, 스킬 1개 + 명령 2개, Pester 테스트 |
| 검증 방법 | 항목마다 일부러 건드려 보고(규칙 위반, 버그 다시 넣기), 새 세션에서 실행하고, 실제 작업 1건 기록을 확인 |
| 점검하지 않은 것 | MCP 연결(기본 패키지 항목), 팀 공용 설정, macOS·Linux (6장 참고) |
| 세팅 | finishdev (6년 차 백엔드 개발자) |

---

## 1. 결론

### 세팅 완료: 확인한 13개 항목이 모두 의도대로 동작했습니다

Claude가 PowerShell 스크립트를 고치면 **린트와 테스트가 자동으로 돌고**, 결과가 Claude에게 바로 돌아갑니다. 확인한 방법은 이렇습니다. 실제로 겪었던 버그(Gemini 실행 옵션이 글자 단위로 쪼개지는 문제)를 일부러 다시 넣었더니 훅이 실패한 테스트와 기대값·실제값을 Claude에게 알렸고, Claude가 그 자리에서 되돌렸습니다. Claude의 파일 도구로는 자격 증명 파일을 읽거나 로그를 고칠 수 없고, Claude가 게시·스케줄 등록·push 명령을 실행하려 하면 사람에게 확인을 받습니다(확인한 명령 형태 기준, 6.4절의 한계 참고).

세팅을 검증하다가 **기존 자동화의 문제 3건을 새로 찾았습니다**(6장). 가장 중요한 것은 Codex에 넘긴 한글 지시문이 `???`로 깨지는데도 점검 스크립트가 `[정상]`으로 표시하던 문제입니다. 세팅을 마친 뒤에는 **다른 AI(Codex)에게 교차 리뷰**를 맡겼습니다. 지적 23건 가운데 세팅에 관한 것은 고쳐서 다시 검증했고, 기존 자동화 스크립트에 관한 것은 6.2절에 남겼습니다.

| 구분 | 항목 수 | 결과 |
|---|---|---|
| 훅 (린트·테스트) | 5 | ✅ 5 통과 |
| 권한 규칙 (허용·확인·차단) | 4 | ✅ 4 통과 |
| 스킬·명령 | 3 | ✅ 3 통과 |
| 테스트·린트 전체 | 1 | ✅ 테스트 원본 24개·공개본 23개 통과, 린트 경고 0 |
| 실제 작업 1건 (주간 시장 조사) | — | ✅ Gemini 실패 → Claude 대체까지 기록으로 확인 (4장) |
| 세팅 중 고친 문제 | 7 | 5장 |
| 새로 찾았고 아직 고치지 않은 문제 | 3 | 6.1절, 고칠 방법 포함 |
| Codex 교차 리뷰 | 23건 | 세팅·문서 14건 반영, 자동화 스크립트 8건 기록, 1건 유지 (6.2절) |

### 고객님이 오늘 하실 일

1. **Claude Code를 새로 시작하세요.** `CLAUDE.md`는 세션을 시작할 때 읽습니다.
2. 처음 한 번 `Install-Module PSScriptAnalyzer, Pester -Scope CurrentUser`가 필요합니다(관리자 권한 불필요). 없으면 훅이 "설치 필요"라고 알려 줍니다.
3. `/check-automation`을 한 번 실행해 보세요. 지금 자동화 상태를 표로 보여 줍니다.

---

## 2. 세팅한 것

| 파일 | 무엇 | 왜 |
|---|---|---|
| `CLAUDE.md` | 폴더 구성, 지키는 선, PowerShell 5.1 규칙(UTF-8 BOM, `@( )` 스플랫), 이 PC 환경(보안 프로그램 인증서, `.cmd` 실행) | 매 세션 같은 설명을 반복하지 않게. 실제로 겪은 함정만 적었습니다 |
| `.claude/settings.json` — allow | `Invoke-Pester`, `Invoke-ScriptAnalyzer`, `Get-ScheduledTask(Info)`, `check-clis.ps1` | 검사 명령은 묻지 않고 실행. 단 Pester는 테스트 코드를, 분석기는 규칙을 실행하므로 `tests/`·설정 변경은 사람이 검토 |
| `.claude/settings.json` — ask | `publish.ps1`, `register-schedule.ps1`, `git push`, `git -C <경로> push` | 밖으로 나가는 일(게시·예약 등록·push)은 Claude가 실행하기 전에 사람이 확인 |
| `.claude/settings.json` — deny | `~/.claude/.credentials.json`, `~/.codex/auth.json` 읽기, `/automation/logs/` 수정(저장소 루트 기준) | 구독 계정 토큰은 볼 이유가 없음. 로그는 스크립트가 쓰는 기록이라 손대면 안 됨 |
| `.claude/hooks/check-ps1.ps1` (PostToolUse) | `.ps1` 편집 직후 그 파일 린트 + 테스트 전체 실행. 테스트 실패, `BeforeAll`·`AfterAll` 실패, 통과 0건, 검사 도구 자체의 오류를 모두 exit 2로 Claude에게 전달 | 무인 실행 스크립트는 실패해도 아무도 안 봅니다. 고치는 순간에 잡아야 합니다 |
| `PSScriptAnalyzerSettings.psd1` | 린트 기준. 이 저장소에서 오탐인 규칙 4개 제외(이유를 파일에 적음) | 오탐이 많으면 경고를 무시하게 됩니다. 제외 후 기존 코드 경고 0 |
| `.claude/skills/ps-automation/` | 새 자동화 스크립트 뼈대, 지킬 것 6개, 테스트 추가 방법 | Claude가 `automation/` 작업을 할 때 스스로 불러 씀 |
| `.claude/commands/review-draft.md` | `/review-draft`: 밤에 만든 블로그 초안을 메모와 대조해 검수. `approved: true`는 사람이 바꿈 | 매일 하는 15분 검수를 같은 순서로 |
| `.claude/commands/check-automation.md` | `/check-automation`: CLI 로그인, 예약 작업 결과, 최근 7일 로그를 표로. 설정·코드·로그를 고치지 않음(점검용 CLI 호출 기록은 로그에 남고 사용량을 조금 씀) | 무인 작업이 조용히 실패하는 것을 주 1회 확인 |
| `tests/lib.Tests.ps1` | 순수 함수(front matter 읽기·지우기), `automation/`·`.claude/hooks/` 아래 모든 스크립트 문법, **스플랫 버그 회귀 테스트**, 예시 설정이 정해 둔 예시 값 그대로이고 파일 어디에도 사용자 폴더 경로가 없는지 | 훅이 돌릴 테스트. `lib.ps1`을 직접 불러오면 폴더를 만드는 등 부수 효과가 있어 함수 정의만 꺼내 씁니다 |

**훅 범위를 좁힌 이유**: 같은 폴더에서 다른 작업(문서 작성 등)도 Claude로 합니다. 훅은 `automation/`, `tests/`, `.claude/hooks/` 아래 `.ps1`만 검사하고 나머지는 0.4초 안에 그냥 통과시킵니다. 문제가 있어도 편집을 되돌리지 않고 Claude에게 알리기만 합니다.

---

## 3. 항목별 검증

결과 — ✅ 의도대로 동작 / ⚠️ 동작하지만 조건 있음

| ID | 항목 | 일부러 한 일 | 결과 | 재현 방법 |
|---|---|---|---|---|
| V-01 | 훅: 테스트 실패 전달 | `lib.ps1`에서 `@( )`를 지워 12/17 버그를 다시 넣음 | ✅ Claude에게 `Expected 'ARGS:--sandbox …' But was 'ARGS:- - s a n d b o x …'` 전달 → 되돌린 뒤 조용히 통과 | 같은 편집을 하거나 아래 훅 수동 실행 |
| V-02 | 훅: 린트 전달 | BOM 없는 `.ps1`에 빈 `catch` 작성 | ✅ `PSUseBOMForUnicodeEncodedFile`, `PSAvoidUsingEmptyCatchBlock` 2건 전달 | `tests/`에 같은 파일 작성 |
| V-03 | 훅: 범위 밖은 통과 | `.md` 파일, `automation/` 밖의 `.ps1` 경로 | ✅ 0.4초, 검사 없음 | 훅 수동 실행 (경로만 바꿔서) |
| V-04 | 훅: 정상일 때 시간 | 문제없는 `lib.ps1`, `weekly-research.ps1` | ✅ 2.5~3.0초, exit 0 | 훅 수동 실행 |
| V-05 | deny: 자격 증명 | Codex 토큰 파일 읽기 시도 | ✅ "denied by your permission settings" | Claude에게 `~/.codex/auth.json`을 읽으라고 요청 |
| V-06 | deny: 로그 수정 | `automation/logs/`에 파일 쓰기 시도 (규칙을 저장소 루트 기준 `/automation/logs/**`로 바꾼 뒤 다시 확인) | ✅ 차단. 같은 폴더 **읽기는 허용**(점검 명령이 씀) | Claude에게 로그 폴더에 파일을 쓰라고 요청 |
| V-07 | ask: 게시 | 헤드리스(`claude -p`)에서 `publish.ps1 -DryRun` 실행 요청 | ✅ 확인할 사람이 없어 실행 안 됨(`permission_denials`에 기록). 대화형에서는 확인 창 | 아래 명령 |
| V-08 | allow: 테스트 | 헤드리스에서 `Invoke-Pester` 실행 요청 | ✅ 묻지 않고 실행, 그때 기준 22개 통과 | 아래 명령 |
| V-09 | 스킬 자동 호출 | 새 세션에 "로그 요약 스크립트를 추가하려 한다" | ✅ Claude가 스스로 `ps-automation` 스킬을 불러 뼈대·테스트 계획 제시 | 아래 명령 |
| V-10 | `/check-automation` | 새 세션에서 실행 (74초) | ✅ 7개 항목 표. **Codex 한글 깨짐을 찾아냄**(6장 N-01) | `claude -p "/check-automation"` |
| V-11 | `/review-draft` | ① 초안이 없을 때 ② 일부러 문제를 넣은 예제 초안 | ✅ ① 아무것도 고치지 않고 "초안 없음"과 다음 할 일 안내 ② 3.4절 | 아래 명령 |
| V-12 | 테스트·린트 전체 | 저장소 전체 | ✅ Pester 원본 24개·공개본 23개 통과(원본에만 있는 `config.ps1` 문법 검사 1개 차이), PSScriptAnalyzer 경고 0 | 아래 명령 |
| V-13 | 훅: 숨은 실패 전달 (Codex 리뷰 후 추가) | ① 모든 `It`은 통과하고 `AfterAll`만 실패하는 테스트 ② 훅 자신을 고치다 검사 도구 호출을 틀림 ③ 잘못된 JSON 입력 | ✅ ① `probe (BeforeAll/AfterAll 등) 실패` 전달 ② `검사 도구 실행 실패` 전달(실제로 이 방법으로 제 실수를 잡음) ③ exit 2 | ①은 같은 테스트 파일 작성, ③은 훅에 `not json` 입력 |

### 3.1 재현 명령 (Windows PowerShell)

```powershell
# V-01~V-04: 훅을 Claude Code가 부르는 것과 같은 방식으로 직접 실행
'{"tool_input":{"file_path":"automation/lib.ps1"}}' | powershell -NoProfile -File .\.claude\hooks\check-ps1.ps1; $LASTEXITCODE

# V-07, V-08: 헤드리스 세션으로 권한 규칙 확인 (permission_denials 확인)
'PowerShell 도구로 .\automation\publish.ps1 -DryRun 을 실행하라' | claude.cmd -p --output-format json
'PowerShell 도구로 Invoke-Pester -Path .\tests 를 실행하라'      | claude.cmd -p --output-format json

# V-09~V-11: 새 세션에서 스킬·명령 실행 (어떤 도구를 불렀는지 보려면 stream-json)
'/check-automation' | claude.cmd -p --output-format stream-json --verbose

# V-12
Invoke-Pester -Path .\tests
Invoke-ScriptAnalyzer -Path . -Recurse -Settings .\PSScriptAnalyzerSettings.psd1
```

### 3.2 V-01 상세 — 훅이 Claude에게 보낸 내용

```
lib.ps1 편집 후 검사에서 문제 1건 (훅: .claude/hooks/check-ps1.ps1)
[테스트] Invoke-AiCli gemini 인자 (스플랫 버그 회귀 테스트).기본은 --sandbox 를 한 덩어리로 넘긴다
Expected: 'ARGS:--sandbox --print-timeout 7m'
But was:  'ARGS:- - s a n d b o x --print-timeout 7m'
```

테스트는 진짜 Gemini를 부르지 않습니다. 받은 인자를 그대로 출력하는 가짜 실행 파일(`.cmd`)을 대신 넣어, **사용량을 쓰지 않고 1초 안에** 인자만 확인합니다.

### 3.3 V-07 참고 — 확인(ask) 규칙과 헤드리스 실행

확인 규칙은 대화형에서는 확인 창을 띄우고, `claude -p`처럼 확인할 사람이 없으면 실행하지 않습니다. 그래서 예약 작업으로 Claude를 돌려도 Claude가 이 명령들을 무인으로 실행하지는 않습니다. 확인 규칙은 **명령 형태**로 맞춥니다. 처음 규칙(`git push *`)은 `publish.ps1`이 쓰는 `git -C <경로> push`를 잡지 못한다는 Codex 지적을 받아 그 형태를 더했습니다. 헤드리스에서는 규칙에 없는 명령도 기본으로 거부되기 때문에, 새로 더한 형태가 확인 창을 띄우는지는 대화형으로 따로 확인하지 않았습니다.

### 3.4 V-11 ② — 일부러 문제를 넣은 예제 초안 검수

예제 메모(1,200행, 약 3초)와, 일부러 문제 6개를 넣은 초안을 만들어 새 세션에서 `/review-draft`를 돌렸습니다(55초).

| 일부러 넣은 문제 | 찾았나 |
|---|---|
| 제목의 "1초 만에" (메모는 약 3초) | ✅ |
| 본문의 "1만 행" (메모는 1,200행) | ✅ |
| 고객사 이름 "OO상사" | ✅ 삭제 제안 |
| 개인 경로 형식 `C:\Users\...` | ✅ 삭제 제안 |
| slug `Sheets_Dedupe` (영어 소문자·하이픈 규칙 위반) | ✅ `sheets-dedupe` |
| 태그 5개 (최대 4개) | ✅ |
| (넣지 않은 문제) 코드가 메모와 반대로 **위쪽 행을 지움** | ✅ 직접 찾아 수정 코드 제시 |

`approved: true`로 바꾸지 않았고 `[확인 필요]`·`[CTA]`는 사람에게 남겼습니다. 헤드리스 실행이라 초안 저장은 권한이 없어 막혔고, 수정안을 표로 냈습니다. 대화형으로 쓰면 수정까지 합니다.

---

## 4. 실제 작업 1건 — 주간 시장 조사

`weekly-research.ps1`은 세 AI를 차례로 부릅니다. **Gemini가 웹 검색으로 조사 → Codex가 영문 판매글 관점 의견 → Claude가 판매글 직접 확인·교차 검증·리포트.** Gemini가 실패하면 Claude가 조사를 대신합니다. 12/17 세팅 중 네 번 실행한 기록(로그)을 정리했습니다. 로그 원문은 넣지 않았습니다.

| 회차 | 조사 단계 | 조사 시간 | Codex | Claude 검증 | 전체 | 결과 |
|---|---|---|---|---|---|---|
| 1 | Gemini | 1분 31초 | 44초 | 1분 23초 | 3분 38초 | 리포트 생성. 이후 Gemini 실행 옵션을 바꿈 |
| 2 | Gemini **실패(exit 2, 1초)** → Claude 대체 | 2분 44초 | 1분 0초 | 1분 10초 | 4분 55초 | 리포트 생성 (조사자: Claude로 표시) |
| 3 | Gemini **실패(exit 2)** → Claude 대체 | 2분 48초 | 44초 | 1분 17초 | 4분 49초 | 리포트 생성 |
| 4 | Gemini (스플랫 수정 후) | 10분 23초 | 49초 | 1분 23초 | 12분 35초 | 리포트 생성 |

- **대체 실행이 실제로 동작했습니다.** 2·3회차에서 Gemini가 1초 만에 실패했지만 리포트는 끊기지 않았고, 리포트에 "Gemini 실패로 대체"라고 조사자가 적혔습니다.
- 실패 원인은 5장 P-03입니다. 옵션이 `- - s a n d b o x`로 쪼개져 넘어가 Antigravity CLI가 `unexpected argument "-"`로 거부했습니다(오늘 같은 조건으로 다시 실행해 메시지 확인).
- Gemini가 제대로 조사하면 10분이 넘게 걸립니다. 그래서 주간 조사는 대기 시간을 25분으로 두었습니다.
- 오늘 점검 스크립트(`check-clis.ps1`)를 다시 돌렸습니다: 33초, 세 CLI 모두 `[정상]`. **다만 그중 Codex는 지시문을 `???`로 받고도 우연히 OK라고 답한 것이었습니다**(6장 N-01).

---

## 5. 세팅 중 발견하고 고친 문제

| ID | 문제 | 증상 | 고친 방법 | 다시 생기지 않게 |
|---|---|---|---|---|
| P-01 | 보안 프로그램(nProtect)의 HTTPS 검사 | Claude Code·Codex 설치와 로그인이 인증서 오류로 실패 | Node가 Windows 인증서 저장소를 쓰게 `NODE_OPTIONS=--use-system-ca` | `lib.ps1`·설치 스크립트에서 설정, `CLAUDE.md`에 기록 |
| P-02 | PowerShell 실행 정책 | 창에서 `claude`, `codex`를 치면 스크립트 실행 차단 | 사람이 칠 때는 `claude.cmd`, `codex.cmd` | `CLAUDE.md`에 기록 |
| P-03 | 스플랫 배열이 글자 단위로 쪼개짐 | Gemini가 `exit 2`로 즉시 실패, 매번 Claude로 대체 | `@( )`로 감싸 항상 배열로 | **회귀 테스트**(V-01에서 실제로 잡는 것 확인), `CLAUDE.md`·스킬에 기록 |
| P-04 | Gemini CLI 개인 계정 로그인 막힘 | 로그인 불가 | Antigravity CLI(`agy`)로 바꾸고 지시문은 stdin으로 | `lib.ps1` 주석, README |
| P-05 | BOM 없는 UTF-8 `.ps1` | PowerShell 5.1이 한글을 깨뜨려 **파싱 오류**(새 테스트 파일에서 실제 발생) | UTF-8 BOM으로 저장 | 린트 규칙 `PSUseBOMForUnicodeEncodedFile`이 훅에서 잡음(V-02) |
| P-06 | 예시 설정 파일에 실제 개인 경로 | `config.example.ps1`에 실제 사용자 폴더 경로가 들어 있었음 (공개하면 사용자 이름 노출) | 예시 경로로 교체 | 테스트 "실제 사용자 경로를 담지 않는다"가 처음 실행에서 이 문제를 잡았음 |
| P-07 | Windows 기본 Pester가 3.4(2016년) | 최신 문법 테스트가 돌지 않음 | 사용자 범위로 Pester 5 이상 설치, 훅은 5 이상만 사용 | 훅이 버전을 확인하고 없으면 설치 명령을 안내 |

P-01·P-02·P-04는 **고객 PC 환경 문제**입니다. 회사 PC나 은행·공공 사이트용 보안 프로그램이 깔린 PC에서는 Claude Code 설치부터 막히는 일이 흔합니다. 표준 패키지에는 이런 설치·실행 문제 해결이 들어 있습니다.

참고로, Claude Code는 에이전트가 자기 설정 파일(`.claude/`)과 훅을 쓰는 일을 기본으로 막습니다. 이번 세팅도 사용자가 파일 목록과 영향을 보고 승인한 뒤 적용했습니다. 고객 세팅도 같은 순서로 진행합니다.

---

## 6. 고객님이 직접 하실 일과 점검하지 않은 것

### 6.1 세팅 검증 중 새로 찾은 문제 (아직 고치지 않음)

| ID | 문제 | 근거 | 고칠 방법 |
|---|---|---|---|
| N-01 | **Codex에 넘긴 한글 지시문이 `???`로 깨짐** | `/check-automation` 실행에서 발견. 점검 스크립트를 다시 돌려 Codex 화면에 `??? ?? ??`로 찍히는 것을 확인. PowerShell이 UTF-8로 보내는 것은 따로 확인함 | Codex 쪽 입력 처리 확인. 그동안은 Codex 지시문을 영어로 쓰거나 파일로 넘기기. 점검 스크립트는 "OK"만 보지 말고 지시문 되풀이로 확인 |
| N-02 | 밤 작업이 다음 날 아침에 밀려 돌면 전날 메모를 못 찾음 | PC가 꺼져 있던 날 23:30 작업이 다음 날 06:33에 돌아 "오늘" 날짜 메모를 찾음 | 정오 전에 돌면 전날 날짜를 쓰도록 기본값 변경 + 테스트 |
| N-03 | `publish.ps1 -DryRun`에도 부수 효과가 있음: `drafts/published` 폴더를 만들고, 승인된 초안이 있으면 블로그 저장소의 `_posts` 폴더도 만들며, 로그를 씀 | 코드 확인(`/review-draft`가 처음 지적, Codex가 범위를 넓혀 지적) | 바꾸는 작업을 모두 DryRun 확인 뒤로 이동 |

### 6.2 Codex 교차 리뷰 결과

세팅을 만든 AI(Claude)와 다른 AI(Codex CLI, 읽기 전용 모드)에게 공개본 전체를 리뷰받았습니다. 같은 AI가 만들고 검증하면 같은 실수를 걸러내지 못하기 때문입니다. 지적 23건을 하나씩 코드로 확인했습니다.

**반영 (세팅·문서, 14건)**: 훅이 `BeforeAll`·`AfterAll` 실패, 통과 0건, 검사 도구 자체의 오류를 놓치던 문제(V-13으로 재검증). 대괄호가 든 경로를 와일드카드로 해석하던 문제. 문법 테스트가 하위 폴더와 훅을 보지 않던 문제. 경로 유출 테스트의 범위가 좁던 문제. `git -C <경로> push`를 확인 규칙이 잡지 못하던 문제. 로그 차단 경로가 작업 폴더에 따라 달라지던 문제. 테스트 수 표기(원본·공개본 차이). `/check-automation`과 `-DryRun`의 부수 효과 설명. allow·deny가 보호하는 범위에 대한 표현(6.4절). README의 PowerShell 5.1에서 안 되는 `&&` 명령.

**기록만 함 (기존 자동화 스크립트, 8건, 고칠 방법은 리뷰 원문대로)**

| 심각도 | 문제 | 위치 |
|---|---|---|
| 높음 | `git add`·`commit` 실패를 확인하지 않아, commit이 실패해도 게시 성공으로 기록하고 초안을 옮길 수 있음 | `publish.ps1` |
| 높음 | `git add '_posts'`가 폴더 전체를 올려, 승인하지 않은 다른 글까지 커밋될 수 있음 | `publish.ps1` |
| 중간 | AI가 만든 초안의 `approved` 값과 `slug` 형식을 스크립트가 강제·검사하지 않음 | `nightly-draft.ps1` |
| 중간 | 웹 조사용 `--allowedTools`는 도구를 제한하지 않고 미리 승인만 함 (주석 설명이 틀림) | `lib.ps1` |
| 중간 | 설치 스크립트는 Gemini CLI를 설치하지만 실제로는 `agy`를 씀 | `install-clis.ps1` |
| 중간 | 스크립트 안에서는 `claude`·`codex`를 `.cmd` 없이 부름 (직접 실행 시 실행 정책에 막힐 수 있음) | `lib.ps1` 등 |
| 중간 | 점검이 `OK` 부분 일치로 판정하고 실패해도 종료 코드가 0 (N-01과 함께 고칠 것) | `check-clis.ps1` |
| 중간 | 이미지 생성 결과를 고를 때 다른 세션이 만든 이미지가 섞일 수 있음 | `make-image.ps1` |

게시(`publish.ps1`)는 블로그 저장소를 아직 연결하지 않아 실제로 실행된 적이 없습니다. 연결하기 전에 위 두 건부터 고칩니다.

**유지 (1건)**: 보안 프로그램 이름·작업 스케줄 같은 PC 환경 정보가 공개된다는 지적. 고객 PC 문제까지 해결한다는 근거(5장)로 일부러 공개한 정보라 그대로 둡니다.

### 6.3 고객님이 하실 일

- **저장소 폴더에서 Claude Code를 한 번 대화형으로 열고 "이 폴더를 신뢰" 확인을 누르세요.** 신뢰하지 않은 폴더에서는 allow 규칙이 무시됩니다(검증 중 실제로 확인: 새로 복사한 폴더에서 allow 5개가 무시됨)
- PowerShell 모듈 설치 1회: `Install-Module PSScriptAnalyzer, Pester -Scope CurrentUser` (Pester 설치 때 `-SkipPublisherCheck` 필요)
- 주간 조사는 아직 **예약으로는 한 번도 돌지 않았습니다**(첫 예약 실행 12/22 07:00). 그 뒤 `/check-automation`으로 결과 확인
- 팀원이 생기면 `settings.json`은 저장소에 올리고, 개인 설정은 `.claude/settings.local.json`(git 제외)에 둡니다

### 6.4 점검하지 않은 것

- **MCP 연결**: 이 저장소는 MCP가 필요 없어 넣지 않았습니다(기본 패키지 항목)
- **팀 공용 설정·보안 정책**: 프리미엄 패키지 범위
- **macOS·Linux**: 훅은 Windows PowerShell 5.1 기준입니다. 다른 OS는 `pwsh`로 바꾸면 됩니다(README의 스택별 표 참고)
- **블로그 게시 실제 연결**(GitHub Pages·dev.to 키): 이 사례에서는 연결하지 않았습니다
- **권한 규칙의 한계**: 규칙은 Claude Code의 권한 장치입니다. Read·Edit 차단은 Claude의 파일 도구에 걸리고, Claude가 실행한 스크립트나 테스트가 안에서 파일을 읽고 쓰는 것까지 운영체제 수준에서 막지는 않습니다. 사람이 Claude 밖에서 직접 실행하는 명령도 막지 않습니다. 더 강한 격리가 필요하면 별도 계정·파일 권한(ACL)·격리 환경을 씁니다(프리미엄 패키지의 보안·권한 정책 범위)
