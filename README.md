<div align="center">

# orca-agent-harness

**GitHub Issue 하나를 Agent 세션 하나가 분석, 구현, 검증, 보고까지 끝내게 하는 작업 하네스**

[![version](https://img.shields.io/badge/version-1.0.0-blue)](VERSION)
[![license](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![agents](https://img.shields.io/badge/agents-Claude%20Code%20%7C%20Codex-8A2BE2)](#요구-사항)
[![orchestrator](https://img.shields.io/badge/orchestrator-Orca-orange)](#orca로-issue-dispatch)

</div>

---

## 무엇을 하나

- **Coordinator 스킬**은 현재 작업 위치에서 GitHub Issue를 읽고 구현, 검증, 댓글 보고와 PR 생성을 맡습니다.
- **pstack 선택 설치**: `scripts/setup.sh`는 pstack이 없을 때만 설치합니다. Claude Code와 Codex가 같은 사본을 씁니다.
- **문서 규칙과 검사**: `docs/index.md`, `docs/ADR/`, `docs/wiki/` 구조와 frontmatter 스키마. `scripts/check-docs.sh`가 규칙을 검사합니다.
- **Orca dispatch**: `scripts/dispatch-issue.sh <N>`이 열린 Issue #N을 맡을 Coordinator 세션과 Orca worktree를 만듭니다.

## 동작 방식

```mermaid
flowchart LR
    I["사람 또는 외부 자동화<br/>열린 GitHub Issue #N 전달"] --> D["dispatch-issue.sh N<br/>Orca worktree 생성"]
    I -->|스킬 이름과 번호| A["Agent 세션<br/>설치된 Coordinator 절차 읽기"]
    D -->|스킬 이름과 번호| A
    A --> R["요구사항 분석<br/>왜, 무엇을, 인수조건"]
    R --> W["관련 wiki 확인<br/>frontmatter paths"]
    W --> D42{pstack 지침을 읽을 수 있나?}
    D42 -->|예| PM[poteto-mode와 playbook]
    D42 -->|아니요| BF[Agent 기본 기능]
    PM --> P[작업 수행]
    BF --> P
    P -->|그때그때| C["계획, 구현, 테스트 보고<br/>Issue 댓글"]
    P --> F["rebase, 검증, 독립 리뷰<br/>push, PR, 검사 확인, 최종 리뷰"]
    F --> H["사람이 검토 후<br/>PR merge"]
```

## 요구 사항

| 도구 | 용도 | 확인한 버전 |
|---|---|---|
| [Claude Code](https://docs.claude.com/en/docs/claude-code) 또는 [Codex CLI](https://github.com/openai/codex) | Agent | 2.1.337, 0.174.0 |
| [GitHub CLI](https://cli.github.com/) (`gh auth login` 완료) | Issue 읽기, 댓글 보고, push와 PR | 2.4.0 |
| Orca | Issue마다 worktree와 세션 만들기 (선택) | 1.4.299 |
| [Node.js](https://nodejs.org/) (`npx`) | 스킬 설치와 갱신 | 24.14.1 (`skills` 1.11.0) |
| git, bash | 스크립트 | |
| jq | 기존 Claude Code marketplace에 pstack 추가, dispatch의 세션 값 상속, 검증 | |
| `realpath` (`-m`, `-s` 지원. GNU coreutils 방식) | 검증(`scripts/skill-test.sh`의 링크 검사) | |

## 빠른 시작

### 스킬 설치와 호출

[`skills` CLI](https://github.com/vercel-labs/skills)로 설치합니다. Node.js 22.20 이상(`npx`)과 이 비공개 저장소를 읽을 수 있는 GitHub 계정이 필요합니다. 먼저 `gh auth login`으로 로그인합니다. 스킬 설치와 안내 확인에는 Orca와 pstack이 필요 없습니다.

```sh
npx skills add ldc6721/orca-agent-harness -g -s orca-agent-harness -a codex claude-code -y
```

새 절차를 받으려면 갱신합니다. 실행 중인 Agent 세션은 다시 시작합니다.

```sh
npx skills update orca-agent-harness -g
```

- 설치와 갱신은 릴리스 태그가 아니라 기본 브랜치(`master`)의 최신 내용을 받습니다.
- `skills` CLI는 사용 통계를 전송합니다. 전송하지 않으려면 명령 앞에 `DISABLE_TELEMETRY=1`을 붙입니다.
- 예전 설치 스크립트로 설치했다면 위 설치 명령을 한 번 실행합니다. 기존 파일이 새 파일로 바뀌므로, 직접 고친 내용이 있으면 먼저 백업합니다. 그다음부터 갱신 명령을 씁니다.

설치 위치는 `~/.agents/skills/orca-agent-harness`입니다. Claude Code는 `~/.claude/skills/orca-agent-harness` 링크로 같은 파일을 읽습니다.

설치한 뒤 대상 저장소의 작업 위치에서 새 Agent 세션을 열고 Issue 번호를 전달합니다.

| Agent | 입력 |
|---|---|
| Codex | `$orca-agent-harness 42` |
| Claude Code | `/orca-agent-harness 42` |

두 Agent에서 일반 입력으로 “설치된 orca-agent-harness 스킬로 GitHub issue #42를 처리해”라고 요청할 수도 있습니다. 대상 저장소의 작업 지침과 전체 검증 명령을 함께 적용합니다. 사용 안내만 받으려면 Issue 번호 없이 스킬을 호출합니다.

Coordinator는 작업 브랜치에서 호출합니다. Coordinator는 처음 파일을 고치기 전에 현재 브랜치를 확인합니다.

- 작업 브랜치이면 질문 없이 진행합니다.
- 기본 브랜치이면 저장소 경로와 현재 브랜치를 알리고 기다립니다. 새 작업 브랜치를 만들지, 기존 작업 브랜치로 옮길지 사용자가 정하면 그 브랜치로 전환한 뒤 작업을 시작합니다. 기본 브랜치는 `origin`이 알려 주는 이름입니다. 그 이름을 확인할 수 없으면 `main`과 `master`를 기본 브랜치로 봅니다.
- detached HEAD이거나 현재 브랜치를 확인할 수 없으면 현재 상태를 알리고, 작업 브랜치를 확인할 때까지 파일을 고치지 않습니다.

Coordinator는 미커밋 변경을 그대로 둡니다. 브랜치 전환이 그 변경을 덮어쓸 수 있어 실패하면 오류를 알리고 멈춥니다.

dispatch가 시작한 Coordinator는 설치된 `SKILL.md`나 `references/coordinator.md`를 읽을 수 없거나 파일이 비어 있으면 이유를 알리고 구현과 PR 작업을 시작하기 전에 멈춥니다. 직접 호출하면 `SKILL.md`의 1단계가 `references/coordinator.md`에 대해 같은 지시를 합니다.

이 저장소에서 Orca로 세션을 시작하려면 `scripts/dispatch-issue.sh 42`에 번호를 전달합니다. dispatch는 설치된 스킬 이름과 Issue 번호를 새 세션에 전달합니다. [설치 경로와 대상 저장소 준비 방법](docs/wiki/INTERNAL-agents-md-porting.md)을 참고하세요.

### Orca CLI와 `orca-cli` 스킬 수동 설치 (선택)

Orca로 Issue를 dispatch하려면 [Orca 설치 안내](https://orca.dev/docs/install)를 따르고, Settings → General → Orca CLI에서 CLI를 등록합니다. Linux에서는 Orca 터미널을 열어 `orca` 명령을 사용합니다. [Orca CLI 안내](https://orca.dev/docs/cli/overview)를 참고하세요.

`orca-cli` 스킬은 다음 명령으로 직접 설치합니다. [Orca 스킬 설치 안내](https://orca.dev/docs/cli/skills)에서 설치 대상을 확인할 수 있습니다.

```sh
npx skills add https://github.com/stablyai/orca --skill orca-cli --global
```

### pstack 초기 설정 (선택)

pstack은 [cursor/plugins](https://github.com/cursor/plugins) 저장소의 `harness/pstack/claude-code` 경로에서 받습니다. pstack은 MIT 라이선스(Lauren Tan)를 따르며, 이 repo에는 들어 있지 않습니다.

초기 설정은 이 저장소를 clone한 뒤 `scripts/setup.sh`로 합니다.

```sh
git clone https://github.com/ldc6721/orca-agent-harness.git
cd orca-agent-harness
scripts/setup.sh
```

`scripts/setup.sh`는 검증한 업스트림 커밋을 고정해 `scripts/install-pstack.sh --if-missing`을 실행합니다. 기존 pstack을 발견하면 그대로 사용합니다. pstack이 없으면 그 커밋에서 설치합니다. 이 명령은 Orca 없이 실행할 수 있습니다.

기존 `agents-local` marketplace에 pstack을 추가하려면 `jq`가 필요합니다. 최초 설치 중 Claude Code 플러그인 등록에 실패하면 `scripts/setup.sh`를 다시 실행합니다. 기존 pstack 사본을 사용해 등록을 재시도합니다.

최신 pstack을 받으려면 수동 갱신 명령 `scripts/install-pstack.sh`를 실행합니다. 인수가 없으면 `main`을 받습니다. 브랜치나 태그 이름을 인수로 주면 그 ref를 받습니다. 갱신은 기존 `~/.agents/plugins/pstack/`을 새 사본으로 바꿉니다.

```sh
scripts/install-pstack.sh                  # main
scripts/install-pstack.sh <branch-or-tag>
```

설치를 진행하면 두 명령은 사용자 홈에 다음을 씁니다. `~/.agents/skills/<name>`에 링크가 이미 있으면 그대로 둡니다. Claude Code와 Codex가 같은 사본을 씁니다.

| 위치 | 내용 |
|---|---|
| `~/.agents/plugins/pstack/` | 업스트림 `harness/pstack/claude-code`의 수정하지 않은 사본 |
| `~/.agents/plugins/.claude-plugin/marketplace.json` | 로컬 marketplace `agents-local` |
| `~/.agents/plugins/UPSTREAM` | 받은 커밋과 버전 |
| `~/.agents/skills/<name>` | `../plugins/pstack/skills/<name>` 링크. Codex는 `~/.agents/skills`를 읽습니다. |
| Claude Code 플러그인 `pstack@agents-local` | user scope 등록. `claude` 명령이 없으면 건너뜁니다. |

새 Agent 세션에서 Coordinator를 호출하면 기존 pstack 지침을 찾습니다. pstack 지침을 읽을 수 없으면 Agent 기본 기능을 사용합니다. `npx skills update orca-agent-harness -g`는 Coordinator 스킬을 갱신합니다.

## 보고

Agent는 네 시점에 Issue 댓글로 짧게 보고하고, 작업을 멈추면 `멈춤` 보고를 씁니다. 보고마다 정해진 요소를 `###` 제목으로 나눠 쓰므로 필요한 부분만 찾아 읽을 수 있습니다.

| 보고 | 쓰는 때 | 요소(이 순서대로) |
|---|---|---|
| `계획` | 구현을 시작하기 전 | 해석한 점 / 바꿀 것 / 방법 / 검증 방법 |
| `구현` | 구현을 commit한 뒤 | 달라진 점 / 계획과 다른 점 |
| `테스트` | rebase 후 검증을 실행한 뒤 | 결과 / 실패하거나 건너뛴 것 |
| `최종 리뷰` | PR을 만들고 검사를 확인한 뒤 | 할 일 / 달라진 점 / 인수조건 / 남은 위험 |
| `멈춤` | 멈출 때 | 이유 / 선택지 / 추천 |

쓸 내용이 없는 요소는 뺍니다. 단, `최종 리뷰`의 `할 일`과 `인수조건`, `멈춤`의 모든 요소는 늘 씁니다. 흐름, 구조, 상태, schema가 바뀌면 `최종 리뷰`의 `달라진 점`에 그림을 넣습니다. PR을 만든 뒤 commit을 더하면 PR의 검사를 다시 확인하고 `최종 리뷰` 댓글을 고칩니다. PR 본문에는 요약, `최종 리뷰` 링크, `Closes #<N>`만 들어갑니다. 전체 지침과 예시는 [Coordinator 절차의 보고 절](skills/orca-agent-harness/references/coordinator.md#보고)에 있습니다.

## 문서 구조

```
docs/
├── index.md        전체 문서 인덱스
├── ADR/            결정 하나당 한 문서
│   └── README.md
└── wiki/           주제 하나당 한 문서
    └── README.md
```

- 파일 이름은 `<issue-key>-<subject>.md`입니다. 예: `42-auth-token-refresh.md`, `INTERNAL-use-redis.md`.
- wiki frontmatter: `title`, `issue`, `kind`, `paths`, `updated`, `sources` (필수), `related`, `tags` (선택).
- ADR frontmatter: `title`, `issue`, `date`, `supersedes`, `superseded_by` (필수), `related` (선택).
- `scripts/check-docs.sh [docs-dir]`가 이름, 필드, 목차 등록을 검사합니다.
- 이 저장소에서는 `scripts/docs-index.sh`가 frontmatter로 목차 표 세 개를 생성합니다. wiki frontmatter에 `summary`도 필요합니다. `scripts/verify.sh`가 목차가 최신인지 검사합니다.

## Orca로 Issue dispatch

```sh
scripts/dispatch-issue.sh 42 --dry-run   # 실행할 orca 명령만 출력
scripts/dispatch-issue.sh 42
```

dispatch는 다음을 확인한 뒤 `BASE_BRANCH`에서 worktree `issue-42`를 만듭니다. 브랜치 이름은 Orca가 정합니다(예: `ldc6721/issue-42`).

1. Issue가 OPEN 상태입니다.
2. 본문에 `## Problem`과 `## Acceptance Criteria`가 있습니다.
3. `AGENTS.md`, `CLAUDE.md`, `.harness/`, `.github/`, `scripts/`, `skills/` 아래 추적 파일이 `BASE_BRANCH`와 같습니다. 미커밋 수정도 비교하며, 다르면 dispatch를 거부합니다. 추적하지 않는 파일은 비교하지 않습니다.

`--dry-run`은 같은 검사를 실행하고 Orca 명령을 출력합니다.

dispatch는 새 대화에서 Coordinator를 시작합니다. Agent는 아래 순서로 정합니다.

1. 환경변수 `HARNESS_COORDINATOR_AGENT`의 값
2. dispatch를 실행한 Agent. 셸에 `CODEX_THREAD_ID`가 있으면 `codex`, `CLAUDECODE`가 있으면 `claude`
3. `.harness/config`의 `COORDINATOR_AGENT`. 일반 터미널처럼 둘 다 없거나, 한 Agent 안에서 다른 Agent를 실행해 둘 다 있을 때 씁니다.

Agent를 직접 지정하려면 환경변수를 붙입니다. `--dry-run`이 출력하는 `--agent` 값으로 미리 확인할 수 있습니다.

```sh
HARNESS_COORDINATOR_AGENT=codex scripts/dispatch-issue.sh 42 --dry-run
HARNESS_COORDINATOR_AGENT=codex scripts/dispatch-issue.sh 42
```

### 모델과 effort

요청 Agent와 최종 Coordinator가 같은 종류이면, dispatch는 현재 세션에서 확인한 모델과 effort를 각각 `--model`, `--effort`로 전달합니다.

| 요청 Agent | 현재 세션에서 확인하는 방법 | dispatch가 읽는 기록 |
|---|---|---|
| Codex | 세션에서 `/status`를 실행합니다. | `CODEX_THREAD_ID`와 일치하는 `$CODEX_HOME/sessions/` 아래 rollout의 마지막 `turn_context`에서 `model`과 `effort`를 읽습니다. `CODEX_HOME`의 기본 경로는 `~/.codex`입니다. |
| Claude Code | 세션에서 `/model`을 열어 현재 모델을 확인하고 `/effort status`로 effort를 확인합니다. | `CLAUDE_CODE_SESSION_ID`와 일치하는 `$CLAUDE_CONFIG_DIR/projects/` 아래 transcript의 마지막 본 대화 모델 응답에서 모델과 `effort`를 읽습니다. `CLAUDE_CONFIG_DIR`의 기본 경로는 `~/.claude`입니다. |

상속에는 `jq`와 읽을 수 있는 로컬 세션 기록이 필요합니다. 기록을 저장하지 않는 세션, 세션 ID나 필드를 제공하지 않는 버전, 변경한 값이 아직 기록되지 않은 경우에는 기록에서 확인할 수 있는 값만 상속합니다. Claude Code의 effort는 마지막 본 대화 응답에 기록된 값이므로 응답 단위로 적용한 effort가 반영될 수 있습니다. [Codex turn context](https://github.com/openai/codex/blob/main/codex-rs/core/src/session/step_context.rs) · [Claude Code 세션 환경변수](https://code.claude.com/docs/en/env-vars) · [Claude Code 모델과 effort](https://code.claude.com/docs/en/model-config)

`HARNESS_COORDINATOR_MODEL`과 `HARNESS_COORDINATOR_EFFORT`에 지정한 값이 해당 항목에서 우선합니다. 빈 값은 미지정으로 처리합니다. Agent 종류가 다르거나 요청 Agent를 식별할 수 없으면 명시한 값만 전달합니다. 그 외에도 확인할 수 없는 항목은 옵션에서 빠지고 Orca가 대상 Agent의 기본 설정을 사용합니다. CLI 설정 파일의 기본값은 읽지 않습니다.

```sh
HARNESS_COORDINATOR_AGENT=codex HARNESS_COORDINATOR_MODEL=gpt-6.2-sol \
  HARNESS_COORDINATOR_EFFORT=high scripts/dispatch-issue.sh 42 --dry-run

# Codex에서 Claude Code를 선택하고 effort만 지정
HARNESS_COORDINATOR_AGENT=claude HARNESS_COORDINATOR_EFFORT=high \
  scripts/dispatch-issue.sh 42
```

설정은 `.harness/config`에 있습니다.

| 키 | 값 | 뜻 |
|---|---|---|
| `BASE_BRANCH` | `master` | worktree를 만들 브랜치 |
| `SETUP` | `skip` (`run`, `inherit`도 가능) | Orca repo setup 스크립트 실행 여부 |
| `COORDINATOR_AGENT` | `claude` (`codex`도 가능) | dispatch를 실행한 Agent를 알 수 없을 때 시작할 Agent |

## 브랜치와 릴리스

```mermaid
%%{init: {'gitGraph': {'mainBranchName': 'master'}}}%%
gitGraph
    commit id: "..."
    branch issue-42
    checkout issue-42
    commit id: "fix"
    checkout master
    merge issue-42 id: "PR #43"
    commit id: "bump VERSION" tag: "v1.0.0"
```

| 브랜치 | 역할 | 변경 방법 |
|---|---|---|
| `master` | 기본 브랜치 | 작업 브랜치의 PR merge |
| `<작업 브랜치>` | Issue 하나 | `master`에서 만들기 |

- `master`는 GitHub ruleset "master 보호"로 보호합니다. 직접 push, force push, 브랜치 삭제가 막히고, PR merge에는 CI `verify` 통과가 필요합니다. 필요한 승인 수는 0명이며 우회 허용은 없습니다.
- 릴리스는 `VERSION`을 올린 commit에 `v<VERSION>` 태그를 붙여 표시합니다.

## Repo 구성

```
.
├── AGENTS.md                    이 repo의 작업 지침
├── CLAUDE.md                    @AGENTS.md
├── VERSION                      현재 버전
├── skills/orca-agent-harness/   사용자 홈에 설치하는 폴더
│   ├── SKILL.md                 스킬 진입점
│   ├── references/coordinator.md  공통 Coordinator 절차
│   └── templates/
│       ├── AGENTS.md            프로젝트 자체 지침 예시
│       └── ISSUE-WRITING.md     공통 Issue 작성 규칙
├── .github/
│   ├── ISSUE-WRITING.md         이 repo의 Issue 작성 규칙 (스킬의 templates/ISSUE-WRITING.md와 같다)
│   ├── ISSUE_TEMPLATE/          Issue 형식
│   └── workflows/verify.yml     PR과 master push에서 scripts/verify.sh 실행
├── .harness/config              dispatch 설정
├── scripts/
│   ├── install-pstack.sh        pstack 전역 설치
│   ├── setup.sh                 pstack 최초 설치
│   ├── setup-test.sh            setup.sh와 install-pstack.sh 회귀 검사
│   ├── dispatch-issue.sh        Issue → Orca worktree + 세션
│   ├── dispatch-issue-test.sh   dispatch-issue.sh 회귀 검사
│   ├── verify.sh                검증 명령 (harness-check 포함)
│   ├── harness-check.sh         하네스 일관성 검사
│   ├── pstack-test.sh           harness-check.sh의 pstack 설치 검사 회귀 검사
│   ├── skill-test.sh            스킬 폴더의 링크와 내용 검사
│   ├── check-docs.sh            문서 규칙 검사
│   ├── docs-index.sh            문서 목차 생성과 검사
│   ├── docs-index-test.sh       docs-index.sh 회귀 검사
│   ├── check-issues.sh          Issue 본문 형식 검사
│   ├── check-issues-test.sh     check-issues.sh 회귀 검사
│   └── harness-config.sh        설정 읽기
└── docs/                        ADR과 wiki
```

## 검증

```sh
scripts/verify.sh
```

`scripts/verify.sh`는 다음 검사를 차례로 실행합니다. 하나라도 실패하면 0이 아닌 상태로 끝납니다.

- `scripts/skill-test.sh`
- `scripts/harness-check.sh` (`scripts/check-docs.sh` 포함)
- `scripts/pstack-test.sh`
- `scripts/setup-test.sh`
- `scripts/check-issues-test.sh`
- `scripts/dispatch-issue-test.sh`
- `scripts/docs-index-test.sh`
- `scripts/docs-index.sh --check`

GitHub Actions(`.github/workflows/verify.yml`)도 같은 `scripts/verify.sh`를 실행합니다. `master`를 향하는 PR과 `master` push마다 실행합니다. CI에서는 ShellCheck가 필수입니다. `shellcheck`가 없으면 `scripts/harness-check.sh`가 실패합니다. 로컬에서는 `shellcheck`가 없으면 `skip shellcheck (not installed)`를 출력하고 건너뜁니다.

## 라이선스

[MIT](LICENSE)
