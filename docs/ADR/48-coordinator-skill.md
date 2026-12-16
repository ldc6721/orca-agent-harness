---
title: 설치된 스킬로 Coordinator 절차를 호출한다
issue: "48"
date: 2026-12-16
supersedes: []
superseded_by: null
related: [27-user-skill, INTERNAL-agents-md-porting, INTERNAL-orca-dev-environment]
---

# 설치된 스킬로 Coordinator 절차를 호출한다

## Context

Coordinator 절차를 각 저장소의 `AGENTS.md`에 복사하면 여러 사본을 함께 갱신해야 한다. 사용자 홈에 설치되는 스킬은 템플릿 위치를 안내했지만 Issue 작업 절차는 제공하지 않았다.

## Decision

기존 사용자 홈 스킬에 Coordinator 절차를 포함한다. 호출자가 스킬과 Issue 번호를 명시하면 Agent는 현재 작업 위치에서 설치본의 절차와 대상 저장소의 지침을 함께 적용한다. Orca dispatch는 worktree와 세션을 만들고 같은 스킬 이름과 Issue 번호를 전달한다.

## Consequences

대상 저장소에 Coordinator 지침을 복사할 필요가 없다. 절차를 변경하면 설치본을 갱신해야 한다. 스킬의 필수 파일을 읽을 수 없는 세션은 작업을 시작하기 전에 이유를 알리고 멈춘다.
