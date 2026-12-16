---
title: Coordinator가 수정 전에 작업 브랜치를 확인한다
issue: "49"
date: 2026-12-16
supersedes: []
superseded_by: null
related: [48-coordinator-skill, INTERNAL-agents-md-porting]
---

# Coordinator가 수정 전에 작업 브랜치를 확인한다

## Context

설치된 스킬을 직접 호출하면 사용자가 기본 브랜치를 체크아웃한 상태에서 시작할 수 있다. dispatch에서는 요청을 보낸 위치와 Coordinator가 수정할 위치가 서로 다른 worktree일 수 있다.

## Decision

Coordinator가 실제 수정할 위치에서 체크아웃과 `origin`의 기본 브랜치를 비교한다. 원격에서 기본 브랜치 이름을 확인하면 `release/stable` 같은 이름도 처리할 수 있다. 조회할 수 없을 때는 `main`과 `master`를 기본 브랜치로 취급한다.

## Consequences

기본 브랜치에서 시작한 사용자는 작업 브랜치를 한 번 지정한다. 이미 작업 브랜치에 있는 세션은 바로 진행한다. 미커밋 변경 때문에 전환이 거부되면 사용자가 현재 작업을 정리한 뒤 재개할 수 있다.
