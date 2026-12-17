# Claude Code / Codex CLI / Gemini CLI 를 npm 으로 설치한다.
# --use-system-ca: 보안 프로그램(HTTPS 검사)이 설치한 루트 인증서를 Windows 인증서 저장소에서 읽도록 한다.
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
$env:NODE_OPTIONS = '--use-system-ca'
npm install -g @anthropic-ai/claude-code @openai/codex @google/gemini-cli
foreach ($c in 'node', 'git', 'claude', 'codex', 'gemini') {
    $p = Get-Command $c -ErrorAction SilentlyContinue
    if ($p) { Write-Host "[설치됨] $c" -ForegroundColor Green } else { Write-Host "[없음] $c" -ForegroundColor Red }
}
