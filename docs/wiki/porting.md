---
status: verified
source: onboard master b69f0e1, issue #1, issue #2
---

# 다른 프로젝트로 Coordinator 구조 옮기기

onboard에서 동작을 확인한 Coordinator와 Orca Worker 구조를 다른 repo에 적용할 때 가져갈 것, 고칠 것, 두고 갈 것을 정의한다.

## 1. 대상 머신 전제 조건 (repo 밖)

| 항목 | 확인 명령 | 비고 |
|---|---|---|
| Orca 1.4.295 이상, runtime 실행 중 | `orca status` | 이 버전에서 검증함 |
| 대상 repo가 Orca에 등록됨 | `orca repo list` / `orca repo add --path <repo>` | |
| Agent CLI 설치와 로그인 | `orca agent installed` | Coordinator는 `claude`, 교차 검토는 `codex` |
| Orca 스킬이 각 Agent에 연결됨 | `orca skills install --skill orchestration --skill orca-cli` | Claude는 `orca-cli`가 기본으로 연결되지 않았음(onboard에서 수동 연결) |
| Agent 상태 hook | `orca agent hooks status` | Worker의 `worker_done`으로 Coordinator를 깨우는 데 필요 |
| Orca repo setup 스크립트 | Orca 앱 → Repo 설정 | 새 worktree에서 실행됨. 대상 프로젝트의 의존성 설치 명령으로 맞춰 둠 |

## 2. 그대로 복사 (프로젝트와 무관)

| 파일 | 역할 |
|---|---|
| `scripts/start-worker.sh` | Worker 시작. `--environment local`, `--spec-file`, `--worktree current`를 강제하고, edit Worker는 깨끗한 작업 트리를 요구 |
| `scripts/check-issues.sh` | Issue 파일 필수 섹션 검사 (로컬 Issue 파일을 쓸 때만) |
| `templates/worker-spec.md` | Worker spec 형식과 kind별 brief |
| `.agents/skills/interrogate/` (`SKILL.md`, `LICENSE-pstack`) | 적대적 검토 스킬 |
| `.claude/skills/interrogate` → `../../.agents/skills/interrogate` | Claude용 symlink. 복사할 때 링크로 다시 만듦 |
| `.gitignore`의 `.work/` 한 줄 | Worker spec 작업 폴더 |

## 3. 복사한 뒤 프로젝트에 맞게 고칠 것

| 파일 | 고칠 부분 |
|---|---|
| `AGENTS.md` | 맨 위 프로젝트 소개. 기본 브랜치 이름(`master`). Issue 출처(로컬 파일인지 GitHub인지). 대상 repo에 AGENTS.md가 이미 있으면 Coordinator, Worker, 완료 조건, 지식 기록, 금지 섹션만 덧붙임 |
| `CLAUDE.md` | `@AGENTS.md` 한 줄. 기존 CLAUDE.md가 있으면 이 줄만 추가 |
| `scripts/verify.sh` | 대상 프로젝트의 build, test, lint를 넣음. 하네스 검사(스크립트 문법, 스킬 링크, `@AGENTS.md`, `check-issues.sh`)는 유지 |
| `scripts/dispatch-issue.sh` | `--setup skip`을 대상 프로젝트에 맞게 바꿈(의존성 설치가 필요하면 `run`). GitHub Issue를 쓰면 Issue 파일 검사 대신 `--issue N`으로 연결 |
| `templates/worker-spec.md`, `interrogate/SKILL.md` | `master`를 대상 기본 브랜치로 바꿈 |
| `docs/wiki/index.md`, `harness.md` | 대상 프로젝트의 wiki에 하네스 항목으로 합침 |

## 4. 두고 갈 것 (onboard 전용)

- `issues/0001-*`, `issues/0002-*`: onboard 하네스 시험용 Issue
- `docs/decisions/0001`: GitHub 없이 로컬 Issue를 쓰기로 한 onboard의 결정. 같은 상황이면 새 번호로 다시 씀
- `docs/decisions/0002`, `0003`: 그대로 복사하지 않음. 대상 프로젝트 ADR에 "onboard에서 검증됨"으로 근거만 링크
- Orca checkpoint ref(`refs/orca/checkpoints/*`): Orca chat이 자동으로 만든 것

## 5. 옮긴 뒤 동작 확인

1. `scripts/verify.sh`가 exit 0인지 확인한다.
2. `scripts/start-worker.sh review <spec> claude --dry-run`이 `--worktree current` 명령을 출력하는지 확인한다.
3. 작은 시험 Issue 하나를 dispatch한다. Acceptance Criteria에 "edit Worker 1개로 구현, interrogate(claude, codex)로 검토"를 넣는다. onboard Issue #2와 같은 방식이다.
4. Report에서 다음을 확인한다: edit Worker의 commit, 검토자 2명의 dispatch id, Coordinator가 결함을 다시 실행해서 판정한 기록.

## 6. 이식을 쉽게 만들 개선 (미적용)

| 문제 | 개선안 |
|---|---|
| `master`가 4곳에 하드코딩됨 | 기본 브랜치를 한 곳에서 읽음(예: `git symbolic-ref refs/remotes/origin/HEAD`, 없으면 설정값) |
| setup 정책이 고정됨 | `dispatch-issue.sh`에서 `HARNESS_SETUP=run|skip` 환경변수로 선택 |
| `verify.sh`에 하네스 검사와 프로젝트 검사가 섞임 | 하네스 검사를 `scripts/harness-check.sh`로 분리하고, `verify.sh`는 프로젝트 검사와 그 호출만 가짐 |
| AGENTS.md에 프로젝트 소개와 하네스 규칙이 섞임 | 하네스 규칙을 별도 파일로 분리하고, AGENTS.md에는 그 파일을 가리키는 한 줄만 둠 |
| 복사 절차를 손으로 해야 함 | `scripts/install-harness.sh <target-repo>`로 2절 복사, 링크 생성, `.gitignore` 추가를 자동화 |
