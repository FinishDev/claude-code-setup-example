# AI 자동화 저장소 (블로그 초안·주간 시장 조사)

1인 개발자의 작업 저장소다. 문서(`docs/`, `research/`)와 Windows PowerShell 자동화(`automation/`)로 이루어져 있다.
자동화는 Claude Code·Codex CLI·Antigravity CLI(Gemini)를 각 사 공식 CLI로만 부른다. AI 웹 화면은 자동 조작하지 않는다.

> 공개본 안내: 이 파일은 원본 저장소에서 실제로 쓰는 CLAUDE.md다. 공개본에는 `automation/`, `tests/`, `.claude/`만 들어 있고 `docs/`, `research/`, `notes/`, `drafts/`는 비공개다.

## 폴더

| 폴더 | 내용 |
|---|---|
| `automation/` | PowerShell 5.1 스크립트. `lib.ps1`이 공통 함수(Invoke-AiCli, Write-Log, Get-FrontMatter). 구성은 `automation/README.md` |
| `tests/` | Pester 5 테스트. `Invoke-Pester -Path .\tests` |
| `notes/` → `drafts/` | 작업 메모 → 밤마다 블로그 초안 (`nightly-draft.ps1`) |
| `research/` | 주간 시장 조사 결과 (`weekly-research.ps1`) |
| `docs/` | 계획·의도·판매글 문서 |

## 지키는 선

- 크몽·Fiverr 등록, 고객 응답, 게시(`publish.ps1`), 작업 스케줄러 등록(`register-schedule.ps1`), `git push`는 사람이 확인한 뒤에만 한다.
- `automation/config.ps1`, `automation/logs/`는 git에 올리지 않는다. 로그는 스크립트가 쓰는 기록이라 손으로 고치지 않는다.
- 공개물에는 실제 경로(`C:\Users\<이름>`), 실명, 이메일, 키·토큰을 넣지 않는다. 예시 값으로 바꾼다.
- 초안에 `[확인 필요]`가 남아 있으면 게시하지 않는다.

## PowerShell 스크립트를 고칠 때

- 대상은 **Windows PowerShell 5.1**이다. `.ps1`은 **UTF-8 BOM**으로 저장한다(BOM이 없으면 5.1이 한글을 깨뜨려 파싱 오류).
- 새 스크립트는 `. "$PSScriptRoot\lib.ps1"`로 시작하고, 기록은 `Write-Log`, AI 호출은 `Invoke-AiCli`로 한다.
- 스플랫할 옵션 배열은 `@( )`로 감싼다. 원소 1개 배열이 문자열로 풀리면 글자 단위로 쪼개져 넘어간다.
- `.ps1`을 고치면 훅이 PSScriptAnalyzer(`PSScriptAnalyzerSettings.psd1`)와 Pester를 자동으로 돌린다. 보고된 문제는 고치고 끝낸다.
- 순수 함수를 바꾸거나 버그를 고치면 `tests/`에 테스트를 더한다.

## 이 PC 환경

- 보안 프로그램(nProtect)의 HTTPS 검사 때문에 Node 기반 CLI는 `NODE_OPTIONS=--use-system-ca`가 필요하다(`lib.ps1`이 설정).
- 사람이 PowerShell 창에서 직접 실행할 때는 `claude.cmd`, `codex.cmd`처럼 `.cmd`를 붙인다(실행 정책). `agy`는 exe라 그대로.
- `agy`(Gemini)에는 지시문을 `-p` 없이 stdin으로 넘긴다.
