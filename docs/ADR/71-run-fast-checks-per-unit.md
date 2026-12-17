---
title: Coordinator가 구현 단위마다 빠른 검사를 실행하고 git hook을 건너뛰지 않는다
issue: "71"
date: 2026-12-17
supersedes: []
superseded_by: null
related: [63-delegate-pstack-implementation, 68-check-pr-ci-before-final-review, INTERNAL-agents-md-porting, INTERNAL-orca-dev-environment]
---

# Coordinator가 구현 단위마다 빠른 검사를 실행하고 git hook을 건너뛰지 않는다

## Context

Coordinator 절차는 대상 저장소의 전체 검증 명령을 rebase 뒤와 push 전에 실행한다. 구현하는 동안 lint나 타입 오류를 확인하라는 규칙은 없었다. 그래서 오류가 전체 검증이나 PR 검사에서 늦게 드러나고, 여러 파일에 쌓인 오류를 한꺼번에 고쳐야 했다. 대상 저장소의 pre-commit hook에 대한 규칙도 없었다. Agent가 hook 실패를 `git commit --no-verify`로 피하면 hook이 막으려던 오류가 commit에 들어간다.

바뀐 파일의 eslint나 `tsc --noEmit`처럼 몇 초 안에 끝나는 검사 명령은 저장소마다 다르다. Coordinator 스킬은 여러 저장소에서 쓰므로 명령을 절차에 넣을 수 없다.

## Decision

- 대상 저장소의 지침에 "빠른 검사 명령"을 적을 수 있다. 설치본 `templates/AGENTS.md`에 이 칸을 더한다. 칸은 비워 둘 수 있다.
- 구현 단위는 파일 하나나 서로 묶인 작은 변경 하나를 끝낸 시점이다. 지침에 빠른 검사 명령이 있으면 Coordinator는 첫 구현 단위 전에 그 명령을 한 번 실행해 이미 있던 오류를 기록한다. 전체를 검사하는 명령은 그대로, 파일 인자 명령은 바꿀 예정인 기존 파일에 실행한다. 그다음 구현 단위마다 그 명령을 실행한다. 파일 인자 명령에는 그 단위에서 고친 파일의 경로만 넘긴다. 이번 변경이 만든 오류가 없어질 때까지 고친 뒤 다음 단위로 넘어간다. 고칠 수 없는 오류가 남으면 `멈춤` 보고를 남긴다.
- 작업 전부터 있던 오류는 Issue 범위가 아니면 고치지 않고 `최종 리뷰`의 `남은 위험`에 쓴다. 이번 변경이 그 오류가 있는 줄을 바꿨거나 어느 쪽인지 판단하기 어려우면 이번 변경이 만든 오류로 본다.
- 지침에 빠른 검사 명령이 없으면 명령을 추측해서 만들지 않고 이 단계를 건너뛴다. 전체 검증 명령은 지침에 없을 때 README와 프로젝트 설정에서 찾는다. 이 규칙은 그대로 둔다. 빠른 검사는 선택 단계이므로 추측한 명령이 만드는 잘못된 오류를 피한다.
- 구현을 subagent에 맡기면 위임 요청에 빠른 검사 명령, 기록한 기존 오류, "이번 변경이 만든 오류가 없어질 때까지 고친다"를 넣는다. subagent가 끝나면 Coordinator가 그 명령을 직접 다시 실행한다. subagent가 고칠 수 없는 오류를 보고하고 멈추면 Coordinator가 그 오류를 재현한다. 이번 변경이 만든 오류이고 고칠 방법이 있으면 새 subagent에 맡기고, 고칠 수 없으면 `멈춤` 보고를 남긴다. [63-delegate-pstack-implementation](63-delegate-pstack-implementation.md)의 결과 리뷰에 이 실행을 더한다.
- 작업 브랜치에 commit하거나 push할 때 `git commit --no-verify`와 hook을 건너뛰는 다른 방법을 금지한다. 테스트가 임시로 만든 저장소처럼 작업 commit이 아닌 곳은 대상이 아니다. pre-commit hook이 실패하면 오류를 고치고 다시 commit한다. hook이 파일을 자동으로 고쳤으면 `git status`로 확인하고 그 변경을 commit에 포함한다.
- `최종 리뷰`의 맨 끝 `<details>`에 빠른 검사 명령과 마지막 결과, 또는 건너뛴 이유를 쓴다.
- pre-commit hook(예: `husky` + `lint-staged`)은 대상 저장소의 권장 설정으로 안내만 한다. 자동으로 설치하지 않는다. Agent별 hook(예: Claude Code의 `PostToolUse`)은 다루지 않는다.

전체 검증 명령 규칙과 PR 검사 확인 절차([68-check-pr-ci-before-final-review](68-check-pr-ci-before-final-review.md))는 바꾸지 않는다.

## Consequences

- 빠른 검사 명령이 있는 저장소에서는 구현 단위마다 검사 시간이 더 든다. 대신 오류가 전체 검증이나 PR 검사 전에 드러난다.
- 첫 구현 단위 전에 빠른 검사를 한 번 더 실행한다. 작업 전부터 있던 오류는 고치지 않고 `남은 위험`에 남는다. 판단이 애매한 오류는 이번 변경의 오류로 보므로 변경 범위가 조금 커지거나, 고칠 수 없어서 멈추는 경우가 생길 수 있다.
- 지침에 명령이 없는 저장소에서는 동작이 바뀌지 않는다. `<details>`에 건너뛴 이유만 더 남는다.
- hook이 느리거나 외부 서비스를 쓰는 저장소에서는 commit이 느려지거나 실패할 수 있다. 이때 Coordinator는 hook을 건너뛰지 않고 멈춘다.
- 새 절차는 merge 후 `npx skills update orca-agent-harness -g`로 설치본을 갱신해야 Coordinator에 적용된다.
- 확인하지 않음: eslint와 `tsc`를 쓰는 실제 저장소에서 Coordinator와 구현 subagent가 이 절차대로 단위마다 검사하는지. `husky` + `lint-staged` hook이 파일을 고쳤을 때 Agent가 그 변경을 commit에 넣는지.
