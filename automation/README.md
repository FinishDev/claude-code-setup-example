# automation/ — unattended run appendix (Premium package)

> English summary: Windows PowerShell 5.1 scripts that drive three official AI CLIs (Claude Code, Codex CLI, Antigravity CLI for Gemini) from Task Scheduler: a nightly blog draft and a weekly market research run where Gemini researches, Codex comments and Claude verifies. If Gemini fails, Claude takes over the research step. This folder is the **unattended run** part of the Premium package; the Standard package is the setup in `CLAUDE.md`, `.claude/` and `tests/`.

원본 저장소에서 실제로 돌고 있는 자동화 스크립트입니다. 공개용으로 설정 값만 예시로 바꿨습니다(`config.example.ps1`).
구독을 각 사 공식 CLI로만 씁니다. AI 웹 화면은 자동 조작하지 않습니다.

## 역할 나누기

| AI | 도구 | 맡는 일 |
|---|---|---|
| Claude | Claude Code (`claude -p`) | 지휘, 문서·블로그 초안, 조사 결과 검증, 최종 리포트 |
| Gemini | Antigravity CLI (`agy`) | 넓은 웹 검색 조사, 이미지 후보 생성 |
| Codex | Codex CLI (`codex exec`) | 영문 판매글 의견, 다른 관점의 코드 리뷰 |

조사(Gemini)와 검증(Claude)을 다른 AI에게 맡깁니다. 같은 AI가 둘 다 하면 같은 실수를 걸러내지 못합니다.

## 구성

| 파일 | 하는 일 | 실행 |
|---|---|---|
| `install-clis.ps1` | Claude Code·Codex 설치 (보안 프로그램 인증서 문제 대응 포함) | 한 번 |
| `login-clis.ps1` | Claude Code, Antigravity CLI 로그인 | 한 번 |
| `check-clis.ps1` | 세 CLI가 로그인되어 대화 없이 응답하는지 확인 | 직접 |
| `nightly-draft.ps1` | `notes/오늘날짜.md` → `drafts/`에 블로그 초안 (Claude) | 매일 23:30 자동 |
| `publish.ps1` | `approved: true`인 초안을 GitHub Pages에 push, dev.to에 교차 게시 (`-DryRun` 지원) | 검수 후 직접 |
| `weekly-research.ps1` | Gemini 조사 → Codex 영문 의견 → Claude 검증·리포트 → `research/`. Gemini가 실패하면 Claude가 대신 조사 | 매주 화 07:00 자동 |
| `make-image.ps1` | Gemini로 이미지 후보를 만들어 `assets/generated/`에 저장 | 필요할 때 직접 |
| `register-schedule.ps1` | 자동 작업을 작업 스케줄러에 등록 (`-Unregister`로 해제) | 한 번 |
| `lib.ps1` | 공통 함수 (CLI 호출, 로그, UTF-8 설정, front matter) | — |
| `config.example.ps1` | 설정 예시. `config.ps1`로 복사해서 채움 (`config.ps1`은 git에 올리지 않음) | — |

로그는 `automation/logs/`에 월별로 쌓입니다(git에 올리지 않음).

## 이 PC에서 만난 문제와 대응

| 문제 | 대응 |
|---|---|
| 보안 프로그램의 HTTPS 검사 인증서를 Node가 믿지 않아 설치·로그인 실패 | `NODE_OPTIONS=--use-system-ca` (Windows 인증서 저장소 사용) |
| PowerShell 창에서 `claude`, `codex`가 실행 정책에 막힘 | 사람이 직접 칠 때는 `claude.cmd`, `codex.cmd` |
| Gemini CLI 개인 계정 로그인이 막힘 | Antigravity CLI(`agy`)로 대체, 지시문은 stdin으로 |
| `agy` 옵션이 `- - s a n d b o x`처럼 쪼개져 전달됨 | 스플랫 배열을 `@( )`로 감쌈. `tests/`에 회귀 테스트 |
| BOM 없는 UTF-8 `.ps1`을 5.1이 한글 깨짐으로 파싱 실패 | 모든 `.ps1`을 UTF-8 BOM으로. 린트 규칙이 잡음 |

## 하루 흐름

1. 작업하면서 `notes/YYYY-MM-DD.md`에 메모
2. 밤 23:30에 초안 자동 생성 → `drafts/`
3. 다음 날 `/review-draft`로 검수, 사람이 `[확인 필요]`·`[CTA]`를 처리하고 `approved: true`
4. `.\automation\publish.ps1` (Claude Code에서는 실행 전에 항상 확인을 묻도록 설정)

## 지키는 선

- 마켓 등록과 고객 응답은 자동화하지 않습니다.
- AI 웹 화면(Deep Research 포함)은 자동 조작하지 않습니다.
- `[확인 필요]`가 남은 초안은 `publish.ps1`이 게시하지 않습니다.
