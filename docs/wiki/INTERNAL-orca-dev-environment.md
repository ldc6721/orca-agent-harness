---
title: orca-agent-harness Orca 개발 환경
issue: "INTERNAL"
kind: architecture
paths: [scripts/**, .harness/**, .github/**, AGENTS.md, templates/AGENTS.md]
updated: 2026-12-11
sources: ["#1", "#2", "#3", "#8", INTERNAL-dispatch-from-github-issues, INTERNAL-local-issues-and-claude-coordinator, INTERNAL-global-pstack-and-minimal-agents-md, INTERNAL-github-issue-workflow-and-docs-schema]
related: [INTERNAL-agents-md-porting]
tags: [orca, harness, pstack]
---

# orca-agent-harness Orca 개발 환경

## 구성 요소

| 구성 요소 | 위치 | 역할 |
|---|---|---|
| Issue | GitHub Issue (`ldc6721/orca-agent-harness`), 형식은 `.github/ISSUE_TEMPLATE/task.md`, 작성 규칙은 `.github/ISSUE-WRITING.md` | Problem, Acceptance Criteria, Constraints. 새 Issue는 GitHub Project 3에 Status `Backlog`로 넣는다. 단계 보고와 완료 보고는 Issue 댓글로 남는다. #1, #2는 예전 로컬 `issues/` 파일을 옮긴 것이다 |
| 브랜치와 버전 | `master`(기본), 작업 브랜치, 태그 `v<VERSION>`, `VERSION` | 작업 브랜치는 `master`에서 만들고 PR로 merge. 릴리스는 태그로 표시. 브랜치 보호는 없고 약속으로 지킴 |
| 하네스 설정 | `.harness/config`, `scripts/harness-config.sh <KEY>` | `BASE_BRANCH`(지금 `master`), `SETUP`(run, skip, inherit), `COORDINATOR_AGENT`. 환경변수 `HARNESS_<KEY>`로 한 번만 바꿀 수 있음 |
| Agent 지침 | `AGENTS.md`의 `harness:begin`~`harness:end` 블록 (`CLAUDE.md`가 `@AGENTS.md`로 가져와 자동 로드) | 작업 흐름(GitHub Issue 분석), pstack 사용 방법, 규칙, 보고 규격(단계 보고, 완료 보고), 문서 규칙과 frontmatter 스키마. 원본은 새 repo에 복사하는 `templates/AGENTS.md`. 블록 밖 orca-agent-harness 절은 로컬 Issue 파일, dispatch, Orca 상태 comment |
| pstack | 머신 전역 `~/.agents/plugins/pstack` (repo 밖) | `scripts/install-pstack.sh`로 설치. Codex는 `~/.agents/skills` 링크, Claude Code는 user 플러그인 `pstack@agents-local`. [INTERNAL-agents-md-porting](INTERNAL-agents-md-porting.md) |
| Dispatch | `scripts/dispatch-issue.sh <N>` | GitHub Issue #N이 OPEN인지, 본문이 `check-issues.sh`를 통과하는지, 하네스 파일이 `BASE_BRANCH`에 commit되어 있는지 확인한다. 그다음 `BASE_BRANCH`에서 Orca worktree `issue-N`을 만들고(`--issue N`으로 연결) `COORDINATOR_AGENT`를 `SETUP` 정책으로 실행 |
| 검증 | `scripts/verify.sh` | 프로젝트 검사(orca-agent-harness에는 아직 없음) 다음에 `harness-check.sh`와 `check-issues-test.sh`를 실행. Coordinator와 사람이 같은 명령을 씀 |
| 하네스 검사 | `scripts/harness-check.sh` | 하네스 스크립트의 실행 권한과 문법, 설정 키, AGENTS.md 블록이 `templates/AGENTS.md` 블록과 같은지, `@AGENTS.md`, 전역 pstack 설치, Issue template 형식, `docs/`가 있으면 문서 규칙 |
| 문서 규칙 검사 | `scripts/check-docs.sh [docs-dir]` | `docs/index.md`와 폴더 README가 있는지, 파일 이름 `<KEY>-<kebab-subject>.md`, 필수 frontmatter 필드, `issue`가 파일 키와 같은지, wiki `kind` 값, 두 목차에 모두 실렸는지. 새 repo에는 선택으로 복사 |
| Issue 형식 검사 | `scripts/check-issues.sh <dir | file.md>` | `## Problem`, `## Acceptance Criteria`가 있는지 검사. code fence와 HTML 주석 안의 heading은 세지 않는다. dispatch가 Issue 본문에, `harness-check.sh`가 Issue template에 실행. 회귀 검사는 `scripts/check-issues-test.sh` (#1, #2, #3) |

### `check-issues.sh`의 heading 해석

issue #2 interrogate에서 찾은 결함 두 개를 issue #3에서 고쳤다. `scripts/check-issues-test.sh`가 아래 동작을 검사하고, `scripts/verify.sh`가 이 검사를 실행한다.

- 열린 code fence는 같은 문자로, 여는 fence 이상 길이이고, 뒤에 공백만 있는 줄에서만 닫힌다(CommonMark). `` ```js ``, `~~~ text` 줄은 fence를 닫지 않으므로, 그 뒤 fence 안의 heading은 세지 않는다.
- heading 줄 안의 `<!-- ... -->`는 heading 글자에서 뺀다. `## Problem <!-- note -->`는 `Problem` 섹션이다.
- `<!--`로 시작하는 줄부터 `-->`가 있는 줄까지는 HTML 주석이라 그 안의 heading은 세지 않는다.

남은 한계: blockquote(`>`)와 list 안의 fence와 heading은 따로 해석하지 않는다. 그 줄들도 위 규칙으로 읽는다. 이 때문에 결과가 틀리는 Issue 본문은 아직 확인하지 않았다(가설).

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
    V --> M[사람: PR로 master에 merge]
```

1. 사람이 Issue template으로 GitHub Issue를 쓴다.
2. `scripts/dispatch-issue.sh N`을 실행하면 `issue-N` worktree가 생기고 Coordinator 세션이 시작된다.
3. Coordinator는 AGENTS.md를 따른다. Issue에서 왜, 무엇을, 인수조건을 뽑고, 관련 wiki를 `paths`로 찾는다. 전역 pstack의 어댑터와 `poteto-mode`를 읽고, playbook 단계마다 필요한 스킬을 읽고 단계 보고를 남긴다. subagent는 Claude Code `Agent` 도구로 세션 안에서 띄운다. Orca Worker는 쓰지 않는다.
4. PR, push, CI 같은 GitHub 단계는 건너뛰고 한 줄로 남긴다. 지금 브랜치에 commit하고 완료 보고를 쓴다.
5. 사람이 보고와 diff를 검토한 뒤 `BASE_BRANCH`에 merge한다.

Orca Worker 기반 구조는 Issue #1, #2에서 동작을 확인한 뒤 [INTERNAL-global-pstack-and-minimal-agents-md](../ADR/INTERNAL-global-pstack-and-minimal-agents-md.md)로 대체했다.
