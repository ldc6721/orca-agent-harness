---
title: Orca Worker를 subagent로 사용
issue: "INTERNAL"
date: 2026-12-08
supersedes: []
superseded_by: INTERNAL-global-pstack-and-minimal-agents-md
---

# Orca Worker를 subagent로 사용

## Context

pstack 스킬(swarm, arena, interrogate, recall)은 Cursor의 Task 도구로 subagent를 띄운다. 이 환경에는 같은 일을 하는 Orca orchestration이 있다(`worker-start`, `worker_done`, Run과 Task). 하지만 Worker 시작 옵션이 틀리면 실패한다. 새 worktree는 repo setup(`pnpm install`)을 실행하고, base branch를 지정하지 않으면 Coordinator의 작업 상태를 보지 못할 수 있다.

## Decision

- pstack이 subagent를 띄우는 자리에는 Orca Worker를 쓴다.
- Worker는 `scripts/start-worker.sh`로만 시작한다. 이 스크립트가 `--environment local`, `--spec-file`, `--worktree current`를 강제한다.
- Coordinator는 Issue마다 이미 자기 worktree가 있으므로, Worker는 새 worktree를 만들지 않고 그 worktree를 함께 쓴다(2026-12-09 변경). edit Worker는 한 번에 하나만 돌리고, 시작 전에 작업 트리가 깨끗해야 한다.
- Worker 결과는 Coordinator가 다시 실행해 확인한 뒤에 반영한다. edit 결과가 받아들일 수 없으면 revert한다.

## Consequences

- 확인됨(Issue #1, Run `run_c9d32ebe68a3`): 터미널 Coordinator에서 `--worktree current`가 동작한다. `worker_done`을 받으면 Coordinator가 깨어난다.
- 확인됨(Issue #2, Run `run_7d981d7e6ca0`): edit Worker(`ctx_c5324c54024e`)가 Coordinator worktree에서 verify한 뒤 같은 브랜치에 commit했다(`ba197d8`). 그동안 Coordinator는 아무것도 하지 않았고, `worker_done`을 받고 깨어나 결과를 확인했다. review Worker 2개(claude, codex)를 한 셸 명령으로 동시에 시작했다. codex Worker도 정상 동작했다. 새 worktree는 하나도 만들어지지 않았다.
- 남은 문제: Worker의 commit 작성자도 Coordinator와 같은 `root`로 기록되어 구분되지 않는다. 지금은 Report의 Workers 칸으로 누가 만들었는지 추적한다.
- 같은 worktree이므로 edit Worker를 병렬로 돌리거나 arena 후보를 따로 만들 수 없다. 그런 경우가 실제로 생기면 child worktree용 kind를 다시 추가한다.
