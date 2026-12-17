---
description: 밤사이 만들어진 블로그 초안 1개를 검수하고 게시 전 상태로 만든다
argument-hint: "[초안 파일명, 생략하면 가장 최근 것]"
allowed-tools: Read, Edit, Glob, Grep, PowerShell(.\automation\publish.ps1 -DryRun)
disable-model-invocation: true
---

`drafts/`의 블로그 초안을 검수한다. 대상: $ARGUMENTS (비어 있으면 `drafts/`에서 `approved: false`인 가장 최근 파일)

1. 초안과 같은 날짜의 `notes/YYYY-MM-DD.md`를 함께 읽는다. 메모에 없는 사실·수치·코드는 지우거나 `[확인 필요]`로 표시한다.
2. 코드 조각은 문법을 확인한다. PowerShell이면 실제로 파싱해 본다.
3. 실명, 회사명, 고객 정보, 실제 경로(`C:\Users\...`), 키·토큰이 있으면 지운다.
4. front matter를 확인한다: `title`, `slug`(영어 소문자·하이픈), `tags`(최대 4개), `approved`.
5. 결과를 표로 보여 준다: 고친 곳 / 남은 `[확인 필요]` / `[CTA]` 자리.
6. **`approved: true`로 바꾸지 않는다.** 사람이 `[확인 필요]`와 `[CTA]`를 처리한 뒤 직접 바꾼다.
7. 마지막에 `.\automation\publish.ps1 -DryRun`을 돌려 게시 예정 목록에 이 초안이 어떻게 나오는지 보여 준다.
