---
status: verified
source: decisions/0001
---

# Harness

## 구성 요소

| 구성 요소 | 위치 | 역할 |
|---|---|---|
| Issue | `issues/NNNN-<slug>.md` | GitHub Issue 대용. Problem, Acceptance Criteria, Constraints, 그리고 Coordinator가 남기는 Report |
| 하네스 설정 | `.harness/config`, `scripts/harness-config.sh <KEY>` | `BASE_BRANCH`, `SETUP`(run, skip, inherit), `COORDINATOR_AGENT`. 환경변수 `HARNESS_<KEY>`로 한 번만 바꿀 수 있음 |
| 공통 규칙 | `AGENTS.md`의 `harness:begin`~`harness:end` 블록 (`CLAUDE.md`가 `@AGENTS.md`로 가져옴) | 모든 Agent가 지키는 금지 사항과 verify 의무. 원본은 `templates/agents-block.md` |
| Coordinator 지침 | `.harness/coordinator.md` | 절차, Report 형식, Worker 사용 기준, 완료 조건, 지식 기록. dispatch 프롬프트가 읽게 함 |
| Dispatch | `scripts/dispatch-issue.sh <N>` | Issue마다 `BASE_BRANCH`에서 Orca worktree를 새로 만들고 `COORDINATOR_AGENT`를 `SETUP` 정책으로 실행. Issue와 하네스 파일이 `BASE_BRANCH`에 commit되어 있어야 함. `orca` 호출과 commit 여부 검사 전에 대상 Issue 파일 하나만 `check-issues.sh`로 검사하고, 섹션이 빠졌으면 파일 경로와 빠진 섹션을 stderr로 출력하고 실패로 끝난다 (issue #2) |
| 검증 | `scripts/verify.sh` | 프로젝트 검사(onboard에는 아직 없음) 다음에 `harness-check.sh`를 실행. Coordinator, Worker, 사람이 같은 명령을 씀 |
| 하네스 검사 | `scripts/harness-check.sh` | 하네스 스크립트의 실행 권한과 문법, 설정 키, AGENTS.md 블록이 원본과 같은지, `@AGENTS.md`, 스킬 링크, `issues/`가 있으면 Issue 형식 |
| 설치 | `scripts/install-harness.sh <repo> [--dry-run]` | 다른 repo에 하네스를 설치하거나 갱신. [porting.md](porting.md) |
| Issue 형식 검사 | `scripts/check-issues.sh` | `issues/` 아래 모든 `.md`에 `## Problem`, `## Acceptance Criteria`가 있는지 검사. code fence와 HTML 주석 안의 heading은 세지 않는다. `verify.sh`가 실행 (issue #1). 인자로 디렉터리 대신 `.md` 파일 하나를 주면 그 파일만 검사 (issue #2) |
| Worker 시작 | `scripts/start-worker.sh <kind> <spec>` | Orca Worker를 정해진 옵션으로 시작. pstack의 subagent 자리에 쓰임 |
| Worker spec | `templates/worker-spec.md` → `.work/` | Worker에게 넘기는 목표, 범위, 완료 증거, 보고 형식 |
| 프로젝트 스킬 | `.agents/skills/<name>/` (Claude는 `.claude/skills/<name>` 링크로 읽음) | pstack을 Orca Worker 기반으로 옮긴 방법론. 현재 `interrogate`만 있음 |
| Orca 스킬 | `~/.agents/skills/{orchestration,orca-cli}` | Worker 실행, worktree와 상태 관리 |

### `check-issues.sh`의 알려진 한계

issue #2 interrogate에서 실행으로 확인했다. 모두 issue #1의 heading parser(`headings()`)에서 온 것이고, issue #2 변경 전(`7988fbd`)에도 결과가 같다. 아직 고치지 않았다.

- 열린 code fence 안의 `` ```js ``나 `~~~ text`처럼 뒤에 글이 붙은 fence 줄을 닫는 fence로 본다. CommonMark에서 닫는 fence 뒤에는 공백만 올 수 있다. 그래서 code block 안의 heading을 세고, 형식이 틀린 Issue가 통과한다.
- `## Problem <!-- note -->`처럼 heading 끝에 inline 주석이 붙으면 heading 글자가 `Problem`과 같지 않다고 보고 거부한다. 안전한 쪽(dispatch 거부)으로 틀린다.

## 흐름

1. 사람이 Issue 파일을 작성하고 commit한다.
2. `scripts/dispatch-issue.sh N`을 실행하면 `issue-N` worktree가 생기고 Coordinator가 시작된다.
3. Coordinator는 직접 해결하거나, 필요할 때만 Worker를 쓴다. 그다음 `verify.sh`를 실행하고, commit하고, Report를 남긴다.
   - 모든 Worker는 Coordinator worktree를 함께 쓴다. 새 worktree는 만들지 않는다.
   - review, research Worker는 파일을 바꾸지 않는다.
   - edit Worker는 한 번에 하나만 실행하고 같은 브랜치에 commit한다. Coordinator가 그 commit을 확인하고 verify를 돌린다. 받아들일 수 없으면 revert한다.
   - 결과는 `worker_done`으로 Coordinator에게 돌아오고, Orca가 Coordinator를 깨운다.
4. 사람이 Report와 diff를 검토한 뒤 `BASE_BRANCH`에 merge한다.
