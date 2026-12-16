---
title: 새 repo에 Agent 지침 적용하기
issue: "INTERNAL"
kind: guide
paths: [skills/orca-agent-harness/**, scripts/install-skill.sh, templates/AGENTS.md, templates/ISSUE-WRITING.md, .github/ISSUE-WRITING.md, scripts/install-pstack.sh, scripts/check-docs.sh]
updated: 2026-12-16
sources: ["#42", "#40", "#31", "#27", "#8", "#12", "#20", INTERNAL-global-pstack-and-minimal-agents-md, INTERNAL-github-issue-workflow-and-docs-schema, 8-copy-issue-writing-rules]
related: [31-external-issue-scheduling, INTERNAL-orca-dev-environment, 8-copy-issue-writing-rules, 12-coordinator-opens-pr-from-ready-issues]
tags: [pstack, agents-md]
---

# 새 repo에 지침 적용하기

새 repo에는 `templates/AGENTS.md`와 `templates/ISSUE-WRITING.md` 두 파일만 넣는다. Codex와 Claude Code는 세션 스킬 목록이나 기본 설치 경로에서 pstack 지침을 자동으로 찾는다. 미설치 시 Agent 기본 기능으로 같은 보고, 전체 검증과 PR 절차를 따른다. 지침이 손상되면 원인을 알리고 기본 기능으로 계속한다.

```mermaid
flowchart LR
    subgraph machine["머신 전역 (선택)"]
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

[README의 스킬 설치 절차](../../README.md#스킬-설치와-호출)를 마치면 `~/.agents/skills/orca-agent-harness/templates/`에서 두 파일을 읽을 수 있다. 아래 2절의 복사 원본으로 이 경로를 써도 된다. 스킬은 사용 안내만 제공한다. pstack을 쓰지 않으면 2절부터 진행한다.

## 1. 머신에 pstack 설치 (선택)

Agent는 자동 설치나 갱신을 하지 않는다. 설치하려면 이 repo를 clone한 폴더에서 실행한다.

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
3. `AGENTS.md`에서 대상 프로젝트의 이름, 소개, 검증 명령과 수정 제한을 적는다. `harness:begin`부터 `harness:end`까지의 블록을 그대로 둔다.
4. Claude Code도 쓰면 `CLAUDE.md`에 `@AGENTS.md` 한 줄을 넣는다. Codex는 `AGENTS.md`를 직접 읽는다.
5. `docs/index.md`, `docs/ADR/README.md`, `docs/wiki/README.md`를 만든다. 목차 표만 있으면 된다.
6. `gh auth status`를 확인한다. Agent에는 Issue 읽기, 댓글 작성, 작업 브랜치 push, PR 생성 권한이 필요하다.
7. 문서 규칙을 검사하려면 orca-agent-harness의 `scripts/check-docs.sh`를 복사해 검증 명령에 넣는다. 선택 사항이다.

블록을 갱신할 때는 orca-agent-harness의 `templates/AGENTS.md`에서 블록만 다시 복사한다. `ISSUE-WRITING.md`는 `templates/ISSUE-WRITING.md` 파일 전체를 다시 복사한다.

## 3. Issue를 맡기기

사람이나 외부 자동화가 시작할 시점을 정하고 열린 Issue 번호를 전달한다. 대상 repo의 작업 브랜치에서 Agent 세션을 열고 다음과 같이 요청한다.

```text
GitHub issue #42를 AGENTS.md에 따라 처리해.
```

Agent는 Issue 분석, 구현, 검증, 댓글 보고와 PR 생성을 맡는다. 그 repo에 Orca dispatch가 구성되어 있다면 `scripts/dispatch-issue.sh 42`로 번호를 전달할 수 있다. 일정과 GitHub Project 보드 관리는 사람이나 외부 자동화가 맡는다.

## 4. orca-agent-harness에 두고 가는 것

- `scripts/dispatch-issue.sh`, `.harness/config`, `.github/ISSUE_TEMPLATE/task.md`는 Orca에서 Issue마다 Coordinator 세션을 시작하는 테스트 환경에 둔다. 새 repo에서는 `.github/ISSUE-WRITING.md`의 “Issue 본문 초안”을 복사해 쓴다.
- `scripts/verify.sh`, `scripts/harness-check.sh`, `scripts/check-issues.sh`: orca-agent-harness 검사
- `scripts/install-pstack.sh`: 머신 설정 도구
- `docs/`: orca-agent-harness의 ADR과 wiki

## 5. 남은 과제

- AGENTS.md만 있는 repo에서 Agent가 poteto-mode를 실제로 따르는지 확인한다.
- Codex에는 pstack 어댑터가 없다. Cursor 전용 단계를 Codex가 어떻게 처리하는지 확인하지 않았다.
- Issue 댓글 보고는 #3에서 처음 시험한다.
