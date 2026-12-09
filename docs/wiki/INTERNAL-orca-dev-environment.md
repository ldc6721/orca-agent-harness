---
title: onboard Orca 개발 환경
issue: "INTERNAL"
kind: architecture
paths: [scripts/**, .harness/**, .github/**, AGENTS.md, templates/AGENTS.md]
updated: 2026-12-09
sources: ["#1", "#2", INTERNAL-dispatch-from-github-issues, INTERNAL-local-issues-and-claude-coordinator, INTERNAL-global-pstack-and-minimal-agents-md, INTERNAL-github-issue-workflow-and-docs-schema]
related: [INTERNAL-agents-md-porting, INTERNAL-stage-branch-and-versioning]
tags: [orca, harness, pstack]
---

# onboard Orca 개발 환경

## 구성 요소

| 구성 요소 | 위치 | 역할 |
|---|---|---|
| Issue | GitHub Issue (`ldc6721/orca-agent-harness`), 형식은 `.github/ISSUE_TEMPLATE/task.md` | Problem, Acceptance Criteria, Constraints. 단계 보고와 완료 보고는 Issue 댓글로 남는다. #1, #2는 예전 로컬 `issues/` 파일을 옮긴 것이다 |
| 브랜치와 버전 | `stage`(통합, GitHub 기본), `master`(릴리스), `VERSION` | 작업 브랜치는 `stage`에서 만들고 PR로 merge. `master`는 릴리스 때만. 보호 기능은 없고 약속으로 지킴 |
| 하네스 설정 | `.harness/config`, `scripts/harness-config.sh <KEY>` | `BASE_BRANCH`(지금 `stage`), `SETUP`(run, skip, inherit), `COORDINATOR_AGENT`. 환경변수 `HARNESS_<KEY>`로 한 번만 바꿀 수 있음 |
| Agent 지침 | `AGENTS.md`의 `harness:begin`~`harness:end` 블록 (`CLAUDE.md`가 `@AGENTS.md`로 가져와 자동 로드) | 작업 흐름(GitHub Issue 분석), pstack 사용 방법, 규칙, 보고 규격(단계 보고, 완료 보고), 문서 규칙과 frontmatter 스키마. 원본은 새 repo에 복사하는 `templates/AGENTS.md`. 블록 밖 onboard 절은 로컬 Issue 파일, dispatch, Orca 상태 comment |
| pstack | 머신 전역 `~/.agents/plugins/pstack` (repo 밖) | `scripts/install-pstack.sh`로 설치. Codex는 `~/.agents/skills` 링크, Claude Code는 user 플러그인 `pstack@agents-local`. [INTERNAL-agents-md-porting](INTERNAL-agents-md-porting.md) |
| Dispatch | `scripts/dispatch-issue.sh <N>` | GitHub Issue #N이 OPEN인지, 본문이 `check-issues.sh`를 통과하는지, 하네스 파일이 `BASE_BRANCH`에 commit되어 있는지 확인한다. 그다음 `BASE_BRANCH`에서 Orca worktree `issue-N`을 만들고(`--issue N`으로 연결) `COORDINATOR_AGENT`를 `SETUP` 정책으로 실행 |
| 검증 | `scripts/verify.sh` | 프로젝트 검사(onboard에는 아직 없음) 다음에 `harness-check.sh`를 실행. Coordinator와 사람이 같은 명령을 씀 |
| 하네스 검사 | `scripts/harness-check.sh` | 하네스 스크립트의 실행 권한과 문법, 설정 키, AGENTS.md 블록이 `templates/AGENTS.md` 블록과 같은지, `@AGENTS.md`, 전역 pstack 설치, Issue template 형식, `docs/`가 있으면 문서 규칙 |
| 문서 규칙 검사 | `scripts/check-docs.sh [docs-dir]` | `docs/index.md`와 폴더 README가 있는지, 파일 이름 `<KEY>-<kebab-subject>.md`, 필수 frontmatter 필드, `issue`가 파일 키와 같은지, wiki `kind` 값, 두 목차에 모두 실렸는지. 새 repo에는 선택으로 복사 |
| Issue 형식 검사 | `scripts/check-issues.sh <dir | file.md>` | `## Problem`, `## Acceptance Criteria`가 있는지 검사. code fence와 HTML 주석 안의 heading은 세지 않는다. dispatch가 Issue 본문에, `harness-check.sh`가 Issue template에 실행 (#1, #2) |

### `check-issues.sh`의 알려진 한계

issue #2 interrogate에서 실행으로 확인했다. 모두 issue #1의 heading parser(`headings()`)에서 온 것이고, issue #2 변경 전(`7988fbd`)에도 결과가 같다. 아직 고치지 않았다.

- 열린 code fence 안의 `` ```js ``나 `~~~ text`처럼 뒤에 글이 붙은 fence 줄을 닫는 fence로 본다. CommonMark에서 닫는 fence 뒤에는 공백만 올 수 있다. 그래서 code block 안의 heading을 세고, 형식이 틀린 Issue가 통과한다.
- `## Problem <!-- note -->`처럼 heading 끝에 inline 주석이 붙으면 heading 글자가 `Problem`과 같지 않다고 보고 거부한다. 안전한 쪽(dispatch 거부)으로 틀린다.

## 흐름

```mermaid
flowchart TD
    H[사람: GitHub Issue 작성] --> D[scripts/dispatch-issue.sh N]
    D -->|orca worktree create| C[Coordinator 세션 하나<br/>issue-N worktree]
    C --> A[AGENTS.md 블록<br/>자동 로드]
    A --> AD[전역 pstack 어댑터 읽기]
    AD --> PM[poteto-mode: playbook 선택]
    PM -->|필요한 스킬| SK[~/.agents/plugins/pstack/skills/*/SKILL.md]
    PM -->|subagent 필요| AG[Claude Code Agent 도구<br/>같은 세션, 같은 worktree]
    PM -->|playbook 단계마다| SR[단계 보고<br/>Issue 댓글]
    PM --> V[verify.sh, commit, 완료 보고]
    V --> M[사람: PR로 stage에 merge]
```

1. 사람이 Issue template으로 GitHub Issue를 쓴다.
2. `scripts/dispatch-issue.sh N`을 실행하면 `issue-N` worktree가 생기고 Coordinator 세션이 시작된다.
3. Coordinator는 AGENTS.md를 따른다. Issue에서 왜, 무엇을, 인수조건을 뽑고, 관련 wiki를 `paths`로 찾는다. 전역 pstack의 어댑터와 `poteto-mode`를 읽고, playbook 단계마다 필요한 스킬을 읽고 단계 보고를 남긴다. subagent는 Claude Code `Agent` 도구로 세션 안에서 띄운다. Orca Worker는 쓰지 않는다.
4. PR, push, CI 같은 GitHub 단계는 건너뛰고 한 줄로 남긴다. 지금 브랜치에 commit하고 완료 보고를 쓴다.
5. 사람이 보고와 diff를 검토한 뒤 `BASE_BRANCH`에 merge한다.

Orca Worker 기반 구조는 Issue #1, #2에서 동작을 확인한 뒤 [INTERNAL-global-pstack-and-minimal-agents-md](../ADR/INTERNAL-global-pstack-and-minimal-agents-md.md)로 대체했다.
