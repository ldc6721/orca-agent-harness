---
title: push 전에 구현 의도를 모르는 Agent가 diff를 리뷰한다
issue: "45"
date: 2026-12-16
supersedes: []
superseded_by: null
related: [48-coordinator-skill, 24-split-reports-into-fixed-elements, INTERNAL-global-pstack-and-minimal-agents-md, INTERNAL-orca-dev-environment]
---

# push 전에 구현 의도를 모르는 Agent가 diff를 리뷰한다

## Context

구현한 Coordinator가 자기 diff를 직접 검토하고 PR을 만들었다. #24와 #35는 독립 리뷰 없이 끝났다. 절차는 다른 Agent 세션을 금지하면서 subagent는 허용했고, 리뷰용 subagent를 써도 되는지는 밝히지 않았다.

구현한 세션은 의도를 알고 diff를 읽으므로 의도와 다른 변경이나 보고에서 빠진 변경을 놓치기 쉽다. [Principles of Loop Engineering](https://jonathannen.com/principles-of-loop-engineering/)의 저자는 PR 설명을 보지 않은 Agent에게 변경을 설명하게 하고 PR 설명과 비교했다. [결과 글](https://jonathannen.com/cold-cases/)에서 찾은 불일치는 대부분 설명에서 빠진 내용이었다. 저자 한 명의 경험이고 비용은 밝히지 않았다.

## Decision

- rebase 후 전체 검증을 통과하고 push하기 전에 읽기 전용 subagent 하나가 diff를 리뷰한다. push할 내용과 같은 상태를 리뷰하고, 찾은 문제를 PR이 생기기 전에 고칠 수 있는 위치다.
- 리뷰어에게는 base와의 diff와 코드베이스만 준다. 요청문을 절차에 고정한다. Coordinator가 요청문을 새로 쓰면 구현 의도가 섞일 수 있다.
- 리뷰어는 합격 여부를 판정하지 않고 달라진 동작, 부작용과 실패 경로, 결함을 설명한다. Coordinator가 설명을 인수조건과 `구현` 보고에 비교하고 처리한다.
- 리뷰는 PR마다 한 번 한다. 고친 내용은 전체 검증으로 확인한다. 리뷰를 반복하면 비용과 끝나는 시점을 예측할 수 없다.
- subagent를 쓸 수 없어도 작업을 멈추지 않는다. 건너뛴 이유와 독립 리뷰가 없었다는 사실을 `최종 리뷰`에 남긴다.
- 절차는 이 단계가 subagent 실행을 명시적으로 요청한다고 밝힌다. 사용자가 요청할 때만 subagent를 실행하는 Agent도 이 단계를 건너뛰지 않게 하려는 것이다.
- 요청문과 subagent 종류는 pstack의 규칙보다 우선한다. pstack은 subagent 요청을 작업 목표로 시작하라고 하므로 그대로 따르면 의도가 전달된다.

## Consequences

- PR마다 subagent 실행 한 번만큼 시간과 토큰이 더 든다.
- 리뷰 뒤에 고친 commit은 독립 리뷰를 받지 않는다. 전체 검증과 사람의 PR 검토로 확인한다.
- 의도를 완전히 숨기지는 못한다. diff에 든 문서와 주석, 브랜치 이름과 worktree 경로(dispatch는 `issue-<N>`으로 만든다), Agent 실행 환경이 자동으로 넣는 정보(최근 commit 제목 등)에서 의도가 드러날 수 있다.
- 읽기 전용은 subagent 종류와 요청문으로 지킨다. Coordinator가 리뷰 전후의 작업 트리와 HEAD를 비교해 확인한다.
