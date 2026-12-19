# Claude Code Setup Example — a real setup, verified item by item

**[한국어 안내는 아래에 있습니다](#한국어)**

A worked example of the **Claude Code setup** I deliver: a project `CLAUDE.md`, permission rules, a lint + test hook,
three skills/commands, tests, and a **setup verification report** that shows each item being exercised on purpose.

> This is **my own working repository**, not a customer project. It is a Windows PowerShell 5.1 automation repo
> that drives Claude Code, Codex CLI and Antigravity CLI (Gemini) on a schedule. I use this setup every day.
> Only the automation scripts are published; my plans, research and logs are not. Paths and settings are example values.

| Path | What's inside |
|---|---|
| [`report/`](report) | **The deliverable**: setup verification report — [English (md)](report/setup-verification-report.en.md) · [PDF](report/setup-verification-report.en.pdf) / [한국어 (md)](report/setup-verification-report.ko.md) · [PDF](report/setup-verification-report.ko.pdf) |
| [`CLAUDE.md`](CLAUDE.md) | Project memory: folders, hard rules, PowerShell 5.1 pitfalls, this PC's environment quirks |
| [`.claude/settings.json`](.claude/settings.json) | Permissions (allow / ask / deny) and the PostToolUse hook |
| [`.claude/hooks/check-ps1.ps1`](.claude/hooks/check-ps1.ps1) | After Claude edits a `.ps1`: PSScriptAnalyzer on that file + the Pester suite. Problems go back to Claude |
| [`.claude/skills/ps-automation/`](.claude/skills/ps-automation/SKILL.md) | Skill Claude loads by itself when writing automation scripts |
| [`.claude/commands/`](.claude/commands) | `/review-draft` (review last night's blog draft), `/check-automation` (CLIs, scheduled tasks, recent log) |
| [`tests/`](tests) | Pester 5 tests: pure functions, syntax of every script, a regression test for a real argument-splitting bug, "the example config holds only placeholders" |
| [`automation/`](automation) | **Premium appendix**: the unattended scripts themselves (nightly draft, weekly multi-AI research with fallback) |

## Verification at a glance

| Item | Exercised how | Result |
|---|---|---|
| Hook: tests | Re-introduced a real bug in `lib.ps1` | ✅ Claude was told the exact failing test, reverted |
| Hook: lint | Wrote a `.ps1` without BOM and with an empty `catch` | ✅ 2 findings reported |
| Hook: scope | Edited `.md` and files outside `automation/`, `tests/` | ✅ No run (0.4 s) |
| deny | Read a CLI credential file / write into `automation/logs/` | ✅ Blocked |
| ask | `publish.ps1 -DryRun` in headless mode | ✅ Not run without a human |
| allow | `Invoke-Pester` in headless mode | ✅ Ran without a prompt |
| Skill + 2 commands | Ran each in a fresh headless session | ✅ See report §3 |
| Real task | Weekly research run (Gemini → Codex → Claude) | ✅ See report §4 |
| Hook: hidden failures | A test whose `AfterAll` throws; a broken check-tool call; invalid input | ✅ All reported (V-13) |
| Cross-review by another AI | Codex reviewed the whole repo, 23 findings | 14 fixed and re-verified, 8 recorded for the automation scripts (report §6.2) |

## Using a different stack?

The structure stays the same; only the tools in the hook and the permission rules change.

| Stack | Lint / format in the hook | Tests in the hook | Typical `ask` / `deny` |
|---|---|---|---|
| PowerShell (this repo) | PSScriptAnalyzer | Pester | publish/schedule scripts, `git push`; credential files |
| TypeScript / Next.js | ESLint + Prettier (`--fix`) | Vitest / Jest (related tests) | `vercel deploy`, `supabase db push`; `.env*` |
| Python | Ruff (lint + format) | pytest (`-x`, changed module) | `alembic upgrade`, `twine upload`; `.env`, `~/.aws` |
| Java / Spring | Spotless or Checkstyle | `./gradlew test --tests` (changed class) | `flyway migrate`, prod profiles; `application-prod.yml` |
| Go | gofmt + go vet / golangci-lint | `go test ./pkg/...` | `terraform apply`; `*.tfvars` |

## Verify it yourself (Windows PowerShell 5.1)

```powershell
Install-Module PSScriptAnalyzer -Scope CurrentUser
Install-Module Pester -Scope CurrentUser -SkipPublisherCheck
Invoke-Pester -Path .\tests                                   # all passing
Invoke-ScriptAnalyzer -Path . -Recurse -Settings .\PSScriptAnalyzerSettings.psd1   # no output

# Run the hook by hand, as Claude Code would after editing lib.ps1
'{"tool_input":{"file_path":"automation/lib.ps1"}}' | powershell -NoProfile -File .\.claude\hooks\check-ps1.ps1; $LASTEXITCODE   # 0
```

Rebuild the report PDFs (needs Edge or Chrome): run `npm.cmd install`, then `npm.cmd run report:pdf`.

## Work with me

I'm a backend developer (6 years, Java/Spring). The Standard package is exactly this for your repository:
`CLAUDE.md`, three skills/commands, a format + test hook, permission rules and a verification report,
checked against one real task in your repo.

- Kmong (Korean): coming soon
- Fiverr (English): [Claude Code setup](https://www.fiverr.com/finishdev/set-up-claude-code-with-mcp-skills-and-hooks-for-your-codebase)

---

## 한국어

**Claude Code 도입 세팅의 실제 사례**입니다. 프로젝트용 `CLAUDE.md`, 권한 규칙, 린트·테스트 자동 실행 훅, 스킬·명령 3개, 테스트, 그리고 각 항목을 일부러 건드려 확인한 **세팅 검증 리포트**가 들어 있습니다.

> 고객 프로젝트가 아니라 **제가 매일 쓰는 저장소에 적용한 세팅**입니다. Claude Code·Codex·Gemini(Antigravity CLI)를 예약 실행하는 Windows PowerShell 자동화 저장소입니다. 자동화 스크립트만 공개하고 계획·조사 문서·로그는 넣지 않았습니다. 경로와 설정은 예시 값입니다.

| 경로 | 내용 |
|---|---|
| [`report/`](report) | **납품물 견본**: 세팅 검증 리포트 — [한국어(md)](report/setup-verification-report.ko.md) · [PDF](report/setup-verification-report.ko.pdf) |
| `CLAUDE.md` | 폴더 구성, 지키는 선, PowerShell 5.1 함정, 이 PC 환경 |
| `.claude/settings.json` | 권한(허용·확인·차단)과 훅 |
| `.claude/hooks/check-ps1.ps1` | Claude가 `.ps1`을 고치면 린트(PSScriptAnalyzer) + 테스트(Pester)를 돌려 결과를 Claude에게 돌려줌 |
| `.claude/skills/`, `.claude/commands/` | 자동화 스크립트 작성 규칙(스킬), `/review-draft`(블로그 초안 검수), `/check-automation`(자동화 점검) |
| `tests/` | Pester 테스트. 실제로 겪은 인자 쪼개짐 버그의 회귀 테스트 포함 |
| 교차 리뷰 | 다른 AI(Codex)가 저장소 전체를 리뷰. 23건 중 14건 반영·재검증, 자동화 스크립트 8건은 리포트 6.2절에 기록 |
| `automation/` | **프리미엄 패키지 부록**: 무인 실행 스크립트 원본 |

다른 스택이면 위 영어 표처럼 훅의 도구만 바뀝니다(TypeScript는 ESLint·Prettier·Vitest, Python은 Ruff·pytest, Java는 Spotless·Gradle test).

크몽 표준 패키지는 이 구성을 고객님 저장소에 맞춰 만들고, 실제 작업 1건으로 검증한 리포트까지 드리는 것입니다.
