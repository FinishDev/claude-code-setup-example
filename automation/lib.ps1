# 공통 함수. 다른 스크립트에서 . "$PSScriptRoot\lib.ps1" 로 불러 쓴다.
# 세 CLI는 모두 각 사 공식 도구이고, 각자 구독 계정으로 로그인한 상태에서만 동작한다.

$ErrorActionPreference = 'Stop'

# Windows PowerShell 5.1 은 기본으로 한글을 깨뜨려 외부 프로그램에 넘긴다. UTF-8 로 고정.
$utf8 = New-Object System.Text.UTF8Encoding $false
$OutputEncoding = $utf8
[Console]::OutputEncoding = $utf8
[Console]::InputEncoding = $utf8

# 보안 프로그램(nProtect 등)의 HTTPS 검사 인증서를 Node 가 믿도록 Windows 인증서 저장소를 쓴다.
$env:NODE_OPTIONS = '--use-system-ca'
# 작업 스케줄러에서 실행될 때도 새로 설치된 프로그램 경로를 찾도록 PATH 를 다시 읽는다.
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

$Root = Split-Path $PSScriptRoot -Parent
$Dirs = @{
    Notes    = Join-Path $Root 'notes'
    Drafts   = Join-Path $Root 'drafts'
    Research = Join-Path $Root 'research'
    Logs     = Join-Path $Root 'automation\logs'
}
foreach ($d in $Dirs.Values) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d | Out-Null } }

function Import-AutomationConfig {
    $path = Join-Path $PSScriptRoot 'config.ps1'
    if (-not (Test-Path $path)) { throw "config.ps1 이 없습니다. config.example.ps1 을 복사해서 채우세요." }
    . $path
    return $Config
}

function Write-Log {
    param([string]$Message)
    $line = '{0:yyyy-MM-dd HH:mm:ss} {1}' -f (Get-Date), $Message
    $file = Join-Path $Dirs.Logs ('{0:yyyy-MM}.log' -f (Get-Date))
    Add-Content -Path $file -Value $line -Encoding UTF8
    Write-Host $line
}

function Invoke-AiCli {
    # $Name: claude | codex | gemini, $Prompt: 지시문, $InputText: 함께 넘길 자료(선택)
    # $WebSearch: claude 에 웹 검색 도구만 허용 (파일 수정·명령 실행은 허용하지 않음)
    # gemini: Gemini CLI 는 개인 로그인이 막혀(2026-12) Antigravity CLI(agy)로 부른다. 웹 검색(search_web)은 항상 쓸 수 있다.
    # $AllowEdits: gemini 가 파일을 만들 수 있게 한다 (이미지 생성용). 기본은 읽기·검색만 하는 plan 모드.
    # $TimeoutMinutes: gemini 응답을 기다리는 최대 시간. 웹 조사는 5분 넘게 걸리기도 한다.
    param(
        [Parameter(Mandatory)][ValidateSet('claude', 'codex', 'gemini')][string]$Name,
        [Parameter(Mandatory)][string]$Prompt,
        [string]$InputText = '',
        [switch]$WebSearch,
        [switch]$AllowEdits,
        [int]$TimeoutMinutes = 20
    )
    Write-Log "$Name 호출 시작"
    $full = if ($InputText) { "$Prompt`n`n---- 자료 ----`n$InputText" } else { $Prompt }

    switch ($Name) {
        # 지시문 전체를 stdin 으로 넘긴다 (명령줄 길이 제한과 따옴표 문제 회피)
        'claude' {
            if ($WebSearch) { $out = $full | & claude -p --output-format text --allowedTools 'WebSearch' 'WebFetch' }
            else { $out = $full | & claude -p --output-format text }
        }
        'codex'  { $out = $full | & codex exec --skip-git-repo-check -C $Root - }
        # agy: -p 없이 stdin 으로 넘기면 한 번 실행하고 끝난다 (12/17 확인).
        #   (명령줄 인자 -p=... 는 큰따옴표가 깨질 수 있어 쓰지 않는다)
        #   지시문 파일을 읽히면 명령 실행 권한을 요구해 헤드리스에서 자동 거부된다.
        # plan 모드는 큰 작업에서 '조사 계획'만 내고 승인을 기다린다 → 쓰지 않는다.
        # 기본 모드 + --sandbox: 웹 검색은 되고, 파일 수정·명령 실행은 헤드리스라 자동 거부된다.
        'gemini' {
            $msg = "계획을 세워 승인을 묻지 말고 지금 바로 끝까지 수행한 뒤 최종 결과만 출력하라.`n`n$full"
            # @( ) 로 감싸야 한다: 원소 1개짜리 배열이 문자열로 풀리면 스플랫이 글자 단위로 쪼개 넘긴다 (- - s a n d b o x)
            $agyArgs = @(if ($AllowEdits) { '--mode'; 'accept-edits' } else { '--sandbox' })
            Push-Location $Root
            try { $out = $msg | & (Get-AgyPath) @agyArgs --print-timeout "$($TimeoutMinutes)m" }
            finally { Pop-Location }
        }
    }
    if ($LASTEXITCODE -ne 0) { throw "$Name 실행 실패 (exit $LASTEXITCODE)" }
    Write-Log "$Name 호출 완료"
    return ($out -join "`n").Trim()
}

function Get-AgyPath {
    # Antigravity CLI 실행 파일. PATH 에 없을 때(작업 스케줄러 등)도 기본 설치 위치에서 찾는다.
    $cmd = Get-Command agy -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $default = Join-Path $env:LOCALAPPDATA 'agy\bin\agy.exe'
    if (Test-Path $default) { return $default }
    throw "Antigravity CLI(agy)를 찾지 못했습니다. 설치 후 'agy login' 으로 로그인하세요."
}

# agy 가 만든 이미지·파일이 저장되는 곳 (대화마다 하위 폴더가 생긴다)
$AgyBrainDir = Join-Path $env:USERPROFILE '.gemini\antigravity-cli\brain'

function Get-FrontMatter {
    # 마크다운 앞쪽 --- 블록을 해시테이블로 읽는다 (단순 key: value 만 지원)
    param([string]$Text)
    $fm = @{}
    if ($Text -match '(?s)^---\r?\n(.*?)\r?\n---') {
        foreach ($l in ($Matches[1] -split '\r?\n')) {
            if ($l -match '^\s*([A-Za-z_]+)\s*:\s*(.*)$') { $fm[$Matches[1]] = $Matches[2].Trim().Trim('"') }
        }
    }
    return $fm
}

function Remove-FrontMatter {
    param([string]$Text)
    return ($Text -replace '(?s)^---\r?\n.*?\r?\n---\r?\n', '').TrimStart()
}
