# Claude Code / Antigravity CLI 로그인 (보안 프로그램 인증서 문제를 피하는 설정 포함)
# Codex 는 codex.cmd 실행 후 "Sign in with ChatGPT" 로 로그인한다.
# Gemini CLI 는 개인 계정 로그인이 막혀(2026-12) Antigravity CLI(agy, Google AI Pro 계정)로 대신한다.
$env:NODE_OPTIONS = '--use-system-ca'
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

Write-Host "`nClaude Code: 로그인 방법에서 Claude 계정(Pro)을 고르고, 끝나면 /exit 입력" -ForegroundColor Cyan
claude
Write-Host ("Claude 자격 증명 파일: " + (Test-Path "$env:USERPROFILE\.claude\.credentials.json"))

Write-Host "`nAntigravity CLI: 브라우저에서 Google AI Pro 계정으로 로그인" -ForegroundColor Cyan
$agy = Join-Path $env:LOCALAPPDATA 'agy\bin\agy.exe'
if (Test-Path $agy) { & $agy login; & $agy usage } else { Write-Host "agy 가 설치되어 있지 않습니다." -ForegroundColor Yellow }
