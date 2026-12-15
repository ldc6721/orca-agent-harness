---
title: 보고는 큰 틀만 고정하고 결론과 사람이 할 일을 앞에 쓴다
issue: "22"
date: 2026-12-15
supersedes: []
superseded_by: null
related: [INTERNAL-github-issue-workflow-and-docs-schema, 12-coordinator-opens-pr-from-ready-issues, INTERNAL-orca-dev-environment]
---

# 보고는 큰 틀만 고정하고 결론과 사람이 할 일을 앞에 쓴다

## Context

Coordinator는 playbook 단계마다 6줄 양식으로 보고하고, 끝에 항목이 정해진 완료 보고를 썼다. #18과 #20의 댓글에서 아래 문제를 확인했다.

- "interrogate 건너뜀", "commit 1개"처럼 쓸 내용이 없는 단계도 양식 전체를 채웠다.
- #18의 4~7단계 보고는 3초 안에 연달아 올라왔다. 진행 상황을 알리지 못했다.
- 인수조건 표가 완료 보고와 PR 본문에 모두 있었다.
- 사람이 할 일이 보고의 아래쪽에 있었다.

## Decision

- 보고에서 고정하는 것은 제목(상태와 결론), 첫 문단(결과와 사람이 할 일), 맨 끝의 `<details>`(commit, 검증, pstack)다. 나머지 구성은 Agent가 작업에 맞게 정한다. 채워 넣는 항목 목록은 두지 않는다. 항목이 있으면 쓸 내용이 없어도 채우기 때문이다.
- 자유롭게 구성해도 빠지면 안 되는 내용은 따로 정한다. 충족하지 못한 인수조건, 검증 실패, 남은 위험, 열린 질문, 멈춘 이유와 선택지가 여기에 든다.
- 보고는 완료하거나 멈출 때 쓴다. 중간 보고는 방향이 바뀌었거나 사람이 미리 알아야 할 발견이 있을 때만 쓴다.
- 상태 이름은 `완료`, `멈춤`, `진행`이다. `blocked`와 `needs-human`은 둘 다 Status를 `Blocked`로 바꾸었으므로 `멈춤` 하나로 합친다. Status를 바꾸는 조건은 그대로다.
- 자세한 결과는 완료 보고 한 곳에만 쓴다. PR 본문에는 요약, 완료 보고 링크, `Closes #<N>`만 넣는다.
- 흐름, 구조, 상태, schema가 바뀐 작업은 완료 보고에 그림을 넣는다. `archify`와 `gh issue comment --attach`를 쓸 수 있으면 SVG, 아니면 Mermaid다.

이 결정이 바꾸는 이전 결정은 아래와 같다. 두 ADR의 다른 결정은 그대로이므로 `superseded_by`는 `null`로 둔다.

- [INTERNAL-github-issue-workflow-and-docs-schema](INTERNAL-github-issue-workflow-and-docs-schema.md)의 단계 보고와 완료 보고 필드.
- [12-coordinator-opens-pr-from-ready-issues](12-coordinator-opens-pr-from-ready-issues.md)의 "PR 본문에 `Closes #<N>`과 인수조건 결과를 넣는다"와 `blocked`라는 이름.

## Consequences

- 작업 도중에는 Issue 댓글이 없을 수 있다. 진행 중인지는 Project Status로 본다.
- 보고마다 모양이 다르다. 보고를 기계로 읽는 스크립트는 지금 없다. 나중에 만들면 제목 줄만 믿을 수 있다.
- PR만 보는 사람은 인수조건 결과를 보려고 링크를 한 번 더 연다.
- 보고 형식을 검사하는 스크립트는 만들지 않았다. 지침을 지키는지는 사람이 보고를 읽고 판단한다.
