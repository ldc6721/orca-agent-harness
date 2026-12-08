# #2 dispatch 전에 Issue 형식 검사

- Type: harness
- Labels: test

## Problem

`scripts/dispatch-issue.sh`는 Issue 파일에 필수 섹션이 빠져 있어도 Coordinator를 띄운다. Coordinator는 Problem과 Acceptance Criteria가 있어야 일할 수 있으므로, 형식이 잘못된 Issue는 worktree와 Agent를 만들기 전에 걸러야 한다.

## Acceptance Criteria

1. dispatch 대상 Issue 파일에 `## Problem`이나 `## Acceptance Criteria`가 없으면, `dispatch-issue.sh`는 파일 경로와 빠진 섹션을 출력하고 0이 아닌 코드로 끝난다. 이때 `orca`를 호출하지 않는다.
2. 검사는 dispatch 대상 Issue 파일 하나만 본다. 다른 Issue 파일에 문제가 있어도 대상 Issue의 dispatch를 막지 않는다.
3. 형식이 올바른 Issue는 지금처럼 dispatch된다. `--dry-run` 출력으로 확인한다.
4. 1~3을 실제로 실행한 증거가 있다. 확인에 쓴 임시 Issue 파일은 commit하지 않는다.
5. 하네스 동작 확인을 위해 다음 순서로 진행한다.
   - 구현은 Coordinator가 직접 하지 않고 `edit` Worker 1개에 맡긴다.
   - 구현을 commit한 뒤 `interrogate` 스킬로 검토한다. 검토자는 `claude`와 `codex` 각 1명이다.
   - Report의 Workers에 각 Worker의 dispatch id, 결과, 반영 여부를 적는다. codex 검토자가 시작되지 않으면 dropout으로 기록한다.

## Constraints

- bash와 coreutils만 쓴다.
- `scripts/check-issues.sh`의 기존 동작(디렉터리 인자, `verify.sh`에서 실행)을 깨지 않는다.
