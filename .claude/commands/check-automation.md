---
description: 무인 자동화가 제대로 돌고 있는지 점검한다 (CLI 로그인, 예약 작업, 최근 로그)
allowed-tools: Read, Grep, PowerShell(.\automation\check-clis.ps1), PowerShell(Get-ScheduledTask *), PowerShell(Get-ScheduledTaskInfo *)
disable-model-invocation: true
---

자동화 상태를 점검하고 한 화면 표로 보고한다. 설정·코드·로그를 고치지 않는다. 단 1번의 check-clis.ps1은 실제로 세 CLI를 불러 사용량을 조금 쓰고, 이번 달 로그에 호출 기록을 남긴다(처음 실행하면 notes·drafts·research·logs 폴더도 만든다).

1. `.\automation\check-clis.ps1`을 실행한다. claude·codex·gemini(agy)가 `[정상]`인지 본다(각 CLI 사용량을 조금 쓴다).
2. 예약 작업 `AI-Income-NightlyDraft`, `AI-Income-WeeklyResearch`의 상태와 지난 실행 결과를 본다:
   `Get-ScheduledTask -TaskName 'AI-Income-*' | Get-ScheduledTaskInfo`
   `LastTaskResult`가 0이 아니면 실패다.
3. `automation/logs/`의 이번 달 로그에서 최근 7일을 읽는다.
   - `호출 시작` 뒤에 `호출 완료`가 없는 줄 (멈췄거나 시간 초과)
   - `실패`, `대신함`(대체 실행), `건너뜀`
   - 주간 조사 1회에 걸린 시간 (첫 `gemini 호출 시작` ~ `리포트 생성`)
4. 결과를 표로: 항목 / 상태(정상·주의·실패) / 근거(로그 줄 시각) / 다음에 할 일.
5. 로그의 경로·내용을 다른 곳에 복사하지 않는다.
