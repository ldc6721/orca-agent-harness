# orca-agent-harness

Orca 기반 Agent 개발 환경을 만들고 시험하는 repo다. 다른 repo에서 Coordinator를 실행하려면 [하네스 스킬](skills/orca-agent-harness/SKILL.md)을 설치하고 호출한다. 검증 명령: `scripts/verify.sh`

## orca-agent-harness 개발 환경

이 저장소에서 Issue를 맡으면 설치된 `orca-agent-harness` 스킬을 호출한다. 공통 실행 절차의 원본은 [Coordinator 절차](skills/orca-agent-harness/references/coordinator.md)에 있다. 이 저장소에서는 해당 문서의 하네스 문서 형식을 적용한다.

- `scripts/dispatch-issue.sh <N>`이 GitHub Issue #N마다 Orca worktree와 Coordinator 세션 하나를 만든다. 사람이나 외부 자동화가 작업할 열린 Issue 번호를 전달한다. 설정은 `.harness/config`(`scripts/harness-config.sh <KEY>`)에 있다. 끝나면 `orca worktree set --worktree current --comment "issue #N: <status>"`로 상태를 남긴다.
- Issue는 `.github/ISSUE_TEMPLATE/task.md` 형식(Problem, Acceptance Criteria, Constraints)으로 쓴다. dispatch 때 `scripts/check-issues.sh`는 `## Problem`과 `## Acceptance Criteria` 제목만 확인한다. GitHub Issue Forms는 제목을 `###`로 만들기 때문에 쓰지 않는다.
- Issue가 요구하지 않으면 `.harness/`, `.github/`, `scripts/`, `templates/`를 고치지 않는다.
- 필요할 때만 pstack을 전역에 설치한다. 설치와 갱신은 `scripts/install-pstack.sh`로 한다.
- 브랜치: `master`가 기본 브랜치다. 작업 브랜치는 `master`에서 만들고 PR로 merge한다. 릴리스는 `master`의 commit에 `v<VERSION>` 태그로 표시한다. 현재 버전은 `VERSION`에 있다.
