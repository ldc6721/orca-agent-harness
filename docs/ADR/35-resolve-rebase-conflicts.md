---
title: 첫 push 전 양립 가능한 rebase 충돌은 Coordinator가 해결한다
issue: "35"
date: 2026-12-15
supersedes: []
superseded_by: null
related: [INTERNAL-orca-dev-environment]
---

## Context

[#27](https://github.com/ldc6721/orca-agent-harness/issues/27)에서는 서로 다른 ADR 목차 항목을 같은 위치에 추가해 rebase가 중단됐다. [#31](https://github.com/ldc6721/orca-agent-harness/issues/31)에서는 Agent 선택과 GitHub Project 의존성 제거를 검증하는 테스트 변경이 겹쳤다. 당시 지침은 충돌이 발생하면 즉시 rebase를 취소하도록 했다.

## Decision

첫 push 전 rebase에서 충돌하면 Coordinator가 양쪽 변경과 관련 요구사항을 확인한다. 두 변경을 함께 보존할 수 있으면 충돌을 해결하고 rebase를 계속한다. 요구사항이 상충하거나 해결 근거가 부족하면 rebase를 취소하고 사람에게 판단을 요청한다.

## Consequences

Coordinator는 목차 추가나 양립 가능한 테스트 변경이 겹쳐도 PR 작업을 이어갈 수 있다. 사람의 판단이 필요하면 원래 커밋을 보존하고 충돌 파일과 선택지를 보고한다. rebase를 완료한 브랜치는 저장소 전체 검증을 통과해야 push할 수 있다.
