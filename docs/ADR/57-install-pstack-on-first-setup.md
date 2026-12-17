---
title: 초기 설정에서 pstack이 비어 있는 환경만 준비한다
issue: "57"
date: 2026-12-17
supersedes: []
superseded_by: null
related: [55-install-skill-with-skills-cli, INTERNAL-global-pstack-and-minimal-agents-md]
---

# 초기 설정에서 pstack이 비어 있는 환경만 준비한다

## Context

Coordinator는 기존 pstack을 찾아 사용한다. 새 환경에서는 사용자가 pstack 설치 명령을 따로 찾아 실행해야 했다. 기존 설치에는 사용자가 선택한 버전이나 설정이 있을 수 있다.

## Decision

저장소의 `scripts/setup.sh`에서 pstack 설치 여부를 확인하고 필요한 경우 검증한 업스트림 커밋으로 설치한다. 갱신은 사용자가 `scripts/install-pstack.sh`를 실행할 때 수행한다. Orca CLI와 `orca-cli` 스킬은 README의 절차를 따라 직접 설치한다.

## Consequences

초기 설정을 다시 실행해도 기존 pstack 버전을 유지한다. 새 환경의 기본 버전을 변경하려면 고정 커밋을 올리고 임시 홈에 설치해 확인한다. Coordinator는 호출 시 기존 pstack을 찾아 사용하며, `skills` CLI는 Coordinator 스킬의 배포를 담당한다.
