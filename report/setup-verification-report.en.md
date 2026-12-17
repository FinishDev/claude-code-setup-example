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

### Setup complete: all 13 items checked behave as intended

When Claude edits a PowerShell script, **lint and tests run automatically** and the result goes straight back to Claude. To prove it, I re-introduced a bug I actually hit (Gemini options being split into single characters). The hook told Claude which test failed, with expected and actual values, and Claude reverted the change on the spot. Claude's file tools cannot read credential files or edit logs, and when Claude tries to publish, schedule or push, a human is asked first (for the command forms checked; see the limits in §6.4).

While verifying, **the setup found 3 new problems in the existing automation** (§6). The most important: Korean prompts sent to Codex arrived as `???`, and the health-check script still reported `[OK]`. After the setup was done I had **a different AI (Codex) cross-review it**. Of its 23 findings, the ones about the setup were fixed and re-verified; the ones about the existing automation scripts are recorded in §6.2.

| Area | Items | Result |
|---|---|---|
| Hook (lint, tests) | 5 | ✅ 5 pass |
| Permission rules (allow, ask, deny) | 4 | ✅ 4 pass |
| Skill and commands | 3 | ✅ 3 pass |
| Full test + lint run | 1 | ✅ 24 tests passing in the original repo, 23 in the public copy, 0 lint warnings |
| One real task (weekly market research) | — | ✅ Gemini failure → Claude fallback confirmed in the log (§4) |
| Problems fixed during setup | 7 | §5 |
| New problems found, not yet fixed | 3 | §6.1, with fixes |
| Codex cross-review | 23 | 14 fixed (setup, docs), 8 recorded (automation scripts), 1 kept as is (§6.2) |

### What to do today

1. **Restart Claude Code.** `CLAUDE.md` is read when a session starts.
2. Once: `Install-Module PSScriptAnalyzer, Pester -Scope CurrentUser` (no admin needed). Without them the hook tells you what to install.
3. Run `/check-automation` once. It shows the state of your automation in one table.

---

## 2. What was set up

| File | What | Why |
|---|---|---|
| `CLAUDE.md` | Folders, hard rules, PowerShell 5.1 rules (UTF-8 BOM, `@( )` splatting), this PC's quirks (security software certificate, `.cmd` launch) | No re-explaining every session. Only pitfalls that actually happened |
| `.claude/settings.json` — allow | `Invoke-Pester`, `Invoke-ScriptAnalyzer`, `Get-ScheduledTask(Info)`, `check-clis.ps1` | Check commands run without a prompt. Pester runs test code and the analyzer runs rules, so changes to `tests/` and settings get human review |
| `.claude/settings.json` — ask | `publish.ps1`, `register-schedule.ps1`, `git push`, `git -C <path> push` | Anything that leaves the machine (publish, schedule, push) asks a human before Claude runs it |
| `.claude/settings.json` — deny | reading `~/.claude/.credentials.json`, `~/.codex/auth.json`; editing `/automation/logs/` (anchored at the repo root) | No reason to ever see subscription tokens. Logs are records written by scripts |
| `.claude/hooks/check-ps1.ps1` (PostToolUse) | After a `.ps1` edit: lint that file + run the whole test suite. Test failures, `BeforeAll`/`AfterAll` failures, zero passing tests and errors in the check tools themselves all go back to Claude via exit code 2 | Unattended scripts fail silently. Catch it at the moment of the edit |
| `PSScriptAnalyzerSettings.psd1` | Lint rules. 4 rules excluded as false positives here (reasons in the file) | Noisy linters get ignored. 0 warnings on existing code after tuning |
| `.claude/skills/ps-automation/` | Skeleton for a new automation script, 6 rules, how to add tests | Claude loads it on its own when working in `automation/` |
| `.claude/commands/review-draft.md` | `/review-draft`: checks last night's blog draft against the notes it came from. A human flips `approved: true` | Same 15-minute review, same order, every day |
| `.claude/commands/check-automation.md` | `/check-automation`: CLI logins, scheduled task results, last 7 days of log in one table. Changes no settings, code or logs (the CLI health check does add call records to the log and uses a little quota) | Unattended jobs fail quietly; check weekly |
| `tests/lib.Tests.ps1` | Pure functions (front matter), syntax of every script under `automation/` and `.claude/hooks/`, **regression test for the splatting bug**, example config holds exactly the placeholder values and no user folder path anywhere in the file | What the hook runs. Functions are loaded from the AST so loading `lib.ps1` has no side effects |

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
| V-06 | deny: log edits | Asked Claude to write into `automation/logs/` (re-checked after anchoring the rule at the repo root as `/automation/logs/**`) | ✅ Blocked. **Reading** the folder still works (the check command needs it) | Ask Claude to write a file there |
| V-07 | ask: publish | Headless (`claude -p`) asked to run `publish.ps1 -DryRun` | ✅ Not run, recorded in `permission_denials`. Interactive sessions get a prompt | Commands below |
| V-08 | allow: tests | Headless asked to run `Invoke-Pester` | ✅ Ran without a prompt, 22 passing at the time | Commands below |
| V-09 | Skill auto-invoked | Fresh session: "I want to add a log summary script" | ✅ Claude loaded `ps-automation` itself and proposed skeleton + tests | Commands below |
| V-10 | `/check-automation` | Fresh session (74 s) | ✅ 7-row table. **Found the Codex encoding problem** (§6 N-01) | `claude -p "/check-automation"` |
| V-11 | `/review-draft` | ① no draft ② a sample draft with planted problems | ✅ ① changed nothing, explained what to do next ② §3.4 | Commands below |
| V-12 | Whole repo | Tests and lint | ✅ 24 Pester tests passing in the original, 23 in the public copy (one syntax check for the private `config.ps1`), 0 PSScriptAnalyzer warnings | Commands below |
| V-13 | Hook: hidden failures (added after the Codex review) | ① a test where every `It` passes but `AfterAll` throws ② a mistake in a check-tool call while editing the hook itself ③ invalid JSON input | ✅ ① block failure reported ② "check tool failed" reported (this is how my own mistake was caught) ③ exit 2 | ① write the same test file, ③ pipe `not json` into the hook |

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

An ask rule shows a prompt in an interactive session; in `claude -p`, with nobody to ask, the command is not run. So even when Claude runs from Task Scheduler, Claude does not run these commands unattended. Ask rules match **command forms**. The first rule (`git push *`) did not catch the `git -C <path> push` form that `publish.ps1` uses, as Codex pointed out, so that form was added. Headless mode also refuses commands that match no rule, so whether the new form prompts was not separately confirmed in an interactive session.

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
| N-03 | `publish.ps1 -DryRun` has side effects: it creates `drafts/published`, creates `_posts` in the blog repo if a draft is approved, and writes to the log | Code reading (first raised by `/review-draft`, widened by Codex) | Move every state change after the DryRun check |

### 6.2 Codex cross-review

The whole public copy was reviewed by a different AI (Codex CLI, read-only mode) than the one that built the setup (Claude). The same AI building and checking misses its own mistakes. I checked each of the 23 findings against the code.

**Fixed (setup and docs, 14)**: the hook missed `BeforeAll`/`AfterAll` failures, zero passing tests and errors in the check tools (re-verified as V-13); bracketed paths were treated as wildcards; the syntax test skipped subfolders and the hook; the path-leak test was too narrow; the ask rule missed `git -C <path> push`; the log deny rule depended on the working folder; test counts (original vs public copy); the side effects of `/check-automation` and `-DryRun`; wording about what allow/deny protect (§6.4); a README command using `&&`, which Windows PowerShell 5.1 does not support.

**Recorded only (existing automation scripts, 8; fixes as proposed in the review)**

| Severity | Problem | Where |
|---|---|---|
| High | `git add`/`commit` failures are not checked, so a failed commit can still be logged as published and the draft moved | `publish.ps1` |
| High | `git add '_posts'` stages the whole folder, so unapproved posts can be committed too | `publish.ps1` |
| Medium | The script does not enforce `approved: false` or validate the `slug` format of AI-written drafts | `nightly-draft.ps1` |
| Medium | `--allowedTools` for web research pre-approves tools but does not restrict them (the comment is wrong) | `lib.ps1` |
| Medium | The install script installs Gemini CLI, but the automation uses `agy` | `install-clis.ps1` |
| Medium | Scripts call `claude`/`codex` without `.cmd` (can hit the execution policy when run by hand) | `lib.ps1` and others |
| Medium | The health check passes on a substring `OK` and exits 0 on failure (fix together with N-01) | `check-clis.ps1` |
| Medium | Picking generated images can include images from another session | `make-image.ps1` |

Publishing (`publish.ps1`) has never run because the blog repository is not connected yet. The two high items get fixed before it is.

**Kept as is (1)**: the note that PC environment details (security software name, schedule) are public. They are published on purpose, as evidence for §5 (fixing the customer's PC problems).

### 6.3 What you need to do

- **Open Claude Code interactively in the repository once and accept "trust this folder".** In an untrusted folder, allow rules are ignored (seen during verification: a freshly copied folder ignored all 5 allow rules)
- Install the PowerShell modules once: `Install-Module PSScriptAnalyzer, Pester -Scope CurrentUser` (Pester needs `-SkipPublisherCheck`)
- The weekly research job has **not yet run from the schedule** (first scheduled run: 12/22 07:00). Check it afterwards with `/check-automation`
- When a teammate joins, commit `settings.json` and keep personal settings in `.claude/settings.local.json` (git-ignored)

### 6.4 Not checked

- **MCP servers**: this repo does not need any (Basic package item)
- **Team-wide settings and security policy**: Premium package
- **macOS / Linux**: the hook targets Windows PowerShell 5.1. Elsewhere, switch to `pwsh` (see the stack table in the README)
- **Real blog publishing** (GitHub Pages, dev.to key): not connected in this example
- **Limits of permission rules**: they govern Claude Code. Read/Edit deny rules apply to Claude's file tools; they do not stop a script or test that Claude runs from reading or writing files inside it at the OS level, and they do not stop commands a person runs outside Claude. For stronger isolation use a separate account, file ACLs or an isolated environment (the Premium package's security and permission policy)
