# 이 파일을 config.ps1 로 복사해서 값을 채운다. config.ps1 은 git에 올리지 않는다.

$Config = @{
    # 대행 서비스 3개 (docs/plan/services.md, 2026-12-15 확정)
    Services = @(
        'AI로 만든 앱 출시 마무리: 배포, DB 구조 점검, 버그 수정, 출시 전 보안 점검 리포트 (바이브코딩 앱 대상)',
        'Claude Code 도입 세팅: 프로젝트·팀 맞춤 CLAUDE.md, MCP 연결, 훅·스킬, 무인 실행 자동화, 세팅 검증',
        '구글 시트·업무 자동화: Apps Script 버튼·예약 실행, Gmail·Forms 연동, 오류 알림 (필요 시 n8n)'
    )

    # GitHub Pages 블로그 저장소를 clone 한 로컬 경로 (Jekyll, _posts 폴더 사용)
    BlogRepoPath = 'C:\path\to\blog'

    # GitHub Pages 블로그 주소 (dev.to 교차 게시 때 원문 주소로 쓴다)
    BlogBaseUrl = 'https://YOUR_GITHUB_ID.github.io'

    # dev.to 교차 게시 여부. API 키는 여기 쓰지 말고 사용자 환경 변수 DEVTO_API_KEY 에 넣는다.
    CrossPostDevTo = $true
}
