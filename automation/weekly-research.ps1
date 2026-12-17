# 매주 화요일: 경쟁 서비스 조사 (세 CLI 오케스트레이션, 2026-12-17 역할 재배치)
#   1) Gemini(Antigravity CLI, 웹 검색) → 크몽·Fiverr 시장 조사 (조사 담당, 출처 URL 필수)
#   2) Codex                           → Fiverr 영문 판매글 관점 의견 (영문 카피 담당)
#   3) Claude(웹 검색·페이지 열기)     → 크몽 판매글 직접 확인, Gemini 핵심 수치 교차 확인, 이번 주 실행 리포트 (검증·지휘 담당)
#   (12/17 시험: Gemini 는 수요·뉴스·수수료 같은 넓은 조사에 강하고, 판매글 페이지는 못 연다. Claude 는 크몽 판매글을 직접 연다)
# Deep Research(Gemini 앱)는 웹 화면이라 자동화하지 않는다. 월 1~2회 사람이 직접 돌린다 (README 참고).
. "$PSScriptRoot\lib.ps1"
$cfg = Import-AutomationConfig

$day = (Get-Date).ToString('yyyy-MM-dd')
$services = ($cfg.Services | ForEach-Object { "- $_" }) -join "`n"

# 1) 조사: Gemini. 실패해도 리포트는 만들 수 있게 Claude 로 대신한다.
$researchPrompt = @"
웹 검색으로 아래 서비스들의 시장 상황을 조사해 한국어 마크다운으로 정리하라.
대상 플랫폼: 크몽(국내), Fiverr(해외).

서비스별로 플랫폼마다:
- 비슷한 판매 서비스 3~5개: 제목, 기본/표준/프리미엄 가격, URL
- 자주 쓰는 제목 키워드
- 상위 판매자의 공통점 (리뷰 수, 응답 속도, 포함 항목)
- 빈틈: 아무도 잘 안 하는 것
- 지난 조사 이후 새로 보이는 변화(새 카테고리, 가격 변화, 플랫폼 정책)

규칙:
- 모든 수치와 판매글에는 출처 URL을 붙인다. 확인하지 못한 값은 '확인 못 함', 추정은 '추정'이라고 쓴다.
- 파일을 만들거나 명령을 실행하지 않는다. 결과 본문만 출력한다.

$services
"@
$researcher = 'Gemini (Antigravity CLI)'
try {
    $market = Invoke-AiCli -Name gemini -Prompt $researchPrompt -TimeoutMinutes 25
    if (-not $market) { throw 'gemini 응답이 비었습니다.' }
} catch {
    Write-Log "gemini 조사 실패, Claude 로 대신함: $($_.Exception.Message)"
    $researcher = 'Claude 웹 검색 (Gemini 실패로 대체)'
    $market = Invoke-AiCli -Name claude -WebSearch -Prompt $researchPrompt
}

# 2) 영문 판매글 관점: Codex
$en = Invoke-AiCli -Name codex -Prompt @"
Below is this week's market research for our gigs. From the perspective of an English-speaking Fiverr buyer,
suggest improvements for each service: gig title (max 80 chars), the first two lines of the description,
and package names. Keep claims honest (no reviews or track record yet). Answer in Korean, with the English copy as-is.
Do not modify any files.

Our services:
$services
"@ -InputText $market

# 3) 검증 + 리포트: Claude
$report = Invoke-AiCli -Name claude -WebSearch -Prompt @"
아래는 이번 주 시장 조사(조사: $researcher)와 Codex의 영문 판매글 의견이다.
0) 조사 자료는 웹 검색 요약이라 개별 판매글 가격이 비어 있기 쉽다. 크몽에서 우리 서비스와 가장 비슷한 판매글을 서비스마다 2~3개 직접 열어
   제목, 3단 가격, 리뷰 수, 응답 시간, URL을 표로 정리한다 (열리지 않으면 열리지 않았다고 쓴다).
1) 조사 결과에서 우리 가격·제목 결정에 영향을 주는 핵심 수치·사실을 최대 5개 골라 웹 검색으로 교차 확인하고,
   '확인됨 / 다름(실제 값) / 확인 못 함'으로 표를 만든다.
2) 확인된 사실만 근거로 서비스별 가격·제목 수정 제안을 쓴다 (추정은 추정이라고 표시).
3) 새로 만들 만한 수동 소득 상품 아이디어 최대 3개.
4) 이번 주에 바로 할 일 3개.
한국어 마크다운 리포트 본문만 출력한다.
"@ -InputText "## 시장 조사 ($researcher)`n$market`n`n## 영문 판매글 의견 (Codex)`n$en"

$out = Join-Path $Dirs.Research "$day-market.md"
$doc = "# 주간 시장 조사 $day`n`n$report`n`n---`n`n<details><summary>원자료: 시장 조사 ($researcher)</summary>`n`n$market`n`n</details>`n`n<details><summary>원자료: 영문 판매글 의견 (Codex)</summary>`n`n$en`n`n</details>`n"
[IO.File]::WriteAllText($out, $doc, (New-Object System.Text.UTF8Encoding $false))
Write-Log "리포트 생성: $out"
