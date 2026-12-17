# Windows 작업 스케줄러에 반복 작업을 등록한다 (현재 사용자, 로그인 상태에서만 실행).
#   AI-Income-NightlyDraft   : 매일 23:30 블로그 초안
#   AI-Income-WeeklyResearch : 매주 화요일 07:00 시장 조사
# 게시(publish.ps1)는 검수 후 직접 실행하므로 등록하지 않는다.
# 해제: .\register-schedule.ps1 -Unregister
param([switch]$Unregister)

$tasks = @{
    'AI-Income-NightlyDraft'   = @{ Script = 'nightly-draft.ps1';   Trigger = New-ScheduledTaskTrigger -Daily -At '23:30' }
    'AI-Income-WeeklyResearch' = @{ Script = 'weekly-research.ps1'; Trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Tuesday -At '07:00' }
}

foreach ($name in $tasks.Keys) {
    if ($Unregister) {
        Unregister-ScheduledTask -TaskName $name -Confirm:$false -ErrorAction SilentlyContinue
        Write-Host "해제: $name"
        continue
    }
    $script = Join-Path $PSScriptRoot $tasks[$name].Script
    $action = New-ScheduledTaskAction -Execute 'powershell.exe' `
        -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$script`"" -WorkingDirectory $PSScriptRoot
    $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Hours 1)
    Register-ScheduledTask -TaskName $name -Action $action -Trigger $tasks[$name].Trigger -Settings $settings -Force | Out-Null
    Write-Host "등록: $name"
}
