---
title: orca-agent-harness Orca 개발 환경
summary: orca-agent-harness 구성 요소, Issue dispatch 흐름, 검사 스크립트, `check-issues.sh`의 한계
issue: "INTERNAL"
kind: architecture
paths: [scripts/**, .harness/**, .github/**, AGENTS.md, skills/orca-agent-harness/**]
updated: 2026-12-18
sources: ["#87", "#77", "#71", "#68", "#67", "#63", "#55", "#46", "#45", "#48", "#43", "#42", "#40", "#38", "#35", "#31", "#1", "#2", "#3", "#8", "#10", "#12", "#14", "#18", "#20", "#22", "#24", "#26", "#30", 12-coordinator-opens-pr-from-ready-issues, INTERNAL-dispatch-from-github-issues, INTERNAL-local-issues-and-claude-coordinator, INTERNAL-global-pstack-and-minimal-agents-md, INTERNAL-github-issue-workflow-and-docs-schema, 22-report-at-four-points, 24-split-reports-into-fixed-elements, 26-set-issue-metadata-at-creation, 30-dispatch-requesting-agent]
related: [87-protect-master-with-ruleset, INTERNAL-agents-md-porting, 71-run-fast-checks-per-unit, 68-check-pr-ci-before-final-review, 67-run-verify-in-github-actions, 31-external-issue-scheduling, 35-resolve-rebase-conflicts, 45-independent-review-before-push, 46-generate-docs-index, 55-install-skill-with-skills-cli, 63-delegate-pstack-implementation]
tags: [orca, harness, pstack]
---

# orca-agent-harness Orca 개발 환경

## 구성 요소

| 구성 요소 | 위치 | 역할 |
|---|---|---|
| Issue | GitHub Issue (`ldc6721/orca-agent-harness`), 형식은 `.github/ISSUE_TEMPLATE/task.md`, 작성 규칙은 `.github/ISSUE-WRITING.md` | Problem, Acceptance Criteria, Constraints. 만들 때 담당자, type, label, milestone, 다른 Issue와의 관계(relates to, blocked by, parent)도 정한다. 만드는 사람이 정하지 않은 값은 Agent의 제안값을 쓴다([26-set-issue-metadata-at-creation](../ADR/26-set-issue-metadata-at-creation.md)). 작업을 시작할 때 사람이나 외부 자동화가 열린 Issue 번호를 전달한다. 보고(`계획`, `구현`, `테스트`, `최종 리뷰`, `멈춤`)는 Issue 댓글로 남는다. #1, #2는 예전 로컬 `issues/` 파일을 옮긴 것이다 |
| 브랜치와 버전 | `master`(기본), 작업 브랜치, 태그 `v<VERSION>`, `VERSION` | 작업 브랜치는 `master`에서 만든다. Coordinator가 `origin/master`에 rebase하고 push해서 PR을 만든다. merge는 사람이 한다. 릴리스는 태그로 표시. ruleset "master 보호"가 직접 push, force push, 삭제를 막고 PR merge에 `verify` 통과를 요구([87-protect-master-with-ruleset](../ADR/87-protect-master-with-ruleset.md)) |
| 하네스 설정 | `.harness/config`, `scripts/harness-config.sh <KEY>` | `BASE_BRANCH`(지금 `master`), `SETUP`(run, skip, inherit), `COORDINATOR_AGENT`(dispatch를 실행한 Agent를 알 수 없을 때 쓸 Agent). 환경변수 `HARNESS_<KEY>`로 한 번만 바꿀 수 있음 |
| Coordinator 지침 | 설치된 `orca-agent-harness` 스킬과 [Coordinator 절차](../../skills/orca-agent-harness/references/coordinator.md) | 실행 목표와 완료·멈춤 기준, Issue 분석, pstack, 보고, 검증, rebase, 독립 리뷰와 PR 절차. 루트 `AGENTS.md`는 이 저장소의 작업 지침을 제공하며 `CLAUDE.md`가 이를 가져온다 |
| pstack | 머신 전역 `~/.agents/plugins/pstack` (repo 밖) | `scripts/install-pstack.sh`로 선택 설치. Codex는 `~/.agents/skills` 링크, Claude Code는 user 플러그인 `pstack@agents-local`. [INTERNAL-agents-md-porting](INTERNAL-agents-md-porting.md) |
| Dispatch | `scripts/dispatch-issue.sh <N> [--dry-run]` | 인자가 `<N>` 또는 `<N> --dry-run`이 아니면(인자 없음, 모르는 옵션, 세 개 이상) usage를 stderr에 쓰고 `gh`, `orca`를 부르기 전에 exit 2 (#14). 그다음 GitHub Issue #N이 OPEN인지, 본문이 `check-issues.sh`를 통과하는지, 하네스 파일이 `BASE_BRANCH`에 commit되어 있는지 확인한다. 하나라도 아니면 worktree를 만들지 않고 exit 1. 그다음 `BASE_BRANCH`에서 Orca worktree `issue-N`을 만들고(`--issue N`으로 연결) Coordinator를 `SETUP` 정책으로 실행한다. Coordinator는 `HARNESS_COORDINATOR_AGENT`, 감지한 호출자, `COORDINATOR_AGENT` 순서로 정한다. Codex와 Claude Code 변수가 둘 다 있거나 둘 다 없으면 설정값을 쓴다. [Agent 선택 규칙](../ADR/30-dispatch-requesting-agent.md) `--dry-run`은 같은 검사를 거쳐 Orca 명령을 출력한다 |
| 검증 | `scripts/verify.sh` | 스킬 폴더만 복사해 상대 링크가 폴더 안의 실제 파일을 가리키는지, 개발 전용 경로 참조가 없는지, Issue 초안 형식이 맞는지 검사(`scripts/skill-test.sh`, 네트워크와 `npx` 없이 실행) 다음에 `harness-check.sh`, `pstack-test.sh`(임시 홈에서 미설치, 정상, 손상 검사), `check-issues-test.sh`, `dispatch-issue-test.sh`(대역 `gh`, `orca`로 인자, Issue 검증, dispatch와 `--dry-run`의 Agent 선택, 시작 프롬프트 검사), `docs-index-test.sh`(임시 Git 저장소에서 목차 생성, 오래된 목차, 충돌 복구 검사), `docs-index.sh --check`를 실행. Coordinator와 사람이 같은 명령을 씀. GitHub Actions(`.github/workflows/verify.yml`)도 `master`를 향하는 PR과 `master` push마다 같은 명령을 실행하고, CI에서는 `shellcheck`가 없으면 실패한다([67-run-verify-in-github-actions](../ADR/67-run-verify-in-github-actions.md)) |
| 하네스 검사 | `scripts/harness-check.sh` | 하네스 스크립트의 실행 권한과 문법, dispatch 설정 키, `AGENTS.md`가 공통 Coordinator 절차를 가리키는지, `@AGENTS.md`, `.github/ISSUE-WRITING.md`가 `skills/orca-agent-harness/templates/ISSUE-WRITING.md`와 같은지, 전역 pstack 설치 흔적이 있으면 무결성, Issue template 형식, `docs/`가 있으면 문서 규칙 |
| 문서 규칙 검사 | `scripts/check-docs.sh [docs-dir]` | `docs/index.md`와 폴더 README가 있는지, 파일 이름 `<KEY>-<kebab-subject>.md`, 필수 frontmatter 필드, `issue`가 파일 키와 같은지, wiki `kind` 값, 두 목차에 모두 실렸는지. 새 repo에는 선택으로 복사 |
| 문서 목차 생성 | `scripts/docs-index.sh [--check]` | frontmatter로 `docs/index.md`, `docs/ADR/README.md`, `docs/wiki/README.md`의 표식 사이 표를 생성한다. 문서를 추가, 변경, 삭제한 뒤 실행한다. `--check`는 파일을 바꾸지 않고, 목차가 생성 결과와 다르면 exit 1. 이 저장소 전용이며 wiki의 `summary`도 검사한다([46-generate-docs-index](../ADR/46-generate-docs-index.md)) |
| Issue 형식 검사 | `scripts/check-issues.sh <dir | file.md>` | `## Problem`, `## Acceptance Criteria`가 있는지 검사. code fence와 HTML 주석 안의 heading은 세지 않는다. dispatch가 Issue 본문에, `harness-check.sh`가 Issue template에 실행. 회귀 검사는 `scripts/check-issues-test.sh` (#1, #2, #3) |

### Coordinator의 모델과 effort

dispatch는 요청 Agent와 최종 Coordinator가 같을 때 현재 세션 기록을 읽는다. 각 항목에서 환경변수로 명시한 값이 상속 값에 우선한다. 값이 없는 항목은 Orca 인자에서 생략한다. 실제 실행과 `--dry-run`은 같은 인자 배열을 사용한다. [사용 방법](../../README.md#모델과-effort) · [결정 기록](../ADR/33-dispatch-session-settings.md)

### `check-issues.sh`의 heading 해석

issue #2 interrogate에서 찾은 결함 두 개를 issue #3에서 고쳤다. `scripts/check-issues-test.sh`가 아래 동작을 검사하고, `scripts/verify.sh`가 이 검사를 실행한다.

- 열린 code fence는 같은 문자로, 여는 fence 이상 길이이고, 뒤에 공백만 있는 줄에서만 닫힌다(CommonMark). `` ```js ``, `~~~ text` 줄은 fence를 닫지 않으므로, 그 뒤 fence 안의 heading은 세지 않는다.
- heading 줄 안의 `<!-- ... -->`는 heading 글자에서 뺀다. `## Problem <!-- note -->`는 `Problem` 섹션이다.
- `<!--`로 시작하는 줄부터 `-->`가 있는 줄까지는 HTML 주석이라 그 안의 heading은 세지 않는다.

남은 한계: blockquote(`>`)와 list 안의 fence와 heading은 따로 해석하지 않는다. 그 줄들도 위 규칙으로 읽는다. 이 때문에 결과가 틀리는 Issue 본문은 아직 확인하지 않았다(가설).

### 목차 충돌 복구

rebase에서 목차 표가 충돌하면 다음 순서로 푼다.

1. 문서 파일과 표 밖의 안내문에 충돌이 있으면 먼저 푼다. 남아 있으면 생성 명령이 파일을 바꾸지 않고 실패한다.
2. `scripts/docs-index.sh`를 실행한다. 표 안의 충돌 표시가 사라지고 양쪽 문서가 한 번씩 나온다.
3. `git add docs`를 실행하고 `git rebase --continue`로 계속한다.

## 흐름

```mermaid
flowchart TD
    H[사람 또는 외부 자동화<br/>열린 GitHub Issue 번호 전달] --> D[scripts/dispatch-issue.sh N]
    D -->|Issue가 닫혔거나 형식 오류| X[exit 1, worktree 없음]
    D -->|orca worktree create| C[Coordinator 세션 하나<br/>issue-N worktree]
    C -->|스킬 이름과 Issue 번호| A[설치된 Coordinator 절차 읽기]
    A -->|파일 누락 또는 읽기 실패| S[이유를 알리고 작업 전 중단]
    A --> AD{pstack 지침을 읽을 수 있나?}
    AD -->|아니요| BF[Agent 기본 기능]
    AD -->|예| PM[poteto-mode: playbook 선택]
    PM -->|필요한 스킬| SK[~/.agents/plugins/pstack/skills/*/SKILL.md]
    PM -->|playbook이 구현 위임 요구| AG[구현 subagent 하나<br/>같은 세션, 같은 worktree<br/>Coordinator는 결과 리뷰, 검증, 보고]
    PM --> SR[계획 보고]
    BF --> SR
    SR --> G[commit, 구현 보고, git fetch,<br/>origin/master에 rebase]
    G -->|충돌| C35{두 변경을 함께 보존할 수 있는가?}
    C35 -->|가능| G35[해결, 검토, 스테이징, rebase 계속]
    G35 -->|후속 충돌| C35
    C35 -->|판단 필요| A35[rebase 취소]
    A35 --> B
    G -->|완료| V[scripts/verify.sh]
    G35 -->|완료| V
    A -->|모호한 Issue에 질문| B
    V -->|검증 실패| B[멈춤 보고, push 안 함]
    B -->|재개 요청| R[이전 멈춤 이유와 새 댓글 확인]
    R --> AD
    V -->|통과| T45[테스트 보고]
    T45 --> RV[독립 리뷰: 읽기 전용 subagent 하나<br/>diff와 코드베이스만 제공]
    T45 -->|subagent 사용 불가| SK45[건너뛴 이유 기록]
    SK45 --> P
    RV -->|결과를 받지 못함| SK45
    RV -->|결과 받음| CMP{고칠 결함이나<br/>의도하지 않은 변경이 있나?}
    CMP -->|아니요| P[push, PR 생성<br/>Closes #N]
    CMP -->|예| FX[수정, commit,<br/>scripts/verify.sh 다시 실행]
    FX -->|통과| P
    FX -->|실패| B
    P --> CK{PR 검사 결과<br/>gh pr checks}
    CK -->|모두 통과| IR[최종 리뷰 보고,<br/>PR 본문에 보고 링크]
    CK -->|2분 안에 등록된 검사 없음<br/>Skipped: CI 기록| IR
    CK -->|이번 변경이 원인인 실패| CF[수정, commit,<br/>scripts/verify.sh]
    CF -->|통과, push| CK
    CF -->|실패| B
    CK -->|관계없거나 고칠 수 없는 실패| B
    IR --> M[사람: PR을 master에 merge]
```

1. 사람이나 사람의 요청을 받은 Agent가 Issue template으로 GitHub Issue를 쓴다. 담당자, type, label, milestone, 관계를 정한다. 생성 직후 담당자 지정으로 Issue의 Planning Status가 `Todo`가 되면 담당자를 유지하고 `Backlog`로 바꾼 뒤 다시 확인한다. 작업 일정과 GitHub Project 보드 관리는 사람이나 외부 자동화가 맡는다.
2. 사람이나 외부 자동화가 `scripts/dispatch-issue.sh N`에 열린 Issue 번호를 전달한다. dispatch는 Issue와 하네스 검사를 통과하면 `issue-N` worktree를 만들고 새 세션에 설치된 `orca-agent-harness` 스킬 이름과 Issue 번호를 전달한다. `dispatch-issue-test.sh`는 템플릿 없는 저장소에서 Orca에 전달되는 프롬프트를 확인한다.
3. Coordinator는 설치된 스킬의 Coordinator 절차와 대상 저장소 지침을 함께 따른다. Issue에서 왜, 무엇을, 인수조건을 뽑고, 관련 wiki를 `paths`로 찾는다. 세션 스킬 목록과 기본 경로에서 pstack을 자동 감지한다. Claude Code는 어댑터를 먼저 읽는다. 두 Agent 모두 가능하면 `poteto-mode`와 해당 playbook을 따른다. 미설치 시 기본 기능을 쓰고, 손상 시 원인을 알리고 기본 기능으로 계속한다. 전체 검증은 끊어진 pstack 스킬 링크를 찾고, 설치 흔적이 있으면 두 필수 문서가 비어 있지 않고 읽을 수 있는지와 poteto-mode 링크 대상을 검사한다. 손상되면 push하지 않고 멈춤 보고를 남긴다. 구현을 시작하기 전에 `계획` 보고를 Issue 댓글로 남긴다. playbook이 구현, 조사와 수정, 기계적 수정을 subagent에 맡기라고 하면 절차가 그 실행을 명시적으로 요청한다. 작업이 작아도 위임한다. Coordinator는 계획, 결과 리뷰(`git status`, `git diff`), commit, 검증, 보고를 맡는다. subagent를 실행할 수 없거나 결과를 받지 못하면 직접 구현하고 `최종 리뷰`에 이유를 남긴다([63-delegate-pstack-implementation](../ADR/63-delegate-pstack-implementation.md)). 대상 저장소 지침에 빠른 검사 명령이 있으면 Coordinator는 첫 구현 단위 전에 이미 있던 오류를 기록하고, Coordinator와 구현 subagent가 구현 단위마다 실행해 이번 변경이 만든 오류가 없어질 때까지 고친다. Coordinator는 subagent가 끝나면 그 명령을 다시 실행한다. 지침에 명령이 없으면 건너뛴다. 작업 브랜치에 commit하거나 push할 때 `--no-verify` 등으로 git hook을 건너뛰지 않는다([71-run-fast-checks-per-unit](../ADR/71-run-fast-checks-per-unit.md)). subagent는 Claude Code `Agent` 도구로 같은 세션과 같은 worktree에서 띄운다. Orca Worker는 쓰지 않는다.
4. 작업이 끝나면 Coordinator는 commit하고 `구현` 보고를 남긴다. `git fetch` 후 `origin/master`에 rebase한다. 충돌하면 양쪽 변경과 요구사항을 확인한다. 두 변경을 함께 보존할 수 있으면 해결하고 rebase를 계속한다. 사람의 판단이 필요하면 rebase를 취소하고 `멈춤` 보고를 남긴다. rebase를 완료하면 `scripts/verify.sh`를 다시 실행한다. 통과하면 `테스트` 보고를 남기고, 구현 의도를 모르는 읽기 전용 subagent에게 독립 리뷰를 한 번 받는다. 재개한 뒤에도 이미 한 리뷰는 반복하지 않는다. subagent를 쓸 수 없거나 결과를 받지 못하면 이유를 기록하고 push로 진행한다. 리뷰 때문에 파일을 고치면 commit하고 전체 검증을 다시 통과해야 push한다([45-independent-review-before-push](../ADR/45-independent-review-before-push.md)). 전체 검증이 실패하면 push하지 않고 `멈춤` 보고를 남긴다. Issue가 모호해서 질문을 남기고 멈출 때도 같다. 재개 요청을 받으면 이전 멈춤 이유와 새 댓글을 확인한다. 멈춘 이유가 해소되었으면 그 단계부터 이어서 일한다. [rebase 충돌 판단 기준](../ADR/35-resolve-rebase-conflicts.md)
5. Coordinator는 작업 브랜치를 push하고 `master`를 향하는 PR을 만든다. PR 본문에는 변경 요약과 `Closes #N`을 넣는다. PR을 만들거나 push한 뒤 `gh pr checks`로 검사가 모두 끝나고 통과한 것을 확인한다. 2분 안에 검사가 등록되지 않으면 `Skipped: CI`를 기록한다. 이번 변경이 원인인 실패는 고쳐서 다시 확인하고, 그 밖의 실패는 `멈춤` 보고를 남긴다([68-check-pr-ci-before-final-review](../ADR/68-check-pr-ci-before-final-review.md)). 그다음 `최종 리뷰` 보고를 Issue 댓글로 쓰고 PR 본문에 그 댓글 링크를 더한다. 인수조건 결과와 그림은 `최종 리뷰`에만 쓴다([22-report-at-four-points](../ADR/22-report-at-four-points.md)). 보고의 요소와 순서는 공통 Coordinator 절차의 보고 절에 있다([24-split-reports-into-fixed-elements](../ADR/24-split-reports-into-fixed-elements.md)). PR을 만든 뒤 commit을 더하면 Coordinator가 push하고 검사를 다시 확인한 뒤 `최종 리뷰` 댓글을 고치고, 사람이 다시 봐야 할 변경이면 짧은 새 댓글도 남긴다. 이 머신의 WSL에는 Chrome이 없어서 archify의 `finalize`가 `browser-check`에서 멈춘다. `archify export-svg <type> <input.json> <output.svg> --theme light`는 브라우저 없이 SVG를 만든다(archify 3.3.5에서 확인).
6. 사람이 PR과 보고를 검토하고 `master`에 merge한다.

Orca Worker 기반 구조는 Issue #1, #2에서 동작을 확인한 뒤 [INTERNAL-global-pstack-and-minimal-agents-md](../ADR/INTERNAL-global-pstack-and-minimal-agents-md.md)로 대체했다.
