# 매일 밤: notes\YYYY-MM-DD.md (그날 작업 메모) → drafts\ 에 블로그 초안
# 초안은 approved: false 로 만들어진다. 검수 후 true 로 바꾸면 publish.ps1 이 게시한다.
param([datetime]$Date = (Get-Date))

. "$PSScriptRoot\lib.ps1"

$day = $Date.ToString('yyyy-MM-dd')
$note = Join-Path $Dirs.Notes "$day.md"
if (-not (Test-Path $note)) { Write-Log "메모 없음($day), 건너뜀"; return }
if (Get-ChildItem $Dirs.Drafts -Filter "$day-*.md" -ErrorAction SilentlyContinue) { Write-Log "초안 이미 있음($day), 건너뜀"; return }

$noteText = Get-Content $note -Raw -Encoding UTF8

$prompt = @"
너는 6년 차 백엔드 개발자의 기술 블로그 초안 작성자다.
아래 작업 메모를 바탕으로 한국어 블로그 글 초안 1개를 마크다운으로 써라.

규칙:
- 메모에 있는 사실만 쓴다. 지어내지 않는다. 확인이 필요한 곳은 [확인 필요] 로 표시한다.
- 실명, 회사명, 고객 정보, 키·토큰은 넣지 않는다.
- 독자는 업무 자동화가 필요한 비개발자와 주니어 개발자. 결과 → 방법 → 코드 → 정리 순서.
- 마지막 줄에 관련 서비스·상품 안내 자리로 [CTA] 한 줄을 둔다.
- 출력은 아래 front matter 로 시작하는 마크다운 본문만. 설명이나 코드 펜스로 감싸지 않는다.

---
title: "글 제목"
slug: 영어-소문자-하이픈-슬러그
tags: 최대 4개, 영어 소문자, 쉼표 구분
approved: false
---
"@

$draft = Invoke-AiCli -Name claude -Prompt $prompt -InputText $noteText
$fm = Get-FrontMatter $draft
if (-not $fm.slug) { throw "초안에 slug 가 없습니다. 출력 형식을 확인하세요." }

$out = Join-Path $Dirs.Drafts "$day-$($fm.slug).md"
[IO.File]::WriteAllText($out, $draft, (New-Object System.Text.UTF8Encoding $false))
Write-Log "초안 생성: $out"
