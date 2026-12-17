# PostToolUse 훅: Claude가 .ps1 을 고친 직후 린트(PSScriptAnalyzer)와 테스트(Pester)를 돌린다.
# 범위: 이 저장소의 automation\, tests\, .claude\hooks\ 아래 .ps1 만. 다른 파일은 바로 통과.
# 문제가 있으면 exit 2 + stderr 로 Claude에게 알려 고치게 한다 (편집 자체는 되돌리지 않는다).
# 검사 도구 자체가 실패해도(설정 파일 오류, 모듈 로드 실패) 통과로 두지 않고 exit 2 로 알린다.
# 주의: Pester 테스트는 일반 PowerShell 코드다. 이 훅은 저장소의 테스트를 신뢰된 코드로 보고 실행한다.
# 수동 실행: '{"tool_input":{"file_path":"automation/lib.ps1"}}' | powershell -NoProfile -File .claude\hooks\check-ps1.ps1

$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding $false
try { [Console]::InputEncoding = $utf8; [Console]::OutputEncoding = $utf8 } catch { $null = $_ }

function Exit-WithProblem {
    param([string]$Title, [string[]]$Lines)
    [Console]::Error.WriteLine("$Title (훅: .claude/hooks/check-ps1.ps1)")
    foreach ($l in $Lines) { [Console]::Error.WriteLine($l) }
    exit 2
}

$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$raw = [Console]::In.ReadToEnd()
try { $hookEvent = $raw | ConvertFrom-Json }
catch { Exit-WithProblem '훅 입력(JSON)을 읽지 못했습니다' @($_.Exception.Message) }
$file = $hookEvent.tool_input.file_path
if (-not $file -or $file -notmatch '\.ps1$') { exit 0 }

if (-not [IO.Path]::IsPathRooted($file)) { $file = Join-Path $root $file }
$full = [IO.Path]::GetFullPath($file)
$scopes = 'automation', 'tests', '.claude\hooks' | ForEach-Object { [IO.Path]::GetFullPath((Join-Path $root $_)) + '\' }
if (-not ($scopes | Where-Object { $full.StartsWith($_, [StringComparison]::OrdinalIgnoreCase) })) { exit 0 }
if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { exit 0 }

$problems = New-Object System.Collections.Generic.List[string]
$name = Split-Path $full -Leaf

# 1) 린트: 고친 파일 하나만
try {
    if (Get-Module -ListAvailable PSScriptAnalyzer) {
        $settings = Join-Path $root 'PSScriptAnalyzerSettings.psd1'
        foreach ($d in (Invoke-ScriptAnalyzer -Path ([Management.Automation.WildcardPattern]::Escape($full)) -Settings $settings)) {
            $problems.Add(('[린트] {0}:{1} {2} - {3}' -f $name, $d.Line, $d.RuleName, $d.Message))
        }
    } else {
        $problems.Add('[린트] PSScriptAnalyzer 가 없습니다: Install-Module PSScriptAnalyzer -Scope CurrentUser')
    }
} catch {
    $problems.Add("[린트] 검사 도구 실행 실패 - $($_.Exception.Message)")
}

# 2) 테스트: tests\ 전체 (수 초). Windows 기본 Pester 3.x 는 문법이 달라 5 이상만 쓴다.
try {
    $pester = Get-Module -ListAvailable Pester | Where-Object { $_.Version.Major -ge 5 } | Sort-Object Version -Descending | Select-Object -First 1
    if ($pester) {
        Import-Module $pester.Path -Force
        $cfg = New-PesterConfiguration
        $cfg.Run.Path = Join-Path $root 'tests'
        $cfg.Run.PassThru = $true
        $cfg.Output.Verbosity = 'None'
        $result = Invoke-Pester -Configuration $cfg
        $before = $problems.Count
        foreach ($c in $result.FailedContainers) {
            $msg = if ($c.ErrorRecord) { $c.ErrorRecord[0].Exception.Message } else { '원인 불명' }
            $problems.Add(('[테스트] {0} 실행 실패 - {1}' -f $c.Item, $msg))
        }
        foreach ($b in $result.FailedBlocks) {
            $msg = if ($b.ErrorRecord) { $b.ErrorRecord[0].Exception.Message } else { '원인 불명' }
            $problems.Add(('[테스트] {0} (BeforeAll/AfterAll 등) 실패 - {1}' -f $b.ExpandedPath, $msg))
        }
        foreach ($t in $result.Failed) {
            $problems.Add(('[테스트] {0} - {1}' -f $t.ExpandedPath, $t.ErrorRecord[0].Exception.Message))
        }
        if ($result.PassedCount -eq 0) {
            $problems.Add("[테스트] 통과한 테스트가 0개입니다 (발견 $($result.TotalCount)개). 테스트가 발견되지 않았거나 모두 건너뛰었습니다")
        }
        if ($result.Result -ne 'Passed' -and $problems.Count -eq $before) {
            $problems.Add("[테스트] Pester 결과가 $($result.Result) 입니다 (자세한 원인은 Invoke-Pester -Path .\tests -Output Detailed)")
        }
    } else {
        $problems.Add('[테스트] Pester 5 이상이 없습니다: Install-Module Pester -Scope CurrentUser -SkipPublisherCheck')
    }
} catch {
    $problems.Add("[테스트] 테스트 도구 실행 실패 - $($_.Exception.Message)")
}

if ($problems.Count -gt 0) { Exit-WithProblem "$name 편집 후 검사에서 문제 $($problems.Count)건" $problems }
exit 0
