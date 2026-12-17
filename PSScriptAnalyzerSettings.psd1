@{
    # 훅(.claude/hooks/check-ps1.ps1)과 수동 린트가 같은 기준을 쓴다.
    # Error·Warning만 본다. 아래는 이 저장소에서 오탐이거나 일부러 쓰는 규칙이라 뺀다.
    Severity     = @('Error', 'Warning')
    ExcludeRules = @(
        # 콘솔에서 직접 돌리는 스크립트라 색 있는 Write-Host 출력이 목적이다.
        'PSAvoidUsingWriteHost',
        # config.ps1·lib.ps1은 dot-source로 읽혀 변수를 호출한 쪽에서 쓴다 (분석기는 파일 하나만 봐서 오탐).
        'PSUseDeclaredVarsMoreThanAssignments',
        # Remove-FrontMatter는 문자열만 바꾸는 순수 함수다 (동사 이름만 보고 판단하는 오탐).
        'PSUseShouldProcessForStateChangingFunctions',
        # npm·git 같은 외부 명령의 인자를 cmdlet 위치 매개변수로 오인한다.
        'PSAvoidUsingPositionalParameters'
    )
}
