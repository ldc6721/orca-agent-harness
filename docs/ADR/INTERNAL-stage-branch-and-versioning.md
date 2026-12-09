---
title: stage 통합 브랜치, master 릴리스 브랜치, VERSION 파일
issue: "INTERNAL"
date: 2026-12-09
supersedes: []
superseded_by: INTERNAL-trunk-based-branching-and-tags
related: [INTERNAL-dispatch-from-github-issues, INTERNAL-orca-dev-environment]
---

# stage 통합 브랜치, master 릴리스 브랜치, VERSION 파일

## Context

repo를 GitHub에 올린 뒤에도 모든 변경이 `master`에 직접 commit되었다. 릴리스한 상태와 작업 중인 상태를 구분할 수 없었다.

## Decision

- `stage`를 통합 브랜치로 만들고 GitHub 기본 브랜치로 정한다. 작업 브랜치는 `stage`에서 만들고 PR로 `stage`에 merge한다.
- `master`는 릴리스 브랜치다. 릴리스할 때만 `stage`를 merge한다. 첫 릴리스 절차는 아직 정하지 않았다.
- `.harness/config`의 `BASE_BRANCH`를 `stage`로 바꾼다. dispatch가 `stage`에서 worktree를 만든다.
- 버전은 루트의 `VERSION` 파일에 `MAJOR.MINOR.PATCH`로 쓴다. 시작은 `0.1.0`이다. `harness-check.sh`가 형식을 검사한다.
- 범용 template 규칙을 "기본 브랜치에서 만든 작업 브랜치에서 일하고, 기본 브랜치와 릴리스 브랜치에 직접 commit하지 않는다. merge는 사람이 PR로 한다"로 바꾼다.
- MIT `LICENSE`와 `README.md`를 추가한다.

## Consequences

- 확인됨: `ldc6721/orca-agent-harness`의 기본 브랜치가 `stage`다(`gh api`).
- 강제하지 않음: private repo, 무료 계정에서는 브랜치 보호와 ruleset API가 403을 돌려준다("Upgrade to GitHub Pro or make this repository public"). 사용자 결정에 따라 지금은 약속으로만 지킨다. public 전환, GitHub Pro, 로컬 git hook이 나중의 선택지다.
- Agent는 push와 merge를 하지 않으므로 PR은 사람이 만들거나 사람이 허락한 세션이 만든다.
