---
title: Issue를 만들 때 담당자, type, label, milestone, 관계를 정한다
issue: "26"
date: 2026-12-15
supersedes: []
superseded_by: null
related: [8-copy-issue-writing-rules, INTERNAL-orca-dev-environment]
---

# Issue를 만들 때 담당자, type, label, milestone, 관계를 정한다

## Context

Issue 작성 규칙에는 제목, 본문, Project Status만 있었다. #1~#24에는 담당자, label, milestone이 없다. #8에서 나온 #10, #11처럼 이어진 Issue도 본문에 번호만 적혀 있다. 그래서 누가 맡는지, 어떤 종류의 일인지, 어느 Issue에서 나왔는지를 GitHub 화면과 검색에서 알 수 없다.

## Decision

- 규칙은 `ISSUE-WRITING.md`의 "담당자, type, label, milestone, 관계" 절에 둔다. 이 파일은 다른 repo에도 복사되므로, 이 repo의 type 이름은 예시로만 쓴다.
- 값은 만드는 사람이 정한다. Agent는 남은 값의 제안값을 정해서 한 번에 묻는다. 답이 없으면 제안값으로 만들고 정한 값을 알린다. 여러 번 묻거나 답을 기다리느라 Issue를 만들지 못하는 일을 막기 위해서다.
- Agent는 새 label, type, milestone을 만들지 않는다. Agent마다 비슷한 이름을 만들면 분류로 검색할 수 없다.
- 관계는 relates to, blocked by, parent 세 가지를 쓴다. 본문에서 예로 들었을 뿐인 Issue는 연결하지 않는다.
- 본문의 `Depends on #N` 줄은 blocked by와 함께 남긴다. Coordinator는 Issue 본문을 prompt로 읽으므로 본문만 보고도 선행 Issue를 알아야 한다.
- relates to는 GraphQL로 연결하고 읽는다. gh 2.107.0에는 이 옵션과 `--json` 필드가 없다. `--type`, `--parent`, `--blocked-by`가 없는 `gh`에서도 GraphQL로 같은 값을 설정한다.

## Consequences

- 선행 Issue는 본문과 GitHub 관계 두 곳에 있다. 하나를 고치면 다른 하나도 고쳐야 한다.
- 값을 정했는지 검사하는 스크립트는 없다. dispatch도 blocked by를 검사하지 않는다.
- #1~#24의 값은 채우지 않는다.
- 확인하지 않음: 다음에 만드는 Issue에 값이 알맞게 들어가는지. 사람이 확인한다.
