---
title: 다른 저장소에서 Coordinator 스킬 사용하기
summary: Coordinator 직접 호출, 대상 저장소 준비, 선택 pstack 설치
issue: "INTERNAL"
kind: guide
paths: [skills/orca-agent-harness/**, .github/ISSUE-WRITING.md, scripts/setup.sh, scripts/install-pstack.sh, scripts/check-docs.sh]
updated: 2026-12-17
sources: ["#71", "#57", "#55", "#49", "#48", "#42", "#40", "#31", "#27", "#8", "#12", "#20", INTERNAL-global-pstack-and-minimal-agents-md, INTERNAL-github-issue-workflow-and-docs-schema, 8-copy-issue-writing-rules]
related: [71-run-fast-checks-per-unit, 55-install-skill-with-skills-cli, 31-external-issue-scheduling, INTERNAL-orca-dev-environment, 8-copy-issue-writing-rules, 12-coordinator-opens-pr-from-ready-issues]
tags: [pstack, agents-md]
---

# 다른 저장소에서 Coordinator 스킬 사용하기

[스킬 설치 절차](../../README.md#스킬-설치와-호출)를 완료하고 대상 저장소에서 새 세션을 연다. Codex는 `$orca-agent-harness 42`, Claude Code는 `/orca-agent-harness 42`로 호출한다. 스킬은 현재 작업 위치에서 설치본의 Coordinator 절차를 읽고 대상 저장소의 지침을 함께 적용한다. Orca가 준비한 worktree에서도 dispatch가 스킬 이름과 Issue 번호를 넘겨 같은 절차를 시작한다.

## 대상 저장소 준비

- 작업 브랜치에서 스킬을 호출하면 Coordinator는 파일 수정 전에 브랜치를 확인하고 바로 진행한다. 기본 브랜치에서 호출하면 새 작업 브랜치를 만들지 기존 작업 브랜치로 이동할지 답한다. Coordinator는 답을 받은 뒤 미커밋 변경을 보존하는 방식으로 전환한다.
- `gh auth status`를 확인한다. Issue 읽기, 댓글 작성, 작업 브랜치 push, PR 생성 권한이 필요하다.
- 저장소의 지침에 수정 제한과 전체 검증 명령을 적어 둘 수 있다. 설치본 `templates/AGENTS.md`는 이때 참고하는 예시다.
- 저장소의 지침에 빠른 검사 명령을 적어 둘 수 있다. 설치본 `templates/AGENTS.md`의 "빠른 검사 명령" 칸처럼 몇 초 안에 끝나는 검사를 한 줄로 쓴다. 예: `npx eslint <바뀐 파일>`, `npx tsc --noEmit`. 명령이 파일을 인자로 받으면 `<바뀐 파일>` 같은 자리표시로 밝힌다. Coordinator는 첫 구현 단위 전에 이 명령으로 이미 있던 오류를 기록하고, 구현 단위마다 실행해 이번 변경이 만든 오류가 없어질 때까지 고친다. 작업 전부터 있던 오류는 `최종 리뷰`의 `남은 위험`에 남긴다. 지침에 명령이 없으면 이 단계를 건너뛴다([71-run-fast-checks-per-unit](../ADR/71-run-fast-checks-per-unit.md)).
- pre-commit hook을 권장한다. 예: `husky` + `lint-staged`로 스테이징한 파일에 lint와 formatter를 실행한다. Coordinator는 작업 브랜치에 commit하거나 push할 때 hook을 건너뛰지 않는다. hook이 실패하면 오류를 고치고 다시 commit한다. hook은 저장소가 직접 설정한다. 하네스는 hook을 설치하지 않는다.
- 대상 저장소에 `.github/ISSUE-WRITING.md`가 있으면 해당 규칙을 따른다. 파일이 없으면 설치본 `templates/ISSUE-WRITING.md`를 읽는다.
- 설치본의 `SKILL.md`나 `references/coordinator.md`를 읽을 수 없으면 [설치 명령](../../README.md#스킬-설치와-호출)을 다시 실행하고 새 세션에서 다시 호출한다.
- 설치본은 자동으로 갱신되지 않는다. 이 저장소의 Coordinator 절차가 바뀌면 `npx skills update orca-agent-harness -g`를 실행한다.

## 머신에 pstack 설치 (선택)

이 repo를 clone한 폴더에서 `scripts/setup.sh`를 실행하면 pstack이 없을 때 고정 커밋에서 설치한다. 기존 설치를 갱신하려면 다음 명령을 직접 실행한다.

```sh
scripts/install-pstack.sh          # main
scripts/install-pstack.sh <ref>    # 특정 브랜치 또는 태그
```

| 결과 | 위치 |
|---|---|
| pstack Claude Code 배포본 (수정하지 않음) | `~/.agents/plugins/pstack/` |
| 출처 commit과 version | `~/.agents/plugins/UPSTREAM` |
| Codex 전역 스킬 | `~/.agents/skills/<name>` → `../plugins/pstack/skills/<name>` |
| Claude Code 플러그인 | `pstack@agents-local` (user scope, marketplace `~/.agents/plugins`) |

실행 중인 Claude Code와 Codex 세션은 다시 시작해야 새 스킬을 읽는다. 역할별 모델을 바꾸려면 Claude Code에서 `/pstack:setup-pstack`을 실행한다.

## 하네스 개발 저장소의 도구

`scripts/dispatch-issue.sh`와 `.harness/config`는 Orca에서 Issue마다 세션을 시작한다. `scripts/verify.sh`와 검사 스크립트는 이 저장소를 검증한다. 다른 저장소에서 Coordinator를 직접 호출할 때는 설치된 스킬과 대상 저장소의 검증 명령을 사용한다.
