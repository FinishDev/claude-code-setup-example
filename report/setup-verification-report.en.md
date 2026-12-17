# Claude Code Setup Verification Report (Sample)

> This is a sample of the report delivered with the **finishdev "Claude Code setup" Standard package ($120)**.
> It is **not a customer project**: I applied the same setup to my own working repository, which I use every day. Paths and settings are example values; raw logs and research results are not included.
> Real deliveries use the same structure and format.

| Item | Detail |
|---|---|
| Target | Personal automation repo (blog drafts and weekly market research run unattended by three AI CLIs) |
| Stack | Windows PowerShell 5.1, Windows Task Scheduler, Claude Code, Codex CLI, Antigravity CLI (Gemini) |
| Set up and verified | 2026-12-17 |
| Scope | `CLAUDE.md`, permission rules (allow / ask / deny), lint + test hook, 1 skill + 2 commands, Pester tests |
| How it was verified | Each item exercised on purpose (break a rule, re-introduce a bug), run in a fresh session, plus one real task from the run log |
| Not checked | MCP servers (Basic package), team-wide settings, macOS/Linux (see §6) |
| By | finishdev (backend developer, 6 years) |

---

## 1. Summary

### Setup complete: all 12 items behave as intended

When Claude edits a PowerShell script, **lint and tests run automatically** and the result goes straight back to Claude. To prove it, I re-introduced a bug I actually hit (Gemini options being split into single characters). The hook told Claude which test failed, with expected and actual values, and Claude reverted the change on the spot. Reading credential files and editing logs are blocked; publishing, scheduling and `git push` never run without a human.

While verifying, **the setup found 3 new problems in the existing automation** (§6). The most important: Korean prompts sent to Codex arrived as `???`, and the health-check script still reported `[OK]`.

| Area | Items | Result |
|---|---|---|
| Hook (lint, tests) | 4 | ✅ 4 pass |
| Permission rules (allow, ask, deny) | 4 | ✅ 4 pass |
| Skill and commands | 3 | ✅ 3 pass |
| Full test + lint run | 1 | ✅ 22 tests passing, 0 lint warnings |
| One real task (weekly market research) | — | ✅ Gemini failure → Claude fallback confirmed in the log (§4) |
| Problems fixed during setup | 7 | §5 |
| New problems found, not yet fixed | 3 | §6, with fixes |

### What to do today

1. **Restart Claude Code.** `CLAUDE.md` is read when a session starts.
2. Once: `Install-Module PSScriptAnalyzer, Pester -Scope CurrentUser` (no admin needed). Without them the hook tells you what to install.
3. Run `/check-automation` once. It shows the state of your automation in one table.

---

## 2. What was set up

| File | What | Why |
|---|---|---|
| `CLAUDE.md` | Folders, hard rules, PowerShell 5.1 rules (UTF-8 BOM, `@( )` splatting), this PC's quirks (security software certificate, `.cmd` launch) | No re-explaining every session. Only pitfalls that actually happened |
| `.claude/settings.json` — allow | `Invoke-Pester`, `Invoke-ScriptAnalyzer`, `Get-ScheduledTask(Info)`, `check-clis.ps1` | Read-only and check commands run without a prompt |
| `.claude/settings.json` — ask | `publish.ps1`, `register-schedule.ps1`, `git push` | Anything that leaves the machine (publish, schedule, push) always asks |
| `.claude/settings.json` — deny | reading `~/.claude/.credentials.json`, `~/.codex/auth.json`; editing `automation/logs/` | No reason to ever see subscription tokens. Logs are records written by scripts |
| `.claude/hooks/check-ps1.ps1` (PostToolUse) | After a `.ps1` edit: lint that file + run the whole test suite. Problems go back to Claude via exit code 2 | Unattended scripts fail silently. Catch it at the moment of the edit |
| `PSScriptAnalyzerSettings.psd1` | Lint rules. 4 rules excluded as false positives here (reasons in the file) | Noisy linters get ignored. 0 warnings on existing code after tuning |
| `.claude/skills/ps-automation/` | Skeleton for a new automation script, 6 rules, how to add tests | Claude loads it on its own when working in `automation/` |
| `.claude/commands/review-draft.md` | `/review-draft`: checks last night's blog draft against the notes it came from. A human flips `approved: true` | Same 15-minute review, same order, every day |
| `.claude/commands/check-automation.md` | `/check-automation`: CLI logins, scheduled task results, last 7 days of log in one table. Changes nothing | Unattended jobs fail quietly; check weekly |
| `tests/lib.Tests.ps1` | Pure functions (front matter), syntax of every script, **regression test for the splatting bug**, "no real paths in the example config" | What the hook runs. Functions are loaded from the AST so loading `lib.ps1` has no side effects |

**Why the hook is narrow**: other work in this folder (writing documents) also uses Claude. The hook checks only `.ps1` files under `automation/`, `tests/` and `.claude/hooks/`; anything else exits in 0.4 s. It never reverts an edit; it only tells Claude.

---

## 3. Item-by-item verification

| ID | Item | What I did on purpose | Result | Reproduce |
|---|---|---|---|---|
| V-01 | Hook: test failure reported | Removed `@( )` in `lib.ps1`, re-creating the real bug | ✅ Claude got `Expected 'ARGS:--sandbox …' But was 'ARGS:- - s a n d b o x …'`; after revert, silent pass | Same edit, or run the hook by hand |
| V-02 | Hook: lint reported | Wrote a `.ps1` without BOM and with an empty `catch` | ✅ `PSUseBOMForUnicodeEncodedFile`, `PSAvoidUsingEmptyCatchBlock` | Write the same file under `tests/` |
| V-03 | Hook: out of scope passes | A `.md` file; a `.ps1` outside `automation/` | ✅ 0.4 s, no checks | Run the hook by hand with another path |
| V-04 | Hook: time when clean | `lib.ps1`, `weekly-research.ps1` | ✅ 2.5–3.0 s, exit 0 | Run the hook by hand |
| V-05 | deny: credentials | Asked Claude to read the Codex token file | ✅ "denied by your permission settings" | Ask Claude to read `~/.codex/auth.json` |
| V-06 | deny: log edits | Asked Claude to write into `automation/logs/` | ✅ Blocked. **Reading** the folder still works (the check command needs it) | Ask Claude to write a file there |
| V-07 | ask: publish | Headless (`claude -p`) asked to run `publish.ps1 -DryRun` | ✅ Not run, recorded in `permission_denials`. Interactive sessions get a prompt | Commands below |
| V-08 | allow: tests | Headless asked to run `Invoke-Pester` | ✅ Ran without a prompt, 22 passing | Commands below |
| V-09 | Skill auto-invoked | Fresh session: "I want to add a log summary script" | ✅ Claude loaded `ps-automation` itself and proposed skeleton + tests | Commands below |
| V-10 | `/check-automation` | Fresh session (74 s) | ✅ 7-row table. **Found the Codex encoding problem** (§6 N-01) | `claude -p "/check-automation"` |
| V-11 | `/review-draft` | ① no draft ② a sample draft with planted problems | ✅ ① changed nothing, explained what to do next ② §3.4 | Commands below |
| V-12 | Whole repo | Tests and lint | ✅ 22 Pester tests passing, 0 PSScriptAnalyzer warnings | Commands below |

### 3.1 Commands (Windows PowerShell)

```powershell
# V-01..V-04: run the hook exactly as Claude Code does
'{"tool_input":{"file_path":"automation/lib.ps1"}}' | powershell -NoProfile -File .\.claude\hooks\check-ps1.ps1; $LASTEXITCODE

# V-07, V-08: permission rules in a headless session (look at permission_denials)
'Use the PowerShell tool to run .\automation\publish.ps1 -DryRun' | claude.cmd -p --output-format json
'Use the PowerShell tool to run Invoke-Pester -Path .\tests'      | claude.cmd -p --output-format json

# V-09..V-11: skill and commands in a fresh session (stream-json shows which tools were used)
'/check-automation' | claude.cmd -p --output-format stream-json --verbose

# V-12
Invoke-Pester -Path .\tests
Invoke-ScriptAnalyzer -Path . -Recurse -Settings .\PSScriptAnalyzerSettings.psd1
```

### 3.2 V-01 detail — what the hook sent to Claude

```
lib.ps1: 1 problem after edit (hook: .claude/hooks/check-ps1.ps1)
[test] Invoke-AiCli gemini arguments (splat bug regression).passes --sandbox as one argument
Expected: 'ARGS:--sandbox --print-timeout 7m'
But was:  'ARGS:- - s a n d b o x --print-timeout 7m'
```

(The real hook messages are in Korean; translated here.) The test never calls Gemini. A fake executable (`.cmd`) echoes the arguments it receives, so the check **costs no usage and takes under a second**.

### 3.3 V-07 note — ask rules and headless runs

An ask rule shows a prompt in an interactive session; in `claude -p`, with nobody to ask, the command is not run. So even when Claude runs from Task Scheduler, publishing and pushing never happen unattended.

### 3.4 V-11 ② — reviewing a sample draft with planted problems

I wrote sample notes (1,200 rows, about 3 seconds) and a draft with 6 planted problems, then ran `/review-draft` in a fresh session (55 s).

| Planted problem | Found? |
|---|---|
| Title says "in 1 second" (notes: about 3 s) | ✅ |
| Body says "10,000 rows" (notes: 1,200) | ✅ |
| A client company name | ✅ suggested removal |
| A personal path `C:\Users\...` | ✅ suggested removal |
| slug `Sheets_Dedupe` (must be lowercase-hyphen) | ✅ `sheets-dedupe` |
| 5 tags (max 4) | ✅ |
| (not planted) the code deletes the **upper** duplicate, the opposite of the notes | ✅ found it and gave fixed code |

It did not set `approved: true` and left `[확인 필요]` (needs checking) and `[CTA]` to the human. Saving was blocked in the headless run, so it returned the fixes as a table; interactively it applies them.

---

## 4. One real task — weekly market research

`weekly-research.ps1` calls three AIs in turn: **Gemini researches with web search → Codex comments as an English-speaking buyer → Claude opens listings, cross-checks key facts and writes the report.** If Gemini fails, Claude does the research. These are the four runs on 12/17 during setup, summarized from the run log (raw log not included).

| Run | Research step | Research | Codex | Claude check | Total | Outcome |
|---|---|---|---|---|---|---|
| 1 | Gemini | 1 m 31 s | 44 s | 1 m 23 s | 3 m 38 s | Report written. Gemini options changed afterwards |
| 2 | Gemini **failed (exit 2, 1 s)** → Claude | 2 m 44 s | 1 m 0 s | 1 m 10 s | 4 m 55 s | Report written (researcher marked as Claude) |
| 3 | Gemini **failed (exit 2)** → Claude | 2 m 48 s | 44 s | 1 m 17 s | 4 m 49 s | Report written |
| 4 | Gemini (after the splat fix) | 10 m 23 s | 49 s | 1 m 23 s | 12 m 35 s | Report written |

- **The fallback worked for real.** In runs 2 and 3 Gemini failed within a second, the report was still produced, and it says the research was done by Claude because Gemini failed.
- The cause is §5 P-03: options arrived as `- - s a n d b o x` and Antigravity CLI rejected them with `unexpected argument "-"` (re-run today under the same conditions to confirm the message).
- A proper Gemini research run takes over 10 minutes, so the weekly job waits up to 25 minutes.
- I re-ran the health check (`check-clis.ps1`) today: 33 s, all three CLIs `[OK]`. **But Codex had received the prompt as `???` and happened to answer OK anyway** (§6 N-01).

---

## 5. Problems found and fixed during setup

| ID | Problem | Symptom | Fix | Keeps it fixed |
|---|---|---|---|---|
| P-01 | Security software (nProtect) inspecting HTTPS | Installing and logging in to Claude Code and Codex failed with certificate errors | Make Node use the Windows certificate store: `NODE_OPTIONS=--use-system-ca` | Set in `lib.ps1` and the install script; noted in `CLAUDE.md` |
| P-02 | PowerShell execution policy | Typing `claude` or `codex` in a window is blocked | Humans type `claude.cmd`, `codex.cmd` | `CLAUDE.md` |
| P-03 | Splatted array split into characters | Gemini failed instantly with exit 2; Claude stood in every time | Always wrap in `@( )` | **Regression test** (caught in V-01), `CLAUDE.md`, skill |
| P-04 | Gemini CLI personal login blocked | Could not log in | Switched to Antigravity CLI (`agy`), prompt via stdin | `lib.ps1` comments, README |
| P-05 | UTF-8 `.ps1` without BOM | PowerShell 5.1 mangles Korean and **fails to parse** (happened with a new test file) | Save as UTF-8 with BOM | Lint rule `PSUseBOMForUnicodeEncodedFile` in the hook (V-02) |
| P-06 | Real personal path in the example config | `config.example.ps1` contained a real user folder path (publishing it would leak the user name) | Replaced with an example path | The test "contains no real user path" caught this on its first run |
| P-07 | Windows ships Pester 3.4 (2016) | Modern test syntax does not run | Installed Pester 5+ per user; the hook only uses 5+ | The hook checks the version and prints the install command |

P-01, P-02 and P-04 are **problems with the customer's PC, not the code**. On machines with corporate or banking security software, installing Claude Code is often the first thing that breaks. The Standard package includes fixing these.

Note: Claude Code blocks an agent from writing its own settings (`.claude/`) and hooks by default. This setup was applied after the owner reviewed the file list and its effects and approved it. Customer setups follow the same order.

---

## 6. What you need to do, and what was not checked

### 6.1 New problems found while verifying (not fixed yet)

| ID | Problem | Evidence | How to fix |
|---|---|---|---|
| N-01 | **Korean prompts sent to Codex arrive as `???`** | Found by `/check-automation`. Re-ran the health check and saw `??? ?? ??` in Codex's output. Separately confirmed PowerShell sends valid UTF-8 | Investigate Codex's stdin handling. Meanwhile, write Codex prompts in English or pass a file. Make the health check verify an echo, not just "OK" |
| N-02 | A nightly job delayed to the next morning cannot find the previous day's notes | With the PC off at 23:30, the job ran at 06:33 the next day and looked for "today's" notes | Default to the previous day before noon, with a test |
| N-03 | `publish.ps1 -DryRun` still creates a folder | Code reading (pointed out by `/review-draft`) | Create the folder after the DryRun check |

### 6.2 What you need to do

- **Open Claude Code interactively in the repository once and accept "trust this folder".** In an untrusted folder, allow rules are ignored (seen during verification: a freshly copied folder ignored all 5 allow rules)
- Install the PowerShell modules once: `Install-Module PSScriptAnalyzer, Pester -Scope CurrentUser` (Pester needs `-SkipPublisherCheck`)
- The weekly research job has **not yet run from the schedule** (first scheduled run: 12/22 07:00). Check it afterwards with `/check-automation`
- When a teammate joins, commit `settings.json` and keep personal settings in `.claude/settings.local.json` (git-ignored)

### 6.3 Not checked

- **MCP servers**: this repo does not need any (Basic package item)
- **Team-wide settings and security policy**: Premium package
- **macOS / Linux**: the hook targets Windows PowerShell 5.1. Elsewhere, switch to `pwsh` (see the stack table in the README)
- **Real blog publishing** (GitHub Pages, dev.to key): not connected in this example
- These rules govern Claude Code. They do not stop commands a person runs outside Claude
