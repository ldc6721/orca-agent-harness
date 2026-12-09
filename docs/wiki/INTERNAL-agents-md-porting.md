---
title: 새 repo에 Agent 지침 적용하기
issue: "INTERNAL"
kind: guide
paths: [templates/AGENTS.md, scripts/install-pstack.sh, scripts/check-docs.sh]
updated: 2026-12-09
sources: [INTERNAL-global-pstack-and-minimal-agents-md, INTERNAL-github-issue-workflow-and-docs-schema]
related: [INTERNAL-orca-dev-environment]
tags: [pstack, agents-md]
---

# 새 repo에 지침 적용하기

새 repo에는 `templates/AGENTS.md` 하나만 넣는다. pstack은 머신 전역에 한 번 설치하고 모든 repo가 함께 쓴다.

```mermaid
flowchart LR
    subgraph machine["머신 전역 (한 번)"]
        I[onboard/scripts/install-pstack.sh] --> P["~/.agents/plugins/pstack<br/>(배포본 원본)"]
        P -->|symlink| CX["~/.agents/skills/*<br/>Codex"]
        P -->|user 플러그인 pstack@agents-local| CC[Claude Code]
    end
    subgraph repo["새 repo"]
        A[AGENTS.md] -.->|"&lt;pstack&gt; 경로"| P
        CL["CLAUDE.md: @AGENTS.md"] --> A
    end
```

## 1. 머신에 pstack 설치 (머신마다 한 번)

```sh
/root/orca/projects/onboard/scripts/install-pstack.sh          # main
/root/orca/projects/onboard/scripts/install-pstack.sh <ref>    # 특정 commit이나 branch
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
2. 맨 위 두 줄(프로젝트 이름, 소개, 검증 명령)만 채운다. `harness:begin`~`harness:end` 블록은 그대로 둔다.
3. Claude Code도 쓰면 `CLAUDE.md`에 `@AGENTS.md` 한 줄을 넣는다. Codex는 `AGENTS.md`를 직접 읽는다.
4. `docs/index.md`, `docs/ADR/README.md`, `docs/wiki/README.md`를 만든다. 목차 표만 있으면 된다.
5. Agent가 Issue를 읽고 댓글을 남길 수 있게 `gh auth status`를 확인한다.
6. 문서 규칙을 기계로 검사하려면 onboard의 `scripts/check-docs.sh`를 복사해 검증 명령에 넣는다. 선택 사항이다.

블록을 갱신할 때는 onboard의 `templates/AGENTS.md`에서 블록만 다시 복사한다.

## 3. onboard에 두고 가는 것

- `issues/`, `scripts/dispatch-issue.sh`, `.harness/config`: Orca에서 Issue마다 Coordinator 세션을 띄우는 onboard 시험 환경
- `scripts/verify.sh`, `scripts/harness-check.sh`, `scripts/check-issues.sh`: onboard 검사
- `scripts/install-pstack.sh`: 머신 설정 도구
- `docs/`: onboard의 ADR과 wiki

## 4. 남은 과제

- AGENTS.md만 있는 repo에서 Agent가 poteto-mode를 실제로 따르는지 확인한다.
- Codex에는 pstack 어댑터가 없다. Cursor 전용 단계를 Codex가 어떻게 처리하는지 확인하지 않았다.
- onboard에는 GitHub remote가 없어서 Issue 댓글 보고를 onboard에서 시험할 수 없다. 실제 GitHub repo에서 확인해야 한다.
