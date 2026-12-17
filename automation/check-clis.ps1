# 세 CLI가 설치·로그인되어 대화 없이 응답하는지 확인한다.
# gemini 는 Antigravity CLI(agy)로 확인한다 (Gemini CLI 는 개인 로그인이 막힘).
. "$PSScriptRoot\lib.ps1"
$ErrorActionPreference = 'Continue'

foreach ($name in 'claude', 'codex', 'gemini') {
    $exe = if ($name -eq 'gemini') { 'agy' } else { $name }
    $found = if ($name -eq 'gemini') { try { Get-AgyPath } catch { $null } } else { Get-Command $exe -ErrorAction SilentlyContinue }
    if (-not $found) { Write-Host "[없음] $name ($exe) : 설치되지 않았거나 PATH 에 없음" -ForegroundColor Red; continue }
    try {
        $r = Invoke-AiCli -Name $name -Prompt '도구를 쓰지 말고 정확히 OK 두 글자만 출력하라.' -TimeoutMinutes 3
        if ($r -match 'OK') { Write-Host "[정상] $name" -ForegroundColor Green }
        else { Write-Host "[확인 필요] $name 응답: $r" -ForegroundColor Yellow }
    } catch {
        Write-Host "[실패] $name : $($_.Exception.Message) (로그인했는지 확인)" -ForegroundColor Red
    }
}
