<div align="center">

# orca-agent-harness

**GitHub Issue 하나를 Agent 세션 하나가 분석, 구현, 검증, 보고까지 끝내게 하는 작업 하네스**

[![version](https://img.shields.io/badge/version-0.1.0-blue)](VERSION)
[![license](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![agents](https://img.shields.io/badge/agents-Claude%20Code%20%7C%20Codex-8A2BE2)](#요구-사항)
[![orchestrator](https://img.shields.io/badge/orchestrator-Orca-orange)](#orca로-issue-dispatch)

</div>

---

## 무엇을 하나

- **범용 `AGENTS.md` template**: 아무 repo에나 넣으면 Agent가 같은 방식으로 일합니다. GitHub Issue에서 요구사항을 뽑고, 계획, 구현, 테스트, 최종 리뷰 때마다 짧은 보고를 Issue 댓글로 남깁니다.
- **[pstack](https://github.com/cursor/plugins/tree/main/pstack) 선택 설치**: `scripts/install-pstack.sh` 한 번으로 Claude Code와 Codex가 같은 pstack 사본을 씁니다. repo에는 pstack을 넣지 않습니다.
- **문서 규칙과 검사**: `docs/index.md`, `docs/ADR/`, `docs/wiki/` 구조와 frontmatter 스키마. `scripts/check-docs.sh`가 규칙을 검사합니다.
- **Orca dispatch**: `scripts/dispatch-issue.sh <N>`이 열린 Issue #N을 맡을 Coordinator 세션과 Orca worktree를 만듭니다.

## 동작 방식

```mermaid
flowchart LR
    I["사람 또는 외부 자동화<br/>열린 GitHub Issue #N 전달"] --> D["dispatch-issue.sh N<br/>Orca worktree 생성"]
    I -->|직접 전달| A["Agent 세션<br/>AGENTS.md 로드"]
    D --> A
    A --> R["요구사항 분석<br/>왜, 무엇을, 인수조건"]
    R --> W["관련 wiki 확인<br/>frontmatter paths"]
    W --> D42{pstack 지침을 읽을 수 있나?}
    D42 -->|예| PM[poteto-mode와 playbook]
    D42 -->|아니요| BF[Agent 기본 기능]
    PM --> P[작업 수행]
    BF --> P
    P -->|그때그때| C["계획, 구현, 테스트 보고<br/>Issue 댓글"]
    P --> F["rebase, 검증, push<br/>PR과 최종 리뷰"]
    F --> H["사람이 검토 후<br/>PR merge"]
```

## 요구 사항

| 도구 | 용도 | 확인한 버전 |
|---|---|---|
| [Claude Code](https://docs.claude.com/en/docs/claude-code) 또는 [Codex CLI](https://github.com/openai/codex) | Agent | 2.1.337, 0.174.0 |
| [GitHub CLI](https://cli.github.com/) (`gh auth login` 완료) | Issue 읽기, 댓글 보고, push와 PR | 2.4.0 |
| Orca | Issue마다 worktree와 세션 만들기 (선택) | 1.4.299 |
| git, bash | 스크립트 | |
| jq | dispatch의 세션 값 상속, dispatch 테스트 | |

## 빠른 시작

### 스킬 설치와 호출

저장소 읽기 권한이 있는 계정으로 GitHub CLI에 로그인합니다(`gh auth login`). Bash, tar, 심볼릭 링크를 지원하는 파일시스템과 Codex 또는 Claude Code가 필요합니다. 스킬 설치와 안내 확인에는 Orca와 pstack이 필요 없습니다.

Bash에서 다음 명령을 한 번 실행합니다. 임시 디렉터리에 받은 `master`의 설치 스크립트가 사용자 홈에 스킬과 두 템플릿을 설치합니다.

```bash
(
  set -euo pipefail
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  gh api repos/ldc6721/orca-agent-harness/tarball/master |
    tar -xz -C "$tmp" --strip-components=1
  bash "$tmp/scripts/install-skill.sh"
)
```

`설치 완료`가 표시되면 다른 프로젝트에서 새 세션을 열고 입력합니다.

| 에이전트 | 입력 |
|---|---|
| Codex | `$orca-agent-harness 사용법을 알려줘` |
| Claude Code | `/orca-agent-harness` |

두 에이전트 모두 `AGENTS.md`와 `ISSUE-WRITING.md`의 위치와 용도를 안내합니다. 설치와 안내 호출은 프로젝트 파일을 바꾸지 않습니다.

설치 위치는 `~/.agents/skills/orca-agent-harness`입니다. Claude Code는 `~/.claude/skills/orca-agent-harness` 링크로 같은 파일을 읽습니다. 두 경로 중 하나라도 이미 있으면 설치를 중단합니다.

### 프로젝트에 작업 규칙 적용하기

Codex와 Claude Code는 세션의 스킬 목록과 기본 설치 경로에서 pstack 지침을 자동으로 찾습니다. 설치하지 않았다면 2단계부터 진행하세요. Agent는 기본 기능으로 같은 보고와 전체 검증, PR 절차를 따릅니다. 지침을 읽지 못하면 원인을 알리고 기본 기능으로 계속합니다.

#### 1. 머신에 pstack 설치 (선택)

Agent가 자동으로 설치하거나 갱신하지 않습니다. pstack을 쓰려면 머신마다 한 번 실행합니다. 다시 실행하면 최신 pstack으로 갱신합니다.

```sh
git clone https://github.com/ldc6721/orca-agent-harness.git
cd orca-agent-harness
scripts/install-pstack.sh
```

| 결과 | 위치 |
|---|---|
| pstack 원본 사본 | `~/.agents/plugins/pstack/` |
| Codex 전역 스킬 | `~/.agents/skills/<name>` (symlink) |
| Claude Code 플러그인 | `pstack@agents-local` (user scope) |

#### 2. 다른 repo에 지침 넣기

이 저장소를 clone한 폴더나 설치한 스킬 폴더에서 실행합니다.

```sh
cp templates/AGENTS.md /path/to/your-repo/AGENTS.md
mkdir -p /path/to/your-repo/.github
cp templates/ISSUE-WRITING.md /path/to/your-repo/.github/ISSUE-WRITING.md
echo '@AGENTS.md' >> /path/to/your-repo/CLAUDE.md   # Claude Code를 쓸 때
```

`AGENTS.md` 상단에 대상 프로젝트의 이름, 소개, 검증 명령과 수정 제한을 씁니다. `AGENTS.md`의 `harness:begin`부터 `harness:end`까지의 블록과 `.github/ISSUE-WRITING.md`는 고치지 않습니다. 자세한 절차는 [새 repo에 Agent 지침 적용하기](docs/wiki/INTERNAL-agents-md-porting.md)에 있습니다.

#### 3. Issue를 Agent에게 맡기기

[Issue 작성 규칙](.github/ISSUE-WRITING.md)에 따라 Issue를 씁니다. 사람이나 외부 자동화가 작업을 시작할 때 열린 Issue 번호를 Agent에게 전달합니다. 대상 저장소에서 Agent 세션을 열고 다음과 같이 요청합니다.

```text
GitHub issue #42를 AGENTS.md에 따라 처리해.
```

orca-agent-harness 개발 저장소에서 Orca로 세션을 시작하려면 `scripts/dispatch-issue.sh 42`에 번호를 전달합니다. Agent는 Issue 분석, 구현, 검증, 댓글 보고와 PR 생성을 맡습니다. 사람이나 외부 자동화가 작업 일정과 GitHub Project 보드를 관리합니다.

## 보고

Agent는 네 시점에 Issue 댓글로 짧게 보고하고, 작업을 멈추면 `멈춤` 보고를 씁니다. 보고마다 정해진 요소를 `###` 제목으로 나눠 쓰므로 필요한 부분만 찾아 읽을 수 있습니다.

| 보고 | 쓰는 때 | 요소(이 순서대로) |
|---|---|---|
| `계획` | 구현을 시작하기 전 | 해석한 점 / 바꿀 것 / 방법 / 검증 방법 |
| `구현` | 구현을 commit한 뒤 | 달라진 점 / 계획과 다른 점 |
| `테스트` | rebase 후 검증을 실행한 뒤 | 결과 / 실패하거나 건너뛴 것 |
| `최종 리뷰` | PR을 만든 뒤 | 할 일 / 달라진 점 / 인수조건 / 남은 위험 |
| `멈춤` | 멈출 때 | 이유 / 선택지 / 추천 |

쓸 내용이 없는 요소는 뺍니다. 단, `최종 리뷰`의 `할 일`과 `인수조건`, `멈춤`의 모든 요소는 늘 씁니다. 흐름, 구조, 상태, schema가 바뀌면 `최종 리뷰`의 `달라진 점`에 그림을 넣습니다. PR을 만든 뒤 commit을 더하면 `최종 리뷰` 댓글을 고칩니다. PR 본문에는 요약, `최종 리뷰` 링크, `Closes #<N>`만 들어갑니다. 전체 지침과 예시는 [templates/AGENTS.md](templates/AGENTS.md)의 "보고" 절에 있습니다.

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

## Orca로 Issue dispatch

```sh
scripts/dispatch-issue.sh 42 --dry-run   # 실행할 orca 명령만 출력
scripts/dispatch-issue.sh 42
```

dispatch는 다음을 확인한 뒤 `BASE_BRANCH`에서 worktree `issue-42`를 만듭니다. 브랜치 이름은 Orca가 정합니다(예: `ldc6721/issue-42`).

1. Issue가 OPEN 상태입니다.
2. 본문에 `## Problem`과 `## Acceptance Criteria`가 있습니다.
3. 하네스 파일이 `BASE_BRANCH`에 commit되어 있습니다.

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
    commit id: "bump VERSION" tag: "v0.2.0"
```

| 브랜치 | 역할 | 변경 방법 |
|---|---|---|
| `master` | 기본 브랜치 | 작업 브랜치의 PR merge |
| `<작업 브랜치>` | Issue 하나 | `master`에서 만들기 |

- `master`에 직접 commit하지 않습니다. 이 repo는 private 무료 계정이라 GitHub 브랜치 보호를 쓸 수 없으므로, 지금은 이 규칙을 약속으로만 지킵니다.
- 릴리스는 `VERSION`을 올린 commit에 `v<VERSION>` 태그를 붙여 표시합니다.

## Repo 구성

```
.
├── AGENTS.md                    이 repo의 Agent 지침 (orca-agent-harness 절 + 범용 블록)
├── CLAUDE.md                    @AGENTS.md
├── VERSION                      현재 버전
├── templates/
│   ├── AGENTS.md                다른 repo의 AGENTS.md로 복사하는 범용 지침
│   └── ISSUE-WRITING.md         다른 repo의 .github/ISSUE-WRITING.md로 복사하는 Issue 작성 규칙
├── .github/
│   ├── ISSUE-WRITING.md         이 repo의 Issue 작성 규칙 (templates/ISSUE-WRITING.md와 같다)
│   └── ISSUE_TEMPLATE/          Issue 형식
├── .harness/config              dispatch 설정
├── scripts/
│   ├── install-pstack.sh        pstack 전역 설치
│   ├── dispatch-issue.sh        Issue → Orca worktree + 세션
│   ├── verify.sh                검증 명령 (harness-check 포함)
│   ├── harness-check.sh         하네스 일관성 검사
│   ├── check-docs.sh            문서 규칙 검사
│   ├── check-issues.sh          Issue 본문 형식 검사
│   ├── check-issues-test.sh     check-issues.sh 회귀 검사
│   └── harness-config.sh        설정 읽기
└── docs/                        ADR과 wiki
```

## 검증

```sh
scripts/verify.sh
```

## 라이선스

[MIT](LICENSE). pstack은 [cursor/plugins](https://github.com/cursor/plugins)의 MIT 라이선스(Lauren Tan)를 따르며, 이 repo에는 들어 있지 않습니다.
