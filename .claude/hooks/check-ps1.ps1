# PostToolUse 훅: Claude가 .ps1 을 고친 직후 린트(PSScriptAnalyzer)와 테스트(Pester)를 돌린다.
# 범위: 이 저장소의 automation\, tests\, .claude\hooks\ 아래 .ps1 만. 다른 파일은 바로 통과.
# 문제가 있으면 exit 2 + stderr 로 Claude에게 알려 고치게 한다 (편집 자체는 되돌리지 않는다).
# 수동 실행: '{"tool_input":{"file_path":"automation/lib.ps1"}}' | powershell -NoProfile -File .claude\hooks\check-ps1.ps1

$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding $false
try { [Console]::InputEncoding = $utf8; [Console]::OutputEncoding = $utf8 } catch { $null = $_ }

$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
try { $hookEvent = [Console]::In.ReadToEnd() | ConvertFrom-Json } catch { exit 0 }
$file = $hookEvent.tool_input.file_path
if (-not $file -or $file -notmatch '\.ps1$') { exit 0 }

if (-not [IO.Path]::IsPathRooted($file)) { $file = Join-Path $root $file }
$full = [IO.Path]::GetFullPath($file)
$scopes = 'automation', 'tests', '.claude\hooks' | ForEach-Object { [IO.Path]::GetFullPath((Join-Path $root $_)) + '\' }
if (-not ($scopes | Where-Object { $full.StartsWith($_, [StringComparison]::OrdinalIgnoreCase) })) { exit 0 }
if (-not (Test-Path $full)) { exit 0 }

$problems = New-Object System.Collections.Generic.List[string]
$name = Split-Path $full -Leaf

# 1) 린트: 고친 파일 하나만
if (Get-Module -ListAvailable PSScriptAnalyzer) {
    $settings = Join-Path $root 'PSScriptAnalyzerSettings.psd1'
    foreach ($d in (Invoke-ScriptAnalyzer -Path $full -Settings $settings)) {
        $problems.Add(('[린트] {0}:{1} {2} - {3}' -f $name, $d.Line, $d.RuleName, $d.Message))
    }
} else {
    $problems.Add('[린트] PSScriptAnalyzer 가 없습니다: Install-Module PSScriptAnalyzer -Scope CurrentUser')
}

# 2) 테스트: tests\ 전체 (수 초). Windows 기본 Pester 3.x 는 문법이 달라 5 이상만 쓴다.
$pester = Get-Module -ListAvailable Pester | Where-Object { $_.Version.Major -ge 5 } | Sort-Object Version -Descending | Select-Object -First 1
if ($pester) {
    Import-Module $pester.Path -Force
    $cfg = New-PesterConfiguration
    $cfg.Run.Path = Join-Path $root 'tests'
    $cfg.Run.PassThru = $true
    $cfg.Output.Verbosity = 'None'
    $result = Invoke-Pester -Configuration $cfg
    foreach ($c in ($result.Containers | Where-Object Result -eq 'Failed')) {
        if ($c.ErrorRecord) { $problems.Add(('[테스트] {0} 실행 실패 - {1}' -f $c.Item, $c.ErrorRecord[0].Exception.Message)) }
    }
    foreach ($t in $result.Failed) {
        $problems.Add(('[테스트] {0} - {1}' -f $t.ExpandedPath, $t.ErrorRecord[0].Exception.Message))
    }
} else {
    $problems.Add('[테스트] Pester 5 이상이 없습니다: Install-Module Pester -Scope CurrentUser -SkipPublisherCheck')
}

if ($problems.Count -gt 0) {
    [Console]::Error.WriteLine("$name 편집 후 검사에서 문제 $($problems.Count)건 (훅: .claude/hooks/check-ps1.ps1)")
    foreach ($p in $problems) { [Console]::Error.WriteLine($p) }
    exit 2
}
exit 0
