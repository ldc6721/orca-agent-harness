# orca-agent-harness

Orca 기반 Agent 개발 환경을 만들고 시험하는 repo다. 다른 repo에는 두 파일만 복사한다. `templates/AGENTS.md`는 `AGENTS.md`로, `templates/ISSUE-WRITING.md`는 `.github/ISSUE-WRITING.md`로 간다(`docs/wiki/INTERNAL-agents-md-porting.md`). 검증 명령: `scripts/verify.sh`

## orca-agent-harness 개발 환경

아래 Agent 지침에 더하는 것만 적는다.

- `scripts/dispatch-issue.sh <N>`이 GitHub Issue #N마다 Orca worktree와 Coordinator 세션 하나를 만든다. Project Status가 `Ready`인 Issue만 dispatch하고, worktree를 만든 뒤 Status를 `In progress`로 바꾼다. 설정은 `.harness/config`(`scripts/harness-config.sh <KEY>`)에 있다. 끝나면 `orca worktree set --worktree current --comment "issue #N: <status>"`로 상태를 남긴다.
- Issue는 `.github/ISSUE_TEMPLATE/task.md` 형식(Problem, Acceptance Criteria, Constraints)으로 쓴다. dispatch가 이 형식을 검사한다.
- GitHub Project: `https://github.com/users/ldc6721/projects/3`(`.harness/config`의 `PROJECT_URL`). 새 Issue는 이 Project에 넣는다(`.github/ISSUE-WRITING.md`).
- Status는 `scripts/issue-status.sh <N>`으로 읽고 `scripts/issue-status.sh <N> <Status>`로 바꾼다. 예: `scripts/issue-status.sh <N> "In review"`. Coordinator는 `gh api graphql` 명령 대신 이 스크립트를 쓴다.
- Issue가 요구하지 않으면 `.harness/`, `.github/`, `scripts/`, `templates/`, 아래 harness 블록을 고치지 않는다.
- pstack 전역 설치와 갱신은 `scripts/install-pstack.sh`로 한다.
- 브랜치: `master`가 기본 브랜치다. 작업 브랜치는 `master`에서 만들고 PR로 merge한다. 릴리스는 `master`의 commit에 `v<VERSION>` 태그로 표시한다. 현재 버전은 `VERSION`에 있다.

<!-- harness:begin -->
## Agent 지침

### 작업 흐름

1. GitHub Issue를 읽는다: `gh issue view <N> --comments`. 이 명령이 실패하면 `gh issue view <N> --json title,body,comments`를 쓴다(아래 gh 절). 본문과 댓글에서 왜(문제와 목적), 무엇을(범위), 인수조건을 뽑는다. 인수조건이 없으면 검증할 수 있는 초안을 쓰고 `계획` 보고에 넣는다(아래 보고 절). 판단할 수 없을 만큼 모호하면 추측하지 않는다. 질문을 Issue 댓글로 남기고 멈춘다(아래 멈출 때와 다시 시작할 때 절).
2. Issue의 GitHub Project Status를 확인한다. Status가 `Ready`인 Issue만 시작한다. dispatch가 시작하면서 `In progress`로 바꾼 Issue도 시작한다. 시작할 때 Status가 `In progress`가 아니면 `In progress`로 바꾼다. 다른 Status이면 시작하지 않는다. 그 이유를 Issue 댓글로 남기고 멈춘다. 이때는 Status를 바꾸지 않는다. Status를 읽고 바꾸는 명령은 `.github/ISSUE-WRITING.md`의 `## GitHub Project` 절에 있다.
3. 코드 작업 전에 관련 wiki를 확인한다. 바꿀 파일 경로와 `docs/wiki/*.md` frontmatter의 `paths`를 맞춰 보고, `docs/index.md`도 본다.
4. pstack으로 작업한다(아래 pstack 절). 작업하면서 `계획`, `구현`, `테스트` 보고를 그때그때 Issue 댓글로 남긴다(아래 보고 절).
5. 끝나면 PR을 만들고 Status를 `In review`로 바꾼다(아래 PR과 Status 절).
6. `최종 리뷰` 보고를 Issue 댓글로 남기고 PR 본문에 그 댓글 링크를 더한다(아래 보고 절, PR과 Status 절).

Issue 없이 시작한 작업은 키를 `INTERNAL`로 하고, 보고는 응답에 쓴다. Status 단계는 건너뛴다. 댓글은 `gh issue comment <N> --body-file <file>`로 남긴다.

### 멈출 때와 다시 시작할 때

- Coordinator가 멈추면 `멈춤` 보고를 Issue 댓글로 남긴다(아래 보고 절). 그다음 Status가 `In progress`이면 `Blocked`로 바꾼다. 아래 경우가 모두 여기에 든다.
  - Issue가 모호해서 질문을 남기고 멈출 때(작업 흐름 1단계)
  - rebase 충돌이나 검증 실패로 멈출 때(PR과 Status 4단계)
  - 사람의 결정이 필요해서 멈출 때
- Status가 `In progress`가 아니면 멈출 때 Status를 바꾸지 않는다. 작업 흐름 2단계에서 시작하지 않을 때, 1단계에서 질문을 남겼는데 Status가 `Backlog`, `In review`, `Done` 등일 때가 여기에 든다. Coordinator가 그 Issue를 맡지 않았거나 이미 끝냈기 때문이다.
- Coordinator는 `Blocked`를 다른 Status로 바꾸지 않는다. 사람이 답을 Issue 댓글로 남기고 Status를 `In progress`로 되돌린다.
- 다시 시작할 때 Coordinator는 Status가 `In progress`인지 확인한다. `In progress`가 아니면 이어서 일하지 않고 Status도 바꾸지 않는다. `In progress`이면 멈춘 뒤 달린 새 댓글을 읽고 멈춘 단계부터 이어서 일한다.

### pstack

pstack이 전역에 설치되어 있다. 위치는 `~/.agents/plugins/pstack`이고, 아래에서 `<pstack>`이라고 쓴다. 사소하지 않은 작업은 `<pstack>/skills/poteto-mode/SKILL.md`를 읽고 따른다. 단계가 다른 pstack 스킬을 요구하면 `<pstack>/skills/<name>/SKILL.md`를 읽는다.

- Claude Code: 먼저 `<pstack>/docs/harness/claude-code.md`를 읽고 그 표대로 Cursor 이름을 바꾼다.
- Codex: 어댑터가 없다. Cursor 전용 도구가 필요한 단계는 같은 일을 하는 Codex 기능으로 한다. 그런 기능이 없으면 `Skipped: <step>. <reason>.` 한 줄을 남기고 넘어간다.
- 다른 Agent 세션이나 새 worktree를 만들지 않는다. 지금 세션과 지금 worktree에서 끝낸다. 파일을 바꾸는 subagent는 한 번에 하나만 돌린다.

### 규칙

- 작업은 기본 브랜치에서 만든 작업 브랜치에서 한다. 기본 브랜치에 직접 commit하거나 merge하지 않는다. 기본 브랜치에 push하지 않는다. force push하지 않는다. merge는 사람이 PR로 한다.
- PR 제목, PR 본문, Issue 댓글(보고, 질문, 멈춘 이유 포함)은 한국어로 쓴다. 코드, 경로, 명령, 로그, 인용 원문은 그대로 둔다. commit 메시지는 이 규칙에 들지 않는다.
- CI 단계는 `Skipped: <step>. <reason>.` 한 줄로 넘긴다.
- 완료 전에 이 repo의 검증 명령을 실행한다. 검사를 지우거나 약하게 바꿔서 통과시키지 않는다.
- Issue를 쓰거나 고치기 전에 `.github/ISSUE-WRITING.md`를 읽고 따른다.
- 범위 밖 작업을 찾으면 Issue를 직접 만들지 않는다. `.github/ISSUE-WRITING.md` 형식으로 Issue 초안을 써서 `최종 리뷰` 보고에 넣는다.

### PR과 Status

작업이 끝나면 아래 순서로 PR을 만든다. `<base>`는 기본 브랜치다.

1. 작업을 지금 브랜치에 commit하고 `구현` 보고를 남긴다.
2. `git fetch origin` 후 `git rebase origin/<base>`로 부모 브랜치에 rebase한다. merge commit을 만들지 않는다.
3. rebase 후 검증 명령을 다시 실행한다. 통과하면 `테스트` 보고를 남긴다.
4. rebase가 충돌하거나 rebase 후 검증이 실패하면 push하지 않는다. 충돌이면 `git rebase --abort`로 되돌린다. `멈춤` 보고를 남기고 멈춘다(위 멈출 때와 다시 시작할 때 절).
5. 작업 브랜치를 push한다: `git push -u origin HEAD`.
6. 기본 브랜치를 향하는 PR을 만든다: `gh pr create --base <base> --title <제목> --body-file <file>`. PR 제목과 본문은 한국어로 쓴다. commit 제목이 영어이면 그대로 PR 제목으로 쓰지 않고 한국어로 다시 쓴다. PR 본문에는 변경 요약, `최종 리뷰` 댓글 링크, `Closes #<N>`만 넣는다. 링크는 9단계에서 더한다.
7. PR을 만들면 Issue의 Status를 `In review`로 바꾼다.
8. `최종 리뷰` 보고를 Issue 댓글로 남긴다(아래 보고 절). `gh issue comment`가 댓글 URL을 출력한다.
9. PR 본문에 그 URL을 더한다: `gh pr edit <PR 번호> --body-file <file>`.

- merge는 사람이 한다. 기본 브랜치에 push하지 않는다. force push하지 않는다.
- 한 번 push한 브랜치는 다시 rebase하지 않는다. 고칠 것이 생기면 commit을 더해 push한다.

### gh 2.4.0

gh 2.4.0에서 아래 명령은 Projects (classic) GraphQL 오류(`projectCards`)로 실패한다. 대신 쓸 명령을 쓴다. 다른 `gh issue`, `gh pr` 명령이 같은 오류로 실패하면 `--json`을 붙이거나 `gh api`를 쓴다.

| 실패하는 명령 | 대신 쓸 명령 |
|---|---|
| `gh issue view <N> --comments` | `gh issue view <N> --json title,body,comments` |
| `gh pr view <N>` | `gh pr view <N> --json url,state,body` |
| `gh pr edit <N> --body-file <file>` | `gh api -X PATCH repos/<owner>/<repo>/pulls/<N> -F body=@<file>` |
| `gh project ...` (명령이 없다) | `gh api graphql` (`.github/ISSUE-WRITING.md`의 `## GitHub Project`) |

### 보고

보고는 사람이 읽는다. 작업을 보지 않은 사람이 1분 안에 무엇이 달라졌고 무엇을 결정해야 하는지 알 수 있게 쓴다. 아래 네 시점에 Issue 댓글을 하나씩 쓴다. 그 시점이 되면 바로 쓴다. 끝에 몰아서 쓰지 않는다.

| 보고 | 쓰는 때 | 큰 틀 |
|---|---|---|
| `계획` | 구현을 시작하기 전 | 무엇을 어떻게 바꿀지 |
| `구현` | 구현을 commit한 뒤 | 무엇이 달라졌는지, 계획과 달라진 점 |
| `테스트` | rebase 후 검증을 실행한 뒤 | 결과, 실패하거나 건너뛴 검증 |
| `최종 리뷰` | PR을 만든 뒤 | 인수조건 결과, 남은 위험, 사람이 할 일 |

- 멈추면 그 시점에 `멈춤` 보고를 쓴다. 이유, 선택지, 추천안을 넣는다.
- 방향이 바뀌면 `계획` 보고를 다시 쓴다.
- playbook 단계마다 보고하지 않는다.

제목은 `## [#<N>] <계획 | 구현 | 테스트 | 최종 리뷰 | 멈춤>: <결론 한 줄>`로 고정한다. 본문의 절 이름, 순서, 개수는 작업에 맞게 정한다. 쓸 내용이 없는 절은 만들지 않는다.

- `계획`, `구현`, `테스트`는 큰 틀만 몇 문장으로 쓴다.
- `최종 리뷰`의 첫 문단에는 결과와 사람이 할 일을 쓴다. 할 일이 없으면 없다고 쓴다. 맨 끝의 `<details>`에는 commit, 검증 명령과 결과, pstack 기록(playbook, 읽은 스킬, 건너뛴 단계)을 넣는다.
- 내용에 맞는 형태를 고른다. 예: 흐름이나 구조 변경은 그림, 동작 변경은 전후 비교, 선택지는 표, 작은 수정은 두세 문장.
- 뻔한 사실, 과정 설명, 이미 쓴 내용은 뺀다.

아래 내용은 `최종 리뷰`에서 빼지 않는다. 앞 보고에 썼어도 결론은 다시 쓴다.

- 충족하지 못했거나 사람이 확인해야 하는 인수조건. 모두 충족했으면 한 줄로 쓴다. 인수조건별 증거는 `<details>`에 넣는다.
- 검증 실패, 건너뛴 검증, 남은 위험, 열린 질문. 범위 밖 작업의 Issue 초안도 여기에 든다.

그림은 흐름, 구조, 상태, schema가 바뀐 작업의 `최종 리뷰`에만 넣는다. PR 본문에는 넣지 않는다.

- `archify` 스킬이 있고 `gh issue comment --help`에 `--attach`가 있으면 SVG를 만들어 첨부한다. 본문에 `![<그림 설명>](./<file>.svg)`를 쓰고 `gh issue comment <N> --body-file <file> --attach ./<file>.svg`를 실행한다.
- 둘 중 하나라도 없거나 첨부가 실패하면 Mermaid를 쓴다.
- `최종 리뷰` 뒤에 그림의 내용이 바뀌면 그림도 갱신한다.

`구현` 보고 예시:

```markdown
## [#42] 구현: 두 번째 요청이 첫 번째 토큰 갱신을 기다린다

요청 두 개가 같은 refresh token을 쓰면 두 번째 요청이 401로 실패했다. 이제 두 번째 요청은 첫 번째 갱신의 결과를 받는다. 계획대로 `src/auth/refresh.ts`만 고쳤다.
```

### 문서

```
docs/
├── index.md        전체 문서 인덱스
├── ADR/
│   ├── README.md   ADR 목차
│   └── *.md        결정 하나당 한 문서
└── wiki/
    ├── README.md   wiki 목차
    └── *.md        주제 하나당 한 문서
```

- 코드 작업 전 관련 wiki 문서를 먼저 확인한다.
- 새로운 규칙, 패턴, 아키텍처를 파악했을 때 wiki에 문서화한다. 기술적 결정과 그 이유는 ADR에 쓴다.
- 새 문서를 추가하면 `docs/index.md`와 그 폴더의 `README.md` 목차를 함께 갱신한다.
- 파일 이름은 `<issue-key>-<subject>.md`다. 키는 Issue 번호(`123`) 또는 `INTERNAL`처럼 대문자로 쓰고, subject는 소문자와 하이픈(kebab-case)으로 쓴다.
- 확인한 사실과 검증하지 않은 가설을 구분하고, `sources`에 근거를 적는다. Git 이력이나 보고에 이미 있는 내용은 다시 쓰지 않는다.

wiki frontmatter (모두 필수, `related`와 `tags`만 선택):

```yaml
---
title: 인증 토큰 갱신 흐름
issue: "123"                # 파일 이름의 키와 같다. "123" | "INTERNAL"
kind: architecture          # architecture | rule | pattern | guide
paths: [src/auth/**]        # 이 문서가 설명하는 코드 경로(glob)
updated: 2026-12-09         # 내용을 마지막으로 확인한 날
sources: ["#123", a1b2c3d]  # issue, PR, commit
related: [INTERNAL-use-redis]
tags: [auth]
---
```

ADR frontmatter (모두 필수, `related`만 선택). 본문은 Context, Decision, Consequences 세 절이다:

```yaml
---
title: 토큰 저장소로 Redis 사용
issue: "123"
date: 2026-12-09
supersedes: []              # 이 ADR이 대체한 ADR 파일 이름
superseded_by: null         # 이 ADR을 대체한 ADR 파일 이름
related: [123-auth-token-refresh]
---
```
<!-- harness:end -->
