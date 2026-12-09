---
title: dispatch 입력을 로컬 Issue 파일에서 GitHub Issue로 바꿈
issue: "INTERNAL"
date: 2026-12-09
supersedes: [INTERNAL-local-issues-and-claude-coordinator]
superseded_by: null
related: [INTERNAL-github-issue-workflow-and-docs-schema, INTERNAL-orca-dev-environment]
---

# dispatch 입력을 로컬 Issue 파일에서 GitHub Issue로 바꿈

## Context

onboard를 private repo `ldc6721/orca-agent-harness`로 올렸다. 범용 `templates/AGENTS.md`는 GitHub Issue를 입력으로 하는데, onboard만 로컬 `issues/` 파일을 쓰도록 덮어쓰고 있었다. 그래서 onboard에서 범용 흐름(Issue 분석, 단계 보고 댓글)을 시험할 수 없었다.

## Decision

- `scripts/dispatch-issue.sh <N>`은 GitHub Issue #N을 `gh`로 읽는다. OPEN이 아니면 거부한다. 본문을 임시 `.md`로 저장해 `check-issues.sh`로 검사한다. `orca worktree create`에 `--issue N`을 넘겨 worktree와 Issue를 연결한다.
- Issue 형식은 `.github/ISSUE_TEMPLATE/task.md`로 정한다. `harness-check.sh`가 이 template도 `check-issues.sh`로 검사해서 template과 검사가 어긋나지 않게 한다.
- 로컬 `issues/0001`, `0002`는 GitHub Issue #1, #2로 옮기고 닫았다. Report는 각 Issue의 댓글로 옮겼다. 그래서 이전 문서의 "Issue #1, #2" 참조가 그대로 맞는다.
- onboard AGENTS.md의 로컬 Issue 규칙을 지웠다. onboard도 범용 블록의 흐름을 그대로 따른다.

## Consequences

- 확인됨: 닫힌 #1로 dry-run하면 `issue #1 is CLOSED, not OPEN`으로 거부한다.
- dispatch에는 `gh` 로그인이 필요하다.
- `check-issues.sh`는 인자가 필수가 되었다. 기본 경로 `issues/`가 없어졌기 때문이다.
