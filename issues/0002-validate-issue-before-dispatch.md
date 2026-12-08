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

## Report
- Status: done
- Commit: ba197d8 (구현, edit Worker). Report와 wiki 보강은 이 Report를 담은 commit.
- Evidence: Coordinator가 직접 다시 실행했다. 임시 Issue 파일은 확인 뒤 지웠고 commit하지 않았다.
  1. 임시 `issues/0099-bad.md`(`## Problem` 없음): `PATH=<가짜 orca>:$PATH scripts/dispatch-issue.sh 99` → `issues/0099-bad.md: missing ## Problem`, `issue format check failed; fix issues/0099-bad.md before dispatch`, exit=1. 가짜 `orca`의 호출 기록 파일이 생기지 않았다(호출 없음). `--dry-run`도 같은 출력, exit=1, orca 명령 출력 없음.
  2. 임시 `issues/0098-broken.md`(섹션 없음)와 0099가 있는 상태에서 `scripts/dispatch-issue.sh 2 --dry-run` → exit=0.
  3. 같은 명령의 출력이 `orca worktree create --repo path:… --name issue-2 --base-branch issue-2 --no-parent --setup skip --agent claude … --json`이다. claude 검토자가 base(`7988fbd`)와 head의 dry-run 출력이 같음(`cmp`)을 확인했다.
  4. 위 1~3 실행. 기존 동작: `scripts/check-issues.sh`, `scripts/check-issues.sh issues` → 임시 파일이 있으면 세 줄의 missing과 exit=1, 지운 뒤 `ok   2 issue file(s) have required sections`. `scripts/verify.sh` → exit 0(shellcheck는 미설치로 skip). `git status --porcelain` 빈 출력.
  5. 아래 Workers 참고.
- Workers:
  - edit `ctx_c5324c54024e` (claude): AC5에 따라 구현을 맡겼다. `check-issues.sh`가 `.md` 파일 하나도 받게 하고, `dispatch-issue.sh`가 commit 검사보다 먼저 대상 파일만 검사하게 했다(ba197d8). 반영함. commit을 읽고 위 Evidence를 직접 다시 실행해 확인했다.
  - interrogate review `ctx_818a68a1f6e4` (claude): 이 diff의 새 결함 없음. 기존 parser 결함 1건(뒤에 info string이 붙은 fence 줄이 열린 fence를 닫음) 보고. 직접 재현함: head와 base 모두 `ok`, rc=0. 이 issue의 범위 밖이므로 고치지 않고 wiki와 Open questions에 남김.
  - interrogate review `ctx_f6113d982c16` (codex): 3건 보고. 시작 실패나 dropout은 없음. 모두 직접 재현했고, 모두 head와 base의 결과가 같다(기존 결함).
    - (1) `Intro <!--` 다음 줄의 `## Problem`을 heading으로 인정: 버림. CommonMark에서 HTML block은 `<!--`로 시작하는 줄에서만 열리고, inline HTML은 ATX heading이 끊는 문단을 넘어가지 못한다. 그래서 그 `## Problem`은 실제 heading이고, 검사기의 `ok`가 맞다.
    - (2) `~~~ still in fence`가 fence를 닫음: claude 검토자의 결함과 원인이 같아서 하나로 합쳤다.
    - (3) `## Problem <!-- note -->`를 거부: 맞다. 안전한 쪽(dispatch 거부)으로 틀린다. 기존 결함이라 wiki와 Open questions에 남김.
  - Interrogate 요약: Intent = 대상 Issue 하나만 검사하고, 형식이 틀리면 orca 호출 없이 실패하고, 기존 dispatch와 check-issues 동작은 그대로 둔다. Findings = 이 diff가 만든 검증된 결함 없음. 기존 결함 2건(fence 닫힘, heading 끝 inline 주석)이 이제 dispatch 판단에 영향을 준다. Dropped = codex 1건(CommonMark상 올바른 동작), 중복 1건 합침.
- Knowledge: docs/wiki/harness.md (Dispatch와 Issue 형식 검사 행, `check-issues.sh`의 알려진 한계 절)
- Open questions:
  - `check-issues.sh` `headings()`의 기존 결함 2건(닫는 fence 줄 뒤의 글을 허용함, heading 끝 inline 주석을 거부함)을 새 Issue로 고칠지. 고치지 않으면 fence 결함 때문에 형식이 틀린 Issue가 dispatch될 수 있다.
