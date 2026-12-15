---
title: 같은 Agent로 dispatch할 때 현재 세션의 모델과 effort를 상속한다
issue: "33"
date: 2026-12-15
supersedes: []
superseded_by: null
related: [30-dispatch-requesting-agent, INTERNAL-orca-dev-environment]
---

# 같은 Agent로 dispatch할 때 현재 세션의 모델과 effort를 상속한다

## Context

#30은 요청 Agent와 같은 종류의 Coordinator를 선택한다. 같은 종류의 Agent여도 Orca의 기본 모델과 effort는 요청 세션의 값과 다를 수 있다.

## Decision

Agent 종류를 먼저 정한다. 요청 Agent와 같을 때만 세션 ID와 일치하는 로컬 기록에서 모델과 effort를 읽는다. 세션 기록을 쓰면 CLI 설정 파일을 추측하거나 계정별 hook을 설치하지 않고도 마지막으로 기록한 값을 확인할 수 있다.

`HARNESS_COORDINATOR_MODEL`과 `HARNESS_COORDINATOR_EFFORT`가 각 항목에서 우선한다. 확인할 수 없는 항목은 Orca 인자에서 생략한다. 실제 실행과 `--dry-run`은 같은 인자 배열을 사용한다.

## Consequences

호출자의 로컬 기록을 읽을 수 있고 마지막 모델 응답 또는 turn context에 값이 있어야 자동으로 상속한다. 기록이 없거나 필요한 값이 빠져 있으면 호출자가 해당 항목을 직접 지정할 수 있다. 다른 종류의 Agent를 선택하면 지정한 항목만 Orca에 전달한다.
