---
title: Coordinator가 Ready Issue만 시작하고 PR까지 만든다
issue: "12"
date: 2026-12-11
supersedes: []
superseded_by: null
related: [8-copy-issue-writing-rules, INTERNAL-stage-branch-and-versioning, INTERNAL-trunk-based-branching-and-tags, INTERNAL-orca-dev-environment]
---

# Coordinator가 Ready Issue만 시작하고 PR까지 만든다

## Context

Coordinator는 작업을 끝내고 commit만 했다. harness 블록 규칙이 "push하지 않는다. PR, push, CI 단계는 `Skipped:` 한 줄로 넘긴다"였다. 그래서 사람이 Issue마다 push, PR 생성, Status 이동을 손으로 했다. GitHub Project의 Status는 작업 상태와 따로 움직였다. 어떤 Issue를 시작해도 되는지도 Status로 정해지지 않았다.

나중에 Status 변경에 bot이나 trigger를 붙인다. 그러려면 Status가 작업 상태와 늘 맞아야 한다.

이 머신의 gh는 2.4.0이다. `gh project` 명령이 없다. `gh issue view <N> --comments`, `gh pr view <N>`, `gh pr edit`은 Projects (classic) GraphQL 오류로 실패한다(2026-12-11 확인).

## Decision

- Status 흐름은 `Backlog` → `Ready`(사람) → `In progress`(시작) → `In review`(PR 생성) → `Done`(사람 또는 GitHub Project workflow)이다. Agent는 `Backlog`에서 `Ready`로 옮기지 않는다(#8 규칙 그대로).
- `scripts/dispatch-issue.sh <N>`은 Status가 `Ready`인 Issue만 dispatch한다. 다른 Status이거나 Project에 없으면 worktree를 만들기 전에 exit 1로 끝난다. `--dry-run`도 같은 검사를 한다. 실제 실행에서는 worktree를 만든 뒤 Status를 `In progress`로 바꾼다. `--dry-run`은 Status를 바꾸지 않는다.
- Project 위치는 `.harness/config`의 `PROJECT_URL`이다. `scripts/issue-status.sh <N> [<Status>]`가 Status를 읽고 바꾼다. 같은 Status로 바꾸라고 하면 아무것도 하지 않는다.
- harness 블록의 Coordinator 규칙:
  - Status가 `Ready`인 Issue만 시작한다. 시작할 때 Status가 `In progress`가 아니면 `In progress`로 바꾼다.
  - 작업이 끝나면 `git fetch` 후 `origin/<기본 브랜치>`에 rebase하고, 검증 명령을 다시 실행한다. rebase가 충돌하거나 검증이 실패하면 push하지 않고 `blocked`로 멈춘다.
  - 작업 브랜치를 push하고 기본 브랜치를 향하는 PR을 만든다. PR 본문에 `Closes #<N>`과 인수조건 결과를 넣는다. 그다음 Status를 `In review`로 바꾼다.
  - merge는 사람이 한다. 기본 브랜치에 push하지 않는다. force push하지 않는다. 그래서 한 번 push한 브랜치는 다시 rebase하지 않는다.
  - CI 단계는 계속 `Skipped:` 한 줄로 넘긴다.
  - gh 2.4.0에서 실패하는 명령과 대신 쓸 명령을 표로 둔다.
- 다른 repo의 Coordinator에게는 `issue-status.sh`가 없다. 그래서 `ISSUE-WRITING.md`의 `## GitHub Project` 절에 Status를 읽고 바꾸는 `gh api graphql` 명령을 둔다.

이 결정이 바꾸는 이전 결정은 아래와 같다. 모두 일부만 바뀌므로 각 ADR의 `superseded_by`는 `null`로 둔다.

- harness 블록 `### 규칙`의 "push하지 않는다. PR, push, CI 단계는 `Skipped:` 한 줄로 넘기고 지금 브랜치에 commit한다". "push하지 않는다"는 20e841d부터 harness 블록에 있었다. 이것을 결정으로 적은 ADR은 없다.
- [INTERNAL-stage-branch-and-versioning](INTERNAL-stage-branch-and-versioning.md)의 "Agent는 push와 merge를 하지 않으므로 PR은 사람이 만들거나 사람이 허락한 세션이 만든다". 그 ADR은 이미 [INTERNAL-trunk-based-branching-and-tags](INTERNAL-trunk-based-branching-and-tags.md)가 대체했다. 이제 Agent는 push하고 PR을 만든다. merge는 여전히 하지 않는다.
- [8-copy-issue-writing-rules](8-copy-issue-writing-rules.md) Consequences의 "Status 변경을 자동화하는 ... 스크립트는 없다". 이제 `scripts/issue-status.sh`가 있다. bot, trigger, GitHub Actions는 여전히 없다.

## Consequences

- 사람은 Issue를 `Ready`로 옮기고 PR을 merge한다. push, PR 생성, `In progress`와 `In review` 이동은 dispatch와 Coordinator가 한다.
- dispatch를 시험하려면 Issue가 `Ready`여야 한다. `Backlog`인 Issue로는 `--dry-run`도 exit 1이다.
- Coordinator의 GitHub 권한이 넓어졌다. `gh auth`에 작업 브랜치 push 권한과 Project 쓰기 권한이 필요하다.
- PR을 만든 뒤 기본 브랜치가 앞서 가도 Coordinator는 다시 rebase하지 않는다. 충돌은 사람이 merge할 때 처리하거나 새 commit으로 고친다.
- 범위 밖: Status 변경에 붙이는 bot, trigger, GitHub Actions. PR 자동 merge. `Done`으로 옮기기. CI 설정. label 규칙.
- 확인함: `scripts/issue-status.sh`로 #10(`Backlog`)과 #12(`In progress`)를 읽었다. `scripts/dispatch-issue.sh 10 --dry-run`은 Status 이유를 출력하고 exit 1로 끝났다.
- 확인함: gh 2.4.0에서 `gh pr create --base master --head <branch> --title <제목> --body-file <file>`로 PR #13을 만들었다. `scripts/issue-status.sh 12 "In review"`가 #12를 `In progress`에서 `In review`로 바꾸었다(2026-12-11).
- 확인하지 않음: 실제 dispatch 실행 뒤의 `In progress` 전환. 같은 `issue-status.sh` 경로를 쓴다.
- 확인하지 않음: `issue-status.sh`가 없는 다른 repo의 Coordinator가 `ISSUE-WRITING.md`의 `gh api graphql` 명령을 따라 Status를 바꾸는지.
