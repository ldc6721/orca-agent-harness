---
status: hypothesis
date: 2026-12-08
---

# 0002 Orca Worker를 subagent로 사용

## Context

pstack 스킬(swarm, arena, interrogate, recall)은 Cursor의 Task 도구로 subagent를 띄운다. 이 환경에는 같은 일을 하는 Orca orchestration이 있다(`worker-start`, `worker_done`, Run과 Task). 하지만 Worker 시작 옵션이 틀리면 실패한다. 새 worktree는 repo setup(`pnpm install`)을 실행하고, base branch를 지정하지 않으면 Coordinator의 작업 상태를 보지 못할 수 있다.

## Decision

- pstack이 subagent를 띄우는 자리에는 Orca Worker를 쓴다.
- Worker는 `scripts/start-worker.sh`로만 시작한다. 이 스크립트가 `--environment local`, `--spec-file`, 그리고 kind별 배치(`current` 또는 `new-child --base-branch HEAD --setup skip`)를 강제한다.
- Worker 결과는 Coordinator가 다시 실행해 확인한 뒤에 반영한다.

## Consequences

- status가 hypothesis인 이유: Issue #1 smoke test로 다음을 확인해야 한다. Coordinator chat에서 `--worktree current`가 동작하는지, `worker_done`이 Coordinator를 깨우는지, `new-child --base-branch`가 Coordinator HEAD에서 갈라지는지.
