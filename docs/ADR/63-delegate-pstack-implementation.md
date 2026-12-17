---
title: pstack playbook이 요구하는 구현 위임을 절차가 명시적으로 요청한다
issue: "63"
date: 2026-12-17
supersedes: []
superseded_by: null
related: [45-independent-review-before-push, INTERNAL-global-pstack-and-minimal-agents-md, INTERNAL-orca-dev-environment]
---

# pstack playbook이 요구하는 구현 위임을 절차가 명시적으로 요청한다

## Context

Coordinator 절차는 pstack playbook을 따르라고 했지만, 구현 단계에서 subagent를 실행하라고 요청하지는 않았다. pstack의 `playbooks/feature.md` 4단계는 코드 작성을 subagent에 맡기라고 하고, 이 단계를 건너뛸 수 없다고 적는다. `bug-fix.md`는 조사와 수정을, `refactoring.md`는 기계적 수정을 subagent에 맡기라고 한다.

Coordinator 세션 기록을 보면 #8~#20의 Claude Coordinator는 구현을 subagent에 맡겼다. #22 이후의 Claude Coordinator는 모두 직접 구현했다. #24, #26, #46은 "사용자가 요청할 때만 subagent를 쓴다"는 Agent 기본 규칙을 근거로 `Skipped: 구현 위임`과 같은 줄을 남겼다. 같은 규칙에 막히던 독립 리뷰는 #45에서 절차가 subagent 실행을 명시적으로 요청한 뒤로 매번 실행됐다.

## Decision

- pstack playbook 단계가 구현, 조사와 수정, 기계적 수정을 subagent에 맡기라고 하면 절차가 그 subagent 실행을 명시적으로 요청한다. 이 요청이 Agent 기본 규칙의 "사용자가 요청할 때만" 조건을 충족한다고 밝힌다. #45의 독립 리뷰와 같은 방법이다.
- 작업이 작다는 것과 Agent 기본 규칙은 위임을 건너뛸 이유가 아니다. 위임으로 얻는 것은 줄 수가 아니라 작성과 리뷰의 분리다.
- Coordinator는 계획, subagent 결과 리뷰(`git status`, `git diff`), commit, 전체 검증, Issue 보고를 맡는다. 큰 작업에서 구현 과정이 Coordinator의 context를 채우지 않는다.
- 구현 subagent는 지금 worktree에서 일한다. 다른 Agent 세션과 새 worktree를 금지하는 규칙, 파일을 바꾸는 subagent는 한 번에 하나라는 규칙을 그대로 둔다.
- 독립 리뷰는 구현 subagent와 다른 새 subagent가 한다. 구현 subagent는 구현 의도를 알기 때문이다.
- subagent를 실행할 수 없거나 결과를 받지 못했을 때만 Coordinator가 직접 구현한다. `최종 리뷰`의 `<details>`와 `남은 위험`에 그 사실을 남긴다.
- playbook이 `arena`처럼 파일을 바꾸는 subagent 여러 개나 새 worktree를 요구하면 절차의 규칙이 우선한다. subagent 하나에 위임하고 건너뛴 단계를 기록한다. 결과가 틀렸거나 덜 끝났으면 Coordinator가 직접 고치지 않고 새 subagent에 맡긴다.
- subagent의 종류와 모델은 pstack의 Subagents 절과 Claude Code 어댑터를 따른다. playbook 내용은 절차에 복사하지 않고 경로로 가리킨다. 두 곳에 쓰면 pstack이 바뀔 때 어긋난다.

## Consequences

- Issue마다 구현 subagent 실행만큼 시간과 토큰이 더 든다.
- `최종 리뷰`의 `<details>`에 위임한 단계와 subagent 종류가 남는다. 사람이 위임 여부를 보고에서 확인할 수 있다.
- subagent를 실행할 수 없는 Agent에서는 위임을 강제할 수 없다. 이때는 Coordinator가 직접 구현하고 건너뛴 이유를 남긴다.
- 절차는 playbook 단계 번호를 예로 든다(`feature.md` 4단계). pstack이 단계 번호를 바꾸면 예가 맞지 않을 수 있다.
