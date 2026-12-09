---
title: 로컬 Issue 파일과 Claude Coordinator
issue: "INTERNAL"
date: 2026-12-08
supersedes: []
superseded_by: INTERNAL-dispatch-from-github-issues
---

# 로컬 Issue 파일과 Claude Coordinator

## Context

`onboard`는 Orca 적응을 시험하는 repo이고 GitHub remote가 없다. Orca에는 Coordinator 설정 파일이 따로 없다. `orchestration run-create`를 실행한 Agent 세션이 Coordinator가 되고, Worker의 역할은 spec 텍스트로만 정해진다(Orca 1.4.295, `orca skills get orchestration`). Orca의 repo setup 스크립트가 `pnpm install`로 설정되어 있는데, 이 repo에는 package.json이 없다.

## Decision

- GitHub Issue 대신 `issues/NNNN-<slug>.md` 파일을 쓴다. remote가 생기면 `--issue N` 연결로 바꾼다.
- Coordinator는 Issue마다 새 worktree에서 실행하는 `claude` 세션이다. 지침은 `AGENTS.md`에 둔다.
- dispatch할 때 `--setup skip`을 준다.
- Coordinator는 자기 브랜치에만 commit하고, merge는 사람이 한다.

## Consequences

- worktree는 commit된 파일만 보므로, Issue 파일과 하네스 파일은 dispatch 전에 commit해야 한다. `dispatch-issue.sh`가 이를 검사한다.
- `--agent` 실행은 사용자가 설정한 Chat | CLI 선택을 따른다.
