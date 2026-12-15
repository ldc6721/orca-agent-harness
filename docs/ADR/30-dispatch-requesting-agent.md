---
title: dispatch를 실행한 Agent와 같은 종류의 Coordinator를 시작한다
issue: "30"
date: 2026-12-15
supersedes: []
superseded_by: null
related: [INTERNAL-dispatch-from-github-issues, INTERNAL-orca-dev-environment]
---

# dispatch를 실행한 Agent와 같은 종류의 Coordinator를 시작한다

## Context

dispatch는 늘 `.harness/config`의 `COORDINATOR_AGENT`를 실행했다. 그래서 Codex에서 #27을 dispatch했을 때 Claude Code가 시작됐다.

## Decision

- 순서는 `HARNESS_COORDINATOR_AGENT`, dispatch를 실행한 Agent, `COORDINATOR_AGENT`다.
- 실행한 Agent는 셸 환경변수로 알아낸다. `CODEX_THREAD_ID`가 있으면 Codex, `CLAUDECODE`가 있으면 Claude Code다. Codex는 환경변수 정책(`shell_environment_policy`)과 관계없이 셸 명령에 `CODEX_THREAD_ID`를 넣는다.
- 두 변수가 모두 있으면 `COORDINATOR_AGENT`를 쓰고 그 이유를 stderr에 출력한다. 한 Agent 안에서 실행한 다른 Agent는 바깥 Agent의 변수를 물려받으므로, 변수만으로는 어느 쪽이 요청했는지 알 수 없다.

## Consequences

- 사람과 Agent는 평소에 Agent를 지정하지 않아도 된다.
- `COORDINATOR_AGENT`는 Agent를 알 수 없을 때만 쓰인다. Claude Code나 Codex 안에서 다른 종류를 시작하려면 `HARNESS_COORDINATOR_AGENT`를 쓴다.
- Codex나 Claude Code가 변수 이름을 바꾸면 `COORDINATOR_AGENT`로 돌아간다.
- 확인함: Claude Code 2.1.347의 셸에 `CLAUDECODE=1`이 있다. Codex는 공개 소스 `rust-v0.175.0`의 `codex-rs/core/src/exec_env.rs`와 `codex-rs/protocol/src/shell_environment.rs`에서 확인했다.
- 확인하지 않음: 실제 Codex 세션에서 실행한 dispatch.
