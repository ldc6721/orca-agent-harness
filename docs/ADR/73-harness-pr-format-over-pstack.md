---
title: PR 제목과 본문 형식은 pstack보다 하네스 규칙이 우선한다
issue: "73"
date: 2026-12-18
supersedes: []
superseded_by: null
related: [12-coordinator-opens-pr-from-ready-issues, 63-delegate-pstack-implementation, 68-check-pr-ci-before-final-review]
---

# PR 제목과 본문 형식은 pstack보다 하네스 규칙이 우선한다

## Context

Coordinator 절차의 PR 절 7단계는 PR 제목을 한국어로 쓰고, PR 본문에 변경 요약, `최종 리뷰` 댓글 링크, `Closes #<N>`만 넣으라고 한다. Coordinator가 함께 따르는 pstack `opening-a-pr` playbook은 제목을 `type(scope): subject`로, 본문을 `## Why`, `## What changed`, `## Scope`, `## Tradeoffs`, `## Blast Radius`, `## Verification` 제목으로 40줄 이하로 쓰라고 한다. 두 지시는 서로 반대인데, 어느 쪽이 우선인지 적혀 있지 않았다. 그래서 Coordinator가 PR을 만들 때마다 한쪽을 스스로 골라야 했고, 두 형식이 섞일 수 있었다.

## Decision

- PR 절 7단계에 "PR 제목과 본문 형식은 pstack playbook의 PR 형식(`<pstack>/skills/poteto-mode/playbooks/opening-a-pr.md`)보다 이 절이 우선한다"는 문장을 더한다.
- 이유: PR 설명의 원본은 Issue 댓글 보고다. 사람은 PR과 보고를 한국어로 읽는다.
- 이 결정은 PR 제목과 본문 형식만 다룬다. `opening-a-pr`의 다른 지시(commit rebase, `/deslop`, draft 금지)는 다루지 않는다.
- pstack 파일은 고치지 않는다.

## Consequences

- Coordinator는 pstack을 쓸 때도 PR 제목을 한국어로 쓰고, 본문에 변경 요약, `최종 리뷰` 댓글 링크, `Closes #<N>`만 넣는다.
- `opening-a-pr`의 다른 지시와 하네스 절차 사이의 충돌은 이 결정으로 풀리지 않는다.
- 새 절차는 merge 후 `npx skills update orca-agent-harness -g`로 설치본을 갱신해야 Coordinator에 적용된다.
