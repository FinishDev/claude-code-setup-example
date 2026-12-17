# Gemini(Antigravity CLI)로 이미지를 만들어 assets\generated\ 로 복사한다.
# 쓰임: 크몽·Fiverr 썸네일, 블로그 대표 이미지, 프로필 로고 후보
# 예: .\make-image.ps1 -Name kmong-thumb-1 -Count 2 -Prompt "Flat illustration, 4:3, ..."
# 결과는 후보일 뿐이다. 마켓에 올리기 전에 사람이 보고 고른다.
param(
    [Parameter(Mandatory)][string]$Prompt,
    [Parameter(Mandatory)][string]$Name,
    [ValidateRange(1, 4)][int]$Count = 2
)
. "$PSScriptRoot\lib.ps1"

$outDir = Join-Path $Root 'assets\generated'
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir | Out-Null }
$start = Get-Date

$null = Invoke-AiCli -Name gemini -AllowEdits -TimeoutMinutes 10 -Prompt @"
Use your image generation tool to create $Count variation(s) of the image below.
Do not draw it with code and do not modify any project files. If you have no image generation tool, reply NO_IMAGE_TOOL.

Image: $Prompt
"@

# agy 는 이미지를 작업 폴더가 아니라 brain\<대화 id>\ 에 저장한다. 실행 뒤 새로 생긴 것만 가져온다.
$imgs = Get-ChildItem $AgyBrainDir -Recurse -File -Include *.png, *.jpg, *.jpeg, *.webp -ErrorAction SilentlyContinue |
    Where-Object { $_.LastWriteTime -gt $start -and $_.FullName -notmatch '\\\.system_generated\\' } |
    Sort-Object LastWriteTime
if (-not $imgs) { throw '새로 만든 이미지를 찾지 못했습니다. agy 출력과 로그를 확인하세요.' }

$i = 0
$day = (Get-Date).ToString('yyyy-MM-dd')
foreach ($img in $imgs) {
    $i++
    $dest = Join-Path $outDir ("{0}-{1}-{2}{3}" -f $day, $Name, $i, $img.Extension)
    Copy-Item $img.FullName $dest
    Write-Log "이미지 저장: $dest"
}
