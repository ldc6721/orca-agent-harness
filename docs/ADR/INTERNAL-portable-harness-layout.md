---
title: 다른 repo로 옮길 수 있는 하네스 배치
issue: "INTERNAL"
date: 2026-12-09
supersedes: []
superseded_by: INTERNAL-global-pstack-and-minimal-agents-md
---

# 다른 repo로 옮길 수 있는 하네스 배치

## Context

onboard의 하네스를 다른 repo로 옮기려면 네 가지가 문제였다(`docs/wiki/INTERNAL-agents-md-porting.md`의 초판).

- `master`가 4곳에 하드코딩되어 있었다.
- `--setup skip`이 고정되어 있었다.
- `verify.sh`에 하네스 검사와 프로젝트 검사가 섞여 있었다.
- AGENTS.md 한 파일에 프로젝트 소개와 하네스 규칙이 섞여 있어, 대상 repo의 AGENTS.md와 충돌했다.

## Decision

- 프로젝트마다 다른 값은 `.harness/config`(`BASE_BRANCH`, `SETUP`, `COORDINATOR_AGENT`) 한 곳에 둔다. `scripts/harness-config.sh`로 읽고, `HARNESS_<KEY>` 환경변수로 덮어쓸 수 있다.
- Coordinator 규칙은 `.harness/coordinator.md`로 옮기고, dispatch 프롬프트가 그 파일을 읽게 한다. AGENTS.md에는 모든 Agent에 적용되는 짧은 블록만 marker 사이에 둔다. 블록의 원본은 `templates/agents-block.md`이고, `harness-check.sh`가 두 내용이 같은지 검사한다.
- 하네스 검사는 `scripts/harness-check.sh`로 분리한다. `verify.sh`는 프로젝트가 소유하고, 마지막에 harness-check를 호출한다.
- `scripts/install-harness.sh`가 하네스 파일은 덮어쓰고, 프로젝트 파일은 없을 때만 만든다. commit은 하지 않는다.

## Consequences

- 확인함(2026-12-09):
  - onboard에서 `verify.sh` exit 0.
  - AGENTS.md 블록을 바꾸면 `FAIL block_matches`가 나온다.
  - config에서 키를 빼면 `FAIL config_set`이 나온다.
  - SETUP에 잘못된 값을 넣거나 하네스 파일이 commit되지 않은 상태면 dispatch가 거부한다.
  - 기본 브랜치가 `main`이고 기존 AGENTS.md, CLAUDE.md, `.gitignore`가 있는 임시 repo에 설치했다. 기존 내용은 유지됐고 `BASE_BRANCH=main`으로 잡혔다. verify는 exit 0이었다. 다시 설치했을 때는 바뀐 것이 없었다(14 same, 5 keep). 블록을 바꾸면 그 블록만 복구됐다. dispatch dry-run 결과는 `--base-branch main --setup run --agent claude`였다.
- 실제 Coordinator 실행으로는 아직 확인하지 않았다. `.harness/coordinator.md`를 따르는 구조는 다음 Issue에서 확인한다.
- Coordinator 규칙이 AGENTS.md 밖으로 나갔으므로, dispatch를 거치지 않고 시작한 세션은 이 규칙을 읽지 않는다. 의도한 동작이다.
