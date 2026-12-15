---
title: orca-agent-harness Orca 개발 환경
issue: "INTERNAL"
kind: architecture
paths: [scripts/**, .harness/**, .github/**, AGENTS.md, templates/AGENTS.md]
updated: 2026-12-15
sources: ["#1", "#2", "#3", "#8", "#10", "#12", "#14", "#18", "#20", "#22", "#24", "#26", "#30", 12-coordinator-opens-pr-from-ready-issues, INTERNAL-dispatch-from-github-issues, INTERNAL-local-issues-and-claude-coordinator, INTERNAL-global-pstack-and-minimal-agents-md, INTERNAL-github-issue-workflow-and-docs-schema, 22-report-at-four-points, 24-split-reports-into-fixed-elements, 26-set-issue-metadata-at-creation, 30-dispatch-requesting-agent]
related: [INTERNAL-agents-md-porting]
tags: [orca, harness, pstack]
---

# orca-agent-harness Orca 개발 환경

## 구성 요소

| 구성 요소 | 위치 | 역할 |
|---|---|---|
| Issue | GitHub Issue (`ldc6721/orca-agent-harness`), 형식은 `.github/ISSUE_TEMPLATE/task.md`, 작성 규칙은 `.github/ISSUE-WRITING.md` | Problem, Acceptance Criteria, Constraints. 만들 때 담당자, type, label, milestone, 다른 Issue와의 관계(relates to, blocked by, parent)도 정한다. 만드는 사람이 정하지 않은 값은 Agent의 제안값을 쓴다([26-set-issue-metadata-at-creation](../ADR/26-set-issue-metadata-at-creation.md)). 새 Issue는 GitHub Project 3에 Status `Backlog`로 넣는다. Status는 `Backlog` → `Ready`(사람) → `In progress`(dispatch 또는 Coordinator) → `In review`(Coordinator가 PR 생성 후) → `Done`(사람 또는 Project workflow)으로 간다. Coordinator가 `멈춤` 보고를 남기고 멈추면 `In progress` → `Blocked`로 바꾼다. 사람이 답을 댓글로 남기고 `In progress`로 되돌린다. 보고(`계획`, `구현`, `테스트`, `최종 리뷰`, `멈춤`)는 Issue 댓글로 남는다. #1, #2는 예전 로컬 `issues/` 파일을 옮긴 것이다 |
| 브랜치와 버전 | `master`(기본), 작업 브랜치, 태그 `v<VERSION>`, `VERSION` | 작업 브랜치는 `master`에서 만든다. Coordinator가 `origin/master`에 rebase하고 push해서 PR을 만든다. merge는 사람이 한다. 릴리스는 태그로 표시. 브랜치 보호는 없고 약속으로 지킴 |
| 하네스 설정 | `.harness/config`, `scripts/harness-config.sh <KEY>` | `BASE_BRANCH`(지금 `master`), `SETUP`(run, skip, inherit), `COORDINATOR_AGENT`(dispatch를 실행한 Agent를 알 수 없을 때 쓸 Agent), `PROJECT_URL`(Status를 읽고 바꿀 GitHub Project). 환경변수 `HARNESS_<KEY>`로 한 번만 바꿀 수 있음 |
| Agent 지침 | `AGENTS.md`의 `harness:begin`~`harness:end` 블록 (`CLAUDE.md`가 `@AGENTS.md`로 가져와 자동 로드) | 작업 흐름(GitHub Issue 분석, Status 확인), 멈출 때와 다시 시작할 때(Status `Blocked`), pstack 사용 방법, 규칙, 언어 규칙(PR과 Issue 댓글은 한국어), PR과 Status, gh 2.4.0 대체 명령, 보고(`계획`, `구현`, `테스트`, `최종 리뷰` 네 번, 멈추면 `멈춤`. 보고마다 정해진 요소를 `###` 제목으로 쓴다), 문서 규칙과 frontmatter 스키마. 원본은 새 repo에 복사하는 `templates/AGENTS.md`. 블록 밖 orca-agent-harness 절은 dispatch, Orca 상태 comment, `issue-status.sh` |
| pstack | 머신 전역 `~/.agents/plugins/pstack` (repo 밖) | `scripts/install-pstack.sh`로 설치. Codex는 `~/.agents/skills` 링크, Claude Code는 user 플러그인 `pstack@agents-local`. [INTERNAL-agents-md-porting](INTERNAL-agents-md-porting.md) |
| Dispatch | `scripts/dispatch-issue.sh <N> [--dry-run]` | 인자가 `<N>` 또는 `<N> --dry-run`이 아니면(인자 없음, 모르는 옵션, 세 개 이상) usage를 stderr에 쓰고 `gh`, `orca`를 부르기 전에 exit 2 (#14). 그다음 GitHub Issue #N이 OPEN인지, 본문이 `check-issues.sh`를 통과하는지, Project Status가 `Ready`인지, 하네스 파일이 `BASE_BRANCH`에 commit되어 있는지 확인한다. 하나라도 아니면 worktree를 만들지 않고 exit 1. 그다음 `BASE_BRANCH`에서 Orca worktree `issue-N`을 만들고(`--issue N`으로 연결) Coordinator를 `SETUP` 정책으로 실행한 뒤 Status를 `In progress`로 바꾼다. Coordinator는 `HARNESS_COORDINATOR_AGENT`, dispatch를 실행한 Agent(`CODEX_THREAD_ID`면 `codex`, `CLAUDECODE`면 `claude`), `COORDINATOR_AGENT` 순서로 정한다([30-dispatch-requesting-agent](../ADR/30-dispatch-requesting-agent.md)). `--dry-run`은 Status 검사까지 하고 Status를 바꾸지 않는다 |
| Status | `scripts/issue-status.sh <N> [<Status>]` | `PROJECT_URL` Project에서 Issue #N의 Status를 출력하거나 바꾼다. `gh api graphql` 질의 한 번으로 item, 필드, option id를 읽는다. Project에 없거나 없는 Status 이름이면 exit 1. 이미 그 Status이면 바꾸지 않는다 |
| 검증 | `scripts/verify.sh` | 임시 홈에서 스킬 설치와 기존 파일 보호 검사(`scripts/install-skill-test.sh`) 다음에 `harness-check.sh`, `check-issues-test.sh`, `dispatch-issue-test.sh`(stub `gh`, `orca`와 임시 repo로 인자와 Agent 선택 검사, 네트워크 없음)를 실행. Coordinator와 사람이 같은 명령을 씀 |
| 하네스 검사 | `scripts/harness-check.sh` | 하네스 스크립트(`issue-status.sh` 포함)의 실행 권한과 문법, 설정 키(`PROJECT_URL` 포함), AGENTS.md 블록이 `templates/AGENTS.md` 블록과 같은지, `@AGENTS.md`, `.github/ISSUE-WRITING.md`가 `templates/ISSUE-WRITING.md`와 같은지, 전역 pstack 설치, Issue template 형식, `docs/`가 있으면 문서 규칙 |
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
    H[사람: GitHub Issue 작성<br/>Status Backlog] --> R[사람: Status Ready]
    R --> D[scripts/dispatch-issue.sh N]
    D -->|Status가 Ready가 아님| X[exit 1, worktree 없음]
    D -->|orca worktree create| C[Coordinator 세션 하나<br/>issue-N worktree]
    D -->|issue-status.sh| IP[Status In progress]
    C --> A[AGENTS.md 블록<br/>자동 로드]
    A --> AD[전역 pstack 어댑터 읽기]
    AD --> PM[poteto-mode: playbook 선택]
    PM -->|필요한 스킬| SK[~/.agents/plugins/pstack/skills/*/SKILL.md]
    PM -->|subagent 필요| AG[Claude Code Agent 도구<br/>같은 세션, 같은 worktree]
    PM -->|구현 전| SR[계획 보고]
    PM --> V[commit, 구현 보고, git fetch,<br/>origin/master에 rebase, verify.sh]
    PM -->|모호한 Issue에 질문| B
    V -->|충돌 또는 검증 실패| B[멈춤 보고, push 안 함]
    B --> BL[Status Blocked]
    BL -->|사람: 답을 댓글로 남김| IP2[사람: Status In progress]
    IP2 --> PM
    V -->|통과| P[테스트 보고, push, PR 생성<br/>Closes #N]
    P --> IR[Status In review, 최종 리뷰 보고,<br/>PR 본문에 보고 링크]
    IR --> M[사람: PR을 master에 merge<br/>Status Done]
```

1. 사람이나 사람의 요청을 받은 Agent가 Issue template으로 GitHub Issue를 쓴다. 담당자, type, label, milestone, 관계를 정하고 Project 3에 Status `Backlog`로 넣는다. 시작해도 되면 사람이 `Ready`로 옮긴다.
2. `scripts/dispatch-issue.sh N`을 실행한다. Status가 `Ready`가 아니면 이유를 출력하고 exit 1로 끝난다. `Ready`이면 `issue-N` worktree가 생기고 Coordinator 세션이 시작된다. 그다음 dispatch가 Status를 `In progress`로 바꾼다.
3. Coordinator는 AGENTS.md를 따른다. Issue에서 왜, 무엇을, 인수조건을 뽑고, Status를 확인하고, 관련 wiki를 `paths`로 찾는다. 전역 pstack의 어댑터와 `poteto-mode`를 읽고, playbook 단계마다 필요한 스킬을 읽는다. 구현을 시작하기 전에 `계획` 보고를 Issue 댓글로 남긴다. subagent는 Claude Code `Agent` 도구로 세션 안에서 띄운다. Orca Worker는 쓰지 않는다.
4. 작업이 끝나면 Coordinator는 commit하고 `구현` 보고를 남긴다. `git fetch` 후 `origin/master`에 rebase한다. 그다음 `scripts/verify.sh`를 다시 실행하고, 통과하면 `테스트` 보고를 남긴다. 충돌하거나 검증이 실패하면 push하지 않고 `멈춤` 보고를 남기고 멈춘다. Issue가 모호해서 질문을 남기고 멈출 때도 같다. 멈출 때 Coordinator는 보고를 남긴 뒤 Status를 `Blocked`로 바꾼다. 사람이 답을 댓글로 남기고 Status를 `In progress`로 되돌린다. 그러면 Coordinator가 새 댓글을 읽고 멈춘 단계부터 이어서 일한다.
5. Coordinator는 작업 브랜치를 push하고 `master`를 향하는 PR을 만든다. PR 본문에는 변경 요약과 `Closes #N`을 넣는다. 그다음 Status를 `In review`로 바꾸고, `최종 리뷰` 보고를 Issue 댓글로 쓰고, PR 본문에 그 댓글 링크를 더한다. 인수조건 결과와 그림은 `최종 리뷰`에만 쓴다([22-report-at-four-points](../ADR/22-report-at-four-points.md)). 보고의 요소와 순서는 `AGENTS.md`의 보고 절에 있다([24-split-reports-into-fixed-elements](../ADR/24-split-reports-into-fixed-elements.md)). PR을 만든 뒤 commit을 더하면 Coordinator가 `최종 리뷰` 댓글을 고치고, 사람이 다시 봐야 할 변경이면 짧은 새 댓글도 남긴다. 이 머신의 WSL에는 Chrome이 없어서 archify의 `finalize`가 `browser-check`에서 멈춘다. `archify export-svg <type> <input.json> <output.svg> --theme light`는 브라우저 없이 SVG를 만든다(archify 3.3.5에서 확인). CI 단계는 `Skipped:` 한 줄로 넘긴다.
6. 사람이 PR과 보고를 검토하고 `master`에 merge한다. `Done`으로 옮기는 것은 사람이나 GitHub Project workflow가 한다.

Orca Worker 기반 구조는 Issue #1, #2에서 동작을 확인한 뒤 [INTERNAL-global-pstack-and-minimal-agents-md](../ADR/INTERNAL-global-pstack-and-minimal-agents-md.md)로 대체했다.
