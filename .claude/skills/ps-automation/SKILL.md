---
name: ps-automation
description: automation/ 폴더에 PowerShell 자동화 스크립트를 새로 만들거나 고칠 때 쓴다. lib.ps1 공통 함수 사용법, PowerShell 5.1·UTF-8 BOM 규칙, 테스트 추가 방법을 담고 있다.
---

# PowerShell 자동화 스크립트 작성 규칙

이 저장소의 자동화는 Windows PowerShell 5.1에서 작업 스케줄러로 무인 실행된다. 사람이 지켜보지 않으므로 실패가 로그에 남고, 다음 단계가 대신할 수 있어야 한다.

## 새 스크립트 뼈대

```powershell
# 한 줄 설명: 무엇을, 언제(수동/자동) 실행하는지
param([switch]$DryRun)
. "$PSScriptRoot\lib.ps1"          # UTF-8 고정, NODE_OPTIONS, PATH 재읽기, $Root·$Dirs
$cfg = Import-AutomationConfig     # 설정이 필요할 때만

$result = Invoke-AiCli -Name claude -Prompt '지시문' -InputText $자료
Write-Log "무엇을 했는지 한 줄"
```

## 지킬 것

1. 파일은 **UTF-8 BOM**으로 저장한다. 결과 파일은 `[IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding $false))`로 BOM 없이 쓴다.
2. AI 호출은 `Invoke-AiCli`만 쓴다. CLI를 직접 부르지 않는다(인코딩·인증서·종료 코드 처리가 여기 모여 있다).
3. 한 AI가 실패할 수 있는 단계는 `try/catch`로 감싸 `Write-Log`에 남기고 다른 AI로 대신한다(`weekly-research.ps1`의 Gemini → Claude 대체가 본보기).
4. 스플랫 배열은 `$a = @(if (...) { '--x' } else { '--y' })`처럼 `@( )`로 감싼다.
5. 밖으로 나가는 작업(게시, push, 스케줄 등록)은 `-DryRun`을 두고, 자동 등록하지 않는다.
6. 키는 사용자 환경 변수에서 읽는다(`[Environment]::GetEnvironmentVariable('NAME', 'User')`). 파일에 쓰지 않는다.

## 끝내기 전에

- 훅이 린트·테스트 결과를 알려 준다. 문제가 남아 있으면 고친다.
- 문자열 처리 같은 순수 함수를 `lib.ps1`에 더했으면 `tests/lib.Tests.ps1`에 테스트를 더한다. 테스트는 `lib.ps1`을 dot-source하지 않고 함수 정의만 AST로 불러온다(파일 맨 위 BeforeAll 참고).
- 외부 CLI를 부르는 부분은 가짜 실행 파일(`.cmd`)로 인자만 확인한다(`Invoke-AiCli gemini 인자` 테스트 참고).
- `automation/README.md`의 구성 표에 한 줄 더한다.
