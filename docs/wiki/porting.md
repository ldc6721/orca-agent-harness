---
status: verified
source: onboard issue #1, issue #2, decisions/0004
---

# 다른 프로젝트로 Coordinator 구조 옮기기

onboard에서 동작을 확인한 Coordinator와 Orca Worker 구조를 다른 Git repo에 적용하는 방법이다. 복사는 `scripts/install-harness.sh`가 한다.

## 1. 대상 머신 전제 조건 (repo 밖)

| 항목 | 확인 명령 | 비고 |
|---|---|---|
| Orca 1.4.295 이상, runtime 실행 중 | `orca status` | 이 버전에서 검증함 |
| 대상 repo가 Orca에 등록됨 | `orca repo list` / `orca repo add --path <repo>` | |
| Agent CLI 설치와 로그인 | `orca agent installed` | Coordinator는 `claude`, 교차 검토는 `codex` |
| Orca 스킬이 각 Agent에 연결됨 | `orca skills install --skill orchestration --skill orca-cli` | Claude는 `orca-cli`가 기본으로 연결되지 않았음(onboard에서 수동 연결) |
| Agent 상태 hook | `orca agent hooks status` | Worker의 `worker_done`으로 Coordinator를 깨우는 데 필요 |
| Orca repo setup 스크립트 | Orca 앱 → Repo 설정 | `SETUP=run`일 때 새 worktree에서 실행됨. 대상 프로젝트의 의존성 설치 명령으로 맞춤 |

## 2. 설치

```sh
scripts/install-harness.sh <target-repo> --dry-run   # 무엇이 바뀌는지만 출력
scripts/install-harness.sh <target-repo>
```

다시 실행하면 하네스 파일이 onboard 버전으로 갱신된다. 프로젝트 파일은 건드리지 않는다. commit은 하지 않는다.

| 구분 | 파일 | 설치 동작 |
|---|---|---|
| 하네스 파일 (onboard가 원본) | `scripts/{start-worker,dispatch-issue,check-issues,harness-check,harness-config}.sh`, `templates/{worker-spec,agents-block}.md`, `.harness/coordinator.md`, `.agents/skills/*/` | 없으면 추가하고, 다르면 덮어씀 |
| 스킬 링크 | `.claude/skills/<name>` → `../../.agents/skills/<name>` | symlink로 만듦. 링크가 아닌 파일이 있으면 중단 |
| 프로젝트 파일 (대상이 소유) | `.harness/config`, `scripts/verify.sh`, `docs/wiki/index.md`, `docs/decisions/`, `docs/history/` | 없을 때만 만듦. config의 `BASE_BRANCH`는 대상의 `origin/HEAD`, 없으면 현재 브랜치. `SETUP=run` |
| `AGENTS.md` | harness 블록 | 없으면 새로 만들고, 블록이 없으면 끝에 붙이고, 블록이 있으면 그 블록만 교체. 나머지 내용은 그대로 둠 |
| `CLAUDE.md` | `@AGENTS.md` | 그 줄이 없으면 끝에 추가 |
| `.gitignore` | `.work/` | 그 줄이 없으면 끝에 추가 |

## 3. 설치한 뒤 직접 할 일

1. `.harness/config`를 확인한다(`BASE_BRANCH`, `SETUP`, `COORDINATOR_AGENT`). `AGENTS.md` 맨 위에 프로젝트 소개를 쓴다.
2. `scripts/verify.sh`에 프로젝트의 build, test, lint 검사를 넣고 실행한다.
3. 로컬 Issue 파일을 쓰면 `issues/` 폴더를 만든다. GitHub Issue를 쓰려면 `dispatch-issue.sh`의 Issue 파일 처리를 `--issue N` 연결로 바꿔야 한다(아직 미구현).
4. `BASE_BRANCH`에 commit한다.

## 4. 두고 갈 것 (onboard 전용)

- `issues/`: onboard 하네스 시험용 Issue
- `scripts/install-harness.sh`: onboard에서 실행하는 도구
- `docs/decisions/`: onboard의 결정. 대상 프로젝트 ADR에서는 "onboard에서 검증됨"으로 근거만 링크
- Orca checkpoint ref(`refs/orca/checkpoints/*`): Orca chat이 자동으로 만든 것

## 5. 옮긴 뒤 동작 확인

1. `scripts/verify.sh`가 exit 0인지 확인한다.
2. `scripts/start-worker.sh review <spec> claude --dry-run`이 `--worktree current` 명령을 출력하는지 확인한다.
3. 작은 시험 Issue 하나를 dispatch한다. Acceptance Criteria에 "edit Worker 1개로 구현, interrogate(claude, codex)로 검토"를 넣는다(onboard Issue #2와 같은 방식).
4. Report에서 다음을 확인한다: edit Worker의 commit, 검토자 2명의 dispatch id, Coordinator가 결함을 다시 실행해서 판정한 기록.

## 6. 남은 이식 과제

- GitHub Issue 연동: `dispatch-issue.sh`가 로컬 Issue 파일만 지원한다.
- Codex가 Coordinator일 때: Codex가 `.harness/coordinator.md`와 `.agents/skills`를 읽는지 확인하지 않았다. dispatch 프롬프트가 `coordinator.md`를 직접 가리키므로 읽을 가능성은 높다.
