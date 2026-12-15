---
title: 새 repo에 Agent 지침 적용하기
issue: "INTERNAL"
kind: guide
paths: [skills/orca-agent-harness/**, scripts/install-skill.sh, templates/AGENTS.md, templates/ISSUE-WRITING.md, .github/ISSUE-WRITING.md, scripts/install-pstack.sh, scripts/check-docs.sh]
updated: 2026-12-15
sources: ["#27", "#8", "#12", "#20", INTERNAL-global-pstack-and-minimal-agents-md, INTERNAL-github-issue-workflow-and-docs-schema, 8-copy-issue-writing-rules]
related: [INTERNAL-orca-dev-environment, 8-copy-issue-writing-rules, 12-coordinator-opens-pr-from-ready-issues]
tags: [pstack, agents-md]
---

# 새 repo에 지침 적용하기

새 repo에는 `templates/AGENTS.md`와 `templates/ISSUE-WRITING.md` 두 파일만 넣는다. pstack은 머신 전역에 한 번 설치하고 모든 repo가 함께 쓴다.

```mermaid
flowchart LR
    subgraph machine["머신 전역 (한 번)"]
        I[orca-agent-harness/scripts/install-pstack.sh] --> P["~/.agents/plugins/pstack<br/>(배포본 원본)"]
        P -->|symlink| CX["~/.agents/skills/*<br/>Codex"]
        P -->|user 플러그인 pstack@agents-local| CC[Claude Code]
    end
    subgraph repo["새 repo"]
        A[AGENTS.md] -.->|"&lt;pstack&gt; 경로"| P
        CL["CLAUDE.md: @AGENTS.md"] --> A
        A -.->|"Issue를 쓰기 전에 읽기"| IW[".github/ISSUE-WRITING.md"]
    end
```

## 설치한 스킬에서 템플릿 찾기

[README의 스킬 설치 절차](../../README.md#스킬-설치와-호출)를 마치면 `~/.agents/skills/orca-agent-harness/templates/`에서 두 파일을 읽을 수 있다. 아래 2절의 복사 원본으로 이 경로를 써도 된다. 스킬은 사용 안내만 제공한다. pstack 설치와 프로젝트 초기 설정은 별도로 진행한다.

## 1. 머신에 pstack 설치 (머신마다 한 번)

이 repo를 clone한 폴더에서 실행한다.

```sh
scripts/install-pstack.sh          # main
scripts/install-pstack.sh <ref>    # 특정 commit이나 branch
```

| 결과 | 위치 |
|---|---|
| pstack Claude Code 배포본 (수정하지 않음) | `~/.agents/plugins/pstack/` |
| 출처 commit과 version | `~/.agents/plugins/UPSTREAM` |
| Codex 전역 스킬 | `~/.agents/skills/<name>` → `../plugins/pstack/skills/<name>` |
| Claude Code 플러그인 | `pstack@agents-local` (user scope, marketplace `~/.agents/plugins`) |

다시 실행하면 갱신된다. 실행 중인 Claude Code와 Codex 세션은 다시 시작해야 새 스킬을 읽는다. 역할별 모델을 바꾸려면 Claude Code에서 `/pstack:setup-pstack`을 실행한다.

## 2. 새 repo에 넣기

1. `templates/AGENTS.md`를 대상 repo의 `AGENTS.md`로 복사한다.
2. `templates/ISSUE-WRITING.md`를 대상 repo의 `.github/ISSUE-WRITING.md`로 복사한다. 내용은 고치지 않는다.
3. `AGENTS.md` 맨 위 두 줄(프로젝트 이름, 소개, 검증 명령, GitHub Project URL)만 채운다. `harness:begin`~`harness:end` 블록은 그대로 둔다.
4. 새 Issue를 넣을 GitHub Project가 없으면 만든다. Status 필드에 `Backlog`, `Ready`, `In progress`, `In review`, `Blocked`, `Done` 값이 있어야 한다. `Blocked`는 Coordinator가 멈추고 사람의 답을 기다리는 Issue에 쓴다. 이미 Project가 있는데 `Blocked` 값이 없으면 Status 필드에 더한다. 그 값이 없으면 Coordinator가 Status를 `Blocked`로 바꾸지 못한다. Status 흐름은 `ISSUE-WRITING.md`의 `## GitHub Project` 절에 있다.
5. Claude Code도 쓰면 `CLAUDE.md`에 `@AGENTS.md` 한 줄을 넣는다. Codex는 `AGENTS.md`를 직접 읽는다.
6. `docs/index.md`, `docs/ADR/README.md`, `docs/wiki/README.md`를 만든다. 목차 표만 있으면 된다.
7. `gh auth status`를 확인한다. Agent는 Issue를 읽고 댓글을 남기고, 작업 브랜치를 push하고, PR을 만들고, Project의 Status를 바꾼다. 그래서 repo push 권한과 `project` scope가 필요하다.
8. 문서 규칙을 기계로 검사하려면 orca-agent-harness의 `scripts/check-docs.sh`를 복사해 검증 명령에 넣는다. 선택 사항이다.

블록을 갱신할 때는 orca-agent-harness의 `templates/AGENTS.md`에서 블록만 다시 복사한다. `ISSUE-WRITING.md`는 `templates/ISSUE-WRITING.md` 파일 전체를 다시 복사한다.

## 3. orca-agent-harness에 두고 가는 것

- `scripts/dispatch-issue.sh`, `scripts/issue-status.sh`, `.harness/config`, `.github/ISSUE_TEMPLATE/task.md`: Orca에서 GitHub Issue마다 Coordinator 세션을 띄우고 Project Status를 바꾸는 orca-agent-harness 시험 환경. 다른 repo의 Coordinator는 `ISSUE-WRITING.md`의 `gh api graphql` 명령으로 Status를 바꾼다. Issue template은 원하면 함께 복사한다
- `scripts/verify.sh`, `scripts/harness-check.sh`, `scripts/check-issues.sh`: orca-agent-harness 검사
- `scripts/install-pstack.sh`: 머신 설정 도구
- `docs/`: orca-agent-harness의 ADR과 wiki

## 4. 남은 과제

- AGENTS.md만 있는 repo에서 Agent가 poteto-mode를 실제로 따르는지 확인한다.
- Codex에는 pstack 어댑터가 없다. Cursor 전용 단계를 Codex가 어떻게 처리하는지 확인하지 않았다.
- Issue 댓글 보고는 #3에서 처음 시험한다.
