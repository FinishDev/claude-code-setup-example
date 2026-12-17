# 검수를 마친 초안(approved: true)을 게시한다.
# 1) GitHub Pages 저장소 _posts 에 넣고 git push
# 2) dev.to 공식 API 로 교차 게시 (canonical_url = 블로그 원문)
# 게시한 초안은 drafts\published\ 로 옮긴다.
param([switch]$DryRun)

. "$PSScriptRoot\lib.ps1"
$cfg = Import-AutomationConfig

$publishedDir = Join-Path $Dirs.Drafts 'published'
if (-not (Test-Path $publishedDir)) { New-Item -ItemType Directory $publishedDir | Out-Null }

$approved = Get-ChildItem $Dirs.Drafts -Filter '*.md' | Where-Object {
    (Get-FrontMatter (Get-Content $_.FullName -Raw -Encoding UTF8)).approved -eq 'true'
}
if (-not $approved) { Write-Log '승인된 초안 없음'; return }
if (-not (Test-Path (Join-Path $cfg.BlogRepoPath '.git'))) { throw "블로그 저장소가 없습니다: $($cfg.BlogRepoPath)" }

$postsDir = Join-Path $cfg.BlogRepoPath '_posts'
if (-not (Test-Path $postsDir)) { New-Item -ItemType Directory $postsDir | Out-Null }
$utf8 = New-Object System.Text.UTF8Encoding $false

foreach ($f in $approved) {
    $text = Get-Content $f.FullName -Raw -Encoding UTF8
    $fm = Get-FrontMatter $text
    $body = Remove-FrontMatter $text
    if ($body -match '\[확인 필요\]') { Write-Log "건너뜀(확인 필요 남음): $($f.Name)"; continue }

    $date = $f.Name.Substring(0, 10)
    $url = '{0}/{1}/{2}/' -f $cfg.BlogBaseUrl.TrimEnd('/'), ($date -replace '-', '/'), $fm.slug

    $jekyll = "---`nlayout: post`ntitle: `"$($fm.title)`"`ntags: [$($fm.tags)]`n---`n`n$body"
    if ($DryRun) { Write-Log "[DryRun] 게시 예정: $($f.Name) → $url"; continue }

    [IO.File]::WriteAllText((Join-Path $postsDir $f.Name), $jekyll, $utf8)
    & git -C $cfg.BlogRepoPath add '_posts'
    & git -C $cfg.BlogRepoPath commit -m "post: $($fm.title)"
    & git -C $cfg.BlogRepoPath push
    if ($LASTEXITCODE -ne 0) { throw "git push 실패: $($f.Name)" }
    Write-Log "블로그 게시: $url"

    if ($cfg.CrossPostDevTo) {
        $key = [Environment]::GetEnvironmentVariable('DEVTO_API_KEY', 'User')
        if (-not $key) { Write-Log 'DEVTO_API_KEY 없음, dev.to 교차 게시 건너뜀' }
        else {
            $tags = @($fm.tags -split ',' | ForEach-Object { ($_.Trim() -replace '[^a-z0-9]', '') } | Where-Object { $_ } | Select-Object -First 4)
            $payload = @{ article = @{ title = $fm.title; body_markdown = $body; published = $true; canonical_url = $url; tags = $tags } } | ConvertTo-Json -Depth 5
            Invoke-RestMethod -Method Post -Uri 'https://dev.to/api/articles' -Headers @{ 'api-key' = $key } `
                -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($payload)) | Out-Null
            Write-Log "dev.to 교차 게시: $($fm.title)"
        }
    }
    Move-Item $f.FullName (Join-Path $publishedDir $f.Name)
}
