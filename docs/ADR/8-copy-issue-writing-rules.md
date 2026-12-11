---
title: Issue 작성 규칙 파일을 새 repo에도 복사
issue: "8"
date: 2026-12-11
supersedes: []
superseded_by: null
related: [INTERNAL-global-pstack-and-minimal-agents-md, 8-issue-writing-research]
---

# Issue 작성 규칙 파일을 새 repo에도 복사

## Context

GitHub Issue를 쓰는 규칙이 없었다. `.github/ISSUE_TEMPLATE/task.md`의 섹션 이름과 `scripts/check-issues.sh`의 필수 섹션 검사만 있었다. Coordinator는 Issue 본문을 prompt로 읽고 혼자 작업한다. 범위나 인수조건이 모호하면 Coordinator가 추측하거나 범위를 넓힌다. 사람과 Agent가 같은 규칙으로 Issue를 써야 한다. 규칙을 정한 조사는 [8-issue-writing-research](../wiki/8-issue-writing-research.md)에 있다.

규칙을 `task.md`의 주석에 넣는 방법은 버렸다. Issue를 만들 때 주석이 본문에서 지워지면 Agent가 규칙을 보지 못한다. 다른 repo로 복사할 파일도 따로 있어야 한다.

## Decision

- 규칙 원본은 `templates/ISSUE-WRITING.md`다. 이 repo와 새 repo는 같은 내용을 `.github/ISSUE-WRITING.md`에 둔다.
- `AGENTS.md` harness 블록의 `### 규칙`에 두 줄을 넣는다.
  - Issue를 쓰거나 고치기 전에 `.github/ISSUE-WRITING.md`를 읽고 따른다.
  - 범위 밖 작업을 찾으면 Issue를 직접 만들지 않는다. Issue 초안을 완료 보고의 "열린 질문"에 넣는다.
- 새 Issue는 각 repo의 GitHub Project에 Status `Backlog`로 넣는다. Project 위치는 각 repo의 `AGENTS.md`에 적는다. `templates/AGENTS.md` 맨 위에 그 URL을 적을 자리를 둔다.
- Agent는 Issue의 Status를 `Backlog`에서 `Ready`로 옮기지 않는다.
- 새 repo에 복사하는 파일은 `templates/AGENTS.md`와 `templates/ISSUE-WRITING.md` 둘이다. 이 결정은 [INTERNAL-global-pstack-and-minimal-agents-md](INTERNAL-global-pstack-and-minimal-agents-md.md)의 "새 repo: `templates/AGENTS.md` 하나만 복사한다" 부분만 바꾼다. 그 ADR의 나머지 결정은 그대로다. 그래서 그 ADR의 `superseded_by`는 `null`로 둔다.

## Consequences

- 두 `ISSUE-WRITING.md`가 같은지 자동으로 검사하지 않는다. `scripts/harness-check.sh`에 검사를 넣는 일은 `scripts/` 변경이라 #8 범위 밖이다. 지금은 `diff templates/ISSUE-WRITING.md .github/ISSUE-WRITING.md`를 직접 실행해 확인한다.
- 다른 repo의 `.github/ISSUE-WRITING.md`를 갱신하려면 `templates/ISSUE-WRITING.md` 파일 전체를 다시 복사한다.
- `ISSUE-WRITING.md`는 orca-agent-harness의 `scripts/dispatch-issue.sh`와 `scripts/check-issues.sh`를 예로 든다. 다른 repo에는 이 스크립트가 없을 수 있다.
- Status 변경을 자동화하는 bot, trigger, GitHub Actions와 Issue를 Project에 넣는 스크립트는 없다. bot 시험 결과를 보고 다른 Issue에서 정한다.
- 확인하지 않음: Agent가 실제로 `ISSUE-WRITING.md`를 읽고 그 형식으로 Issue 초안을 쓰는지. 다음에 범위 밖 작업이 나오는 Issue에서 확인한다.
