---
title: 문서 목차와 frontmatter 규칙은 저장소 지침을 먼저 따른다
issue: "74"
date: 2026-12-18
supersedes: []
superseded_by: null
related: [46-generate-docs-index, 73-harness-pr-format-over-pstack, INTERNAL-github-issue-workflow-and-docs-schema]
---

# 문서 목차와 frontmatter 규칙은 저장소 지침을 먼저 따른다

## Context

Coordinator 절차의 문서 절은 새 문서를 추가하면 `docs/index.md`와 그 폴더의 `README.md` 목차를 함께 갱신하라고 했다. 이 저장소의 `AGENTS.md`는 그 세 표를 손으로 고치지 말고 생성 명령으로 만들라고 한다(ADR 46). 또 이 저장소의 wiki frontmatter에는 `summary`가 필수인데, 문서 절의 wiki frontmatter 예시에는 `summary`가 없다. 두 지침이 서로 반대여서 Coordinator가 절차를 따르면 목차를 손으로 고칠 수 있었다.

## Decision

- 문서 절의 목차 갱신 문장에 조건을 더한다. 저장소 지침이 목차 갱신 방법을 정하면 목차를 손으로 고치지 않고 그 방법을 따른다. 정하지 않으면 지금처럼 목차를 함께 갱신한다.
- 저장소 지침이 frontmatter 필드를 더 요구하면 그 필드도 쓴다는 문장을 더한다.
- 이유: 이 스킬은 여러 저장소에서 쓴다. 목차 생성 방법과 추가 필드는 저장소마다 다르므로 저장소 지침이 정한다.
- 이 저장소에만 있는 스크립트 이름은 절차에 쓰지 않는다. 문서 구조와 frontmatter 예시는 고치지 않는다.

## Consequences

- 이 저장소의 Coordinator는 `AGENTS.md`대로 생성 명령으로 목차를 만들고 wiki에 `summary`를 쓴다.
- 목차 규칙이 없는 저장소에서는 동작이 바뀌지 않는다.
- 새 절차는 merge 후 `npx skills update orca-agent-harness -g`로 설치본을 갱신해야 Coordinator에 적용된다.
