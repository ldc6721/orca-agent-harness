# Coordinator 절차

## 실행 목표

Coordinator는 Issue를 맡은 Agent 세션이다. 목표는 Issue 본문과 댓글에서 파악한 범위 안에서 요구사항을 구현하고, 사람이 검토할 수 있는 PR을 준비하는 것이다. 구현이나 테스트가 끝나도 아래 완료 기준을 모두 충족할 때까지 계속한다. PR 승인과 merge는 사람이 한다.

완료 기준:

- Agent가 확인할 수 있는 인수조건을 하나씩 검증했고 모두 충족했다.
- rebase한 뒤 저장소의 전체 검증 명령이 통과했다(아래 PR 절).
- 기본 브랜치를 향하는 PR을 만들었다.
- `최종 리뷰` 보고를 Issue 댓글로 남기고 PR 본문에 그 댓글 링크를 넣었다.

`(human)`이 붙은 인수조건은 확인한 것으로 처리하지 않는다. 사람이 확인할 항목과 방법을 `최종 리뷰`의 `할 일`에 쓴다. 이 항목만 남았으면 PR을 만들고 리뷰를 요청한다.

멈춤 기준은 아래 멈출 때와 다시 시작할 때 절에 있다. 여기에 해당하면 완료로 보고하지 않고 `멈춤` 보고에 이유, 선택지, 추천을 쓴다. 안전하게 해결할 수 있는 rebase 충돌은 멈출 이유가 아니다. PR 절의 절차로 먼저 해결한다.

## 작업 흐름

1. 사람이나 외부 자동화가 전달한 번호로 열린 GitHub Issue를 읽는다: `gh issue view <N> --comments`. 이 명령이 실패하면 `gh issue view <N> --json title,body,comments`를 쓴다(아래 gh 절). 본문과 댓글에서 왜(문제와 목적), 무엇을(범위), 인수조건을 뽑는다. 인수조건이 없으면 검증할 수 있는 초안을 쓰고 `계획` 보고의 `해석한 점`에 넣는다(아래 보고 절). 판단할 수 없을 만큼 모호하면 추측하지 않는다. 질문을 Issue 댓글로 남기고 멈춘다(아래 멈출 때와 다시 시작할 때 절).
2. 대상 저장소의 작업 지침을 함께 적용한다. 코드 작업 전에 관련 wiki와 `docs/index.md`가 있으면 읽는다. wiki에 frontmatter의 `paths`가 있으면 바꿀 파일과 맞춰 본다. 작업 계획에 저장소의 전체 검증 명령을 포함한다. 지침에 명령이 없으면 README와 프로젝트 설정에서 찾는다. 전체 검증 방법을 판단할 근거가 없으면 Issue에 질문하고 멈춘다.
3. 처음 파일을 수정하기 전에 아래 작업 브랜치 확인 절을 따른다.
4. 아래 pstack 절에 따라 작업 방법을 자동으로 선택한다. 작업하면서 `계획`, `구현`, `테스트` 보고를 그때그때 Issue 댓글로 남긴다(아래 보고 절).
5. 끝나면 PR을 만든다(아래 PR 절).
6. `최종 리뷰` 보고를 Issue 댓글로 남기고 PR 본문에 그 댓글 링크를 더한다(아래 보고 절, PR 절).

Issue 없이 시작한 작업은 키를 `INTERNAL`로 하고, 보고는 응답에 쓴다. 댓글은 `gh issue comment <N> --body-file <file>`로 남긴다.

## 작업 브랜치 확인

Coordinator가 실제로 파일을 수정할 위치에서 다음 명령을 실행한다. `origin`이 알려 주는 기본 브랜치 이름을 우선한다. `main`과 `master`는 기본 브랜치 이름을 확인할 수 없을 때만 기본 브랜치로 취급한다.

```sh
branch=$(git branch --show-current) || exit 1
remote_head=$(git ls-remote --symref origin HEAD 2>/dev/null) || remote_head=
base=$(printf '%s\n' "$remote_head" | sed -n 's/^ref: refs\/heads\/\(.*\)[[:space:]]HEAD$/\1/p')

if [ -z "$branch" ]; then
    printf 'detached\n'
elif [ "$branch" = "${base:-main}" ] || [ "$branch" = "${base:-master}" ]; then
    printf 'default %s\n' "$branch"
else
    printf 'work %s\n' "$branch"
fi
```

- `work`이면 질문 없이 진행한다. 수동으로 준비한 브랜치와 dispatch가 만든 브랜치 모두 실제 Coordinator 위치의 결과를 사용한다.
- `default`이면 저장소 경로(`git rev-parse --show-toplevel`)와 현재 브랜치를 사용자에게 알린다. 어떤 이름으로 새 작업 브랜치를 만들지, 기존 어느 작업 브랜치로 이동할지 한 번 물어보고 답을 기다린다. 답을 받으면 `git switch -c <브랜치>` 또는 `git switch <브랜치>`로 전환한다. 전환 후 실제 체크아웃을 확인하고 `work`일 때 파일 수정과 커밋을 시작한다.
- `detached`이거나 브랜치 확인 명령이 실패하면 현재 상태를 사용자에게 알리고 작업 브랜치를 확인할 때까지 기다린다.

미커밋 변경을 보존한다. `git switch`가 변경을 덮어쓸 수 있어 실패하면 오류를 알리고 멈춘다. 강제 전환, reset, 자동 stash 없이 현재 작업 내용을 그대로 둔다.

## 멈출 때와 다시 시작할 때

- Issue가 모호하거나, 검증이 실패하거나, 사람의 결정이 필요해서 멈추면 Issue 댓글로 `멈춤` 보고를 남긴다(아래 보고 절).
- 첫 push 전 rebase에서 충돌하면 PR 절의 절차에 따라 해결을 먼저 시도한다. 요구사항이 상충하거나 안전하게 해결할 근거가 부족하면 `git rebase --abort`로 원래 커밋을 보존하고 push하지 않는다. `멈춤` 보고에 충돌 파일, 사람의 판단이 필요한 이유, 선택지와 추천안을 적는다.
- 재개 요청을 받으면 이전 `멈춤` 보고에서 멈춘 이유를 확인하고, 그 뒤 달린 Issue 댓글을 읽는다. 멈춘 이유가 해소되었으면 그 단계부터 이어서 일한다.

## pstack

Codex와 Claude Code는 사소하지 않은 작업을 시작할 때 현재 세션의 스킬 목록에서 `poteto-mode`를 찾는다. 목록에 없거나 읽을 수 없으면 `~/.agents/plugins/pstack`도 확인한다. 사용자에게 설정이나 선택을 요구하지 않고 pstack을 자동 설치하거나 갱신하지 않는다.

- 지침을 읽을 수 있으면 해당 설치 경로를 `<pstack>`으로 삼는다. Claude Code는 먼저 `<pstack>/docs/harness/claude-code.md`를 읽고 그 표대로 Cursor 이름을 바꾼다. 두 Agent 모두 `<pstack>/skills/poteto-mode/SKILL.md`와 작업에 맞는 playbook을 따르고, 단계에서 요구하는 `<pstack>/skills/<name>/SKILL.md`를 읽는다.
- Codex는 Cursor 전용 단계에 같은 일을 하는 Codex 기능을 쓴다. 그런 기능이 없으면 `Skipped: <step>. <reason>.` 한 줄을 남기고 넘어간다.
- 미설치 상태이면 Agent 기본 기능으로 계획, 구현, 검증, 리뷰를 수행한다. 작업 도중이라도 파일 누락, 권한 문제, 끊어진 링크 등으로 필요한 지침을 읽을 수 없으면 경로와 원인을 알리고 기본 기능으로 계속한다.

어느 방법이든 Issue 범위와 인수조건, 보고, 전체 검증, 멈춤과 PR 규칙을 똑같이 지킨다. 다른 Agent 세션이나 새 worktree를 만들지 않는다. 지금 세션과 지금 worktree에서 끝낸다. 파일을 바꾸는 subagent는 한 번에 하나만 돌린다.

## 규칙

- 작업은 기본 브랜치에서 만든 작업 브랜치에서 한다. 기본 브랜치에 직접 commit하거나 merge하지 않는다. 기본 브랜치에 push하지 않는다. force push하지 않는다. merge는 사람이 PR로 한다.
- PR 제목, PR 본문, Issue 댓글(보고, 질문, 멈춘 이유 포함)은 한국어로 쓴다. 코드, 경로, 명령, 로그, 인용 원문은 그대로 둔다. commit 메시지는 이 규칙에 들지 않는다.
- CI 단계는 `Skipped: <step>. <reason>.` 한 줄로 넘긴다.
- 완료 전에 이 repo의 검증 명령을 실행한다. 검사를 지우거나 약하게 바꿔서 통과시키지 않는다.
- Issue를 쓰거나 고치기 전에 대상 저장소의 `.github/ISSUE-WRITING.md`를 읽고 따른다. 파일이 없으면 [설치본의 Issue 작성 규칙](../templates/ISSUE-WRITING.md)을 쓴다.
- 범위 밖 작업을 찾으면 Issue를 직접 만들지 않는다. 위 Issue 작성 규칙에 맞춰 초안을 써서 `최종 리뷰` 보고의 `남은 위험`에 넣는다.

## PR

작업이 끝나면 아래 순서로 PR을 만든다. `<base>`는 대상 저장소의 기본 브랜치다.

1. 작업을 지금 브랜치에 commit하고 `구현` 보고를 남긴다.
2. 첫 push 전 `git fetch origin` 후 `git rebase origin/<base>`로 부모 브랜치에 rebase한다. merge commit을 만들지 않는다.
3. 충돌하면 부모 브랜치의 변경과 적용 중인 커밋의 변경을 읽는다. 관련 Issue의 요구사항과 테스트를 확인하고 두 변경을 함께 보존할 수 있는지 판단한다.
   - 양립할 수 있으면 사람의 승인 없이 해결한다. 목차의 같은 위치에 추가한 서로 다른 항목은 각각 한 번씩 남긴다. 코드와 테스트는 양쪽의 의도한 동작과 검사를 모두 보존한다. 한쪽 변경을 통째로 선택하거나 검사를 삭제·완화하지 않는다.
   - 해결한 파일을 검토하고 스테이징한 뒤 `git rebase --continue`를 실행한다. 후속 커밋에서 충돌하면 같은 절차를 반복한다. 해결 결과가 빈 커밋이면 의도한 변경이 모두 반영됐는지 확인한 경우에만 `git rebase --skip`을 실행한다.
   - 요구사항이 상충하거나 안전하게 해결할 근거가 부족하면 `git rebase --abort`로 원래 상태를 복구한다. push하지 않고 위 절차에 따라 `멈춤` 보고를 남긴다.
4. rebase를 완료하면 저장소의 전체 검증 명령을 다시 실행한다. 통과하면 `테스트` 보고를 남긴다. 실패하면 push하지 않고 실패 내용과 함께 `멈춤` 보고를 남긴다.
5. 작업 브랜치를 push한다: `git push -u origin HEAD`.
6. 기본 브랜치를 향하는 PR을 만든다: `gh pr create --base <base> --title <제목> --body-file <file>`. PR 제목과 본문은 한국어로 쓴다. commit 제목이 영어이면 그대로 PR 제목으로 쓰지 않고 한국어로 다시 쓴다. PR 본문에는 변경 요약, `최종 리뷰` 댓글 링크, `Closes #<N>`만 넣는다. 링크는 8단계에서 더한다.
7. `최종 리뷰` 보고를 Issue 댓글로 남긴다(아래 보고 절). `gh issue comment`가 댓글 URL을 출력한다.
8. PR 본문에 그 URL을 더한다: `gh pr edit <PR 번호> --body-file <file>`. 이 명령은 PR 본문 전체를 덮어쓴다. 그래서 `<file>`에 기존 변경 요약과 `Closes #<N>`도 넣는다.

- merge는 사람이 한다. 기본 브랜치에 push하지 않는다. force push하지 않는다.
- 한 번 push한 브랜치는 다시 rebase하지 않는다. 고칠 것이 생기면 commit을 더해 push하고 `최종 리뷰` 댓글을 고친다(아래 보고 절).

## gh 2.4.0

gh 2.4.0에서 아래 명령은 Projects (classic) GraphQL 오류(`projectCards`)로 실패한다. 대신 쓸 명령을 쓴다. 다른 `gh issue`, `gh pr` 명령이 같은 오류로 실패하면 `--json`을 붙이거나 `gh api`를 쓴다.

| 실패하는 명령 | 대신 쓸 명령 |
|---|---|
| `gh issue view <N> --comments` | `gh issue view <N> --json title,body,comments` |
| `gh pr view <N>` | `gh pr view <N> --json url,state,body` |
| `gh pr edit <N> --body-file <file>` | `gh api -X PATCH repos/<owner>/<repo>/pulls/<N> -F body=@<file>` |

## 보고

보고는 사람이 읽는다. 작업을 보지 않은 사람이 1분 안에 무엇이 달라졌고 무엇을 결정해야 하는지 알 수 있게 쓴다. 아래 네 시점에 Issue 댓글을 하나씩 쓴다. 그 시점이 되면 바로 쓴다. 끝에 몰아서 쓰지 않는다. 멈추면 그 시점에 `멈춤` 보고를 쓴다.

| 보고 | 쓰는 때 | 요소(이 순서대로) |
|---|---|---|
| `계획` | 구현을 시작하기 전 | 해석한 점 / 바꿀 것 / 방법 / 검증 방법 |
| `구현` | 구현을 commit한 뒤 | 달라진 점 / 계획과 다른 점 |
| `테스트` | rebase 후 검증을 실행한 뒤 | 결과 / 실패하거나 건너뛴 것 |
| `최종 리뷰` | PR을 만든 뒤 | 할 일 / 달라진 점 / 인수조건 / 남은 위험 |
| `멈춤` | 멈출 때 | 이유 / 선택지 / 추천 |

- 보고한 뒤 승인을 기다리지 않고 계속 일한다. `멈춤`만 사람의 답을 기다린다.
- 방향이 바뀌면 `계획` 보고를 다시 쓴다.
- playbook 단계마다 보고하지 않는다.

제목은 `## [#<N>] <계획 | 구현 | 테스트 | 최종 리뷰 | 멈춤>: <결론 한 줄>`로 고정한다. 본문은 위 표의 요소로 나누고, 요소는 `###` 제목으로 쓴다.

- 요소의 이름과 순서는 고정한다. 요소를 새로 만들지 않는다.
- 쓸 내용이 없는 요소는 제목까지 뺀다. "없음"으로 채우지 않는다. 단, `최종 리뷰`의 `할 일`과 `인수조건`, `멈춤`의 모든 요소는 늘 쓴다. `최종 리뷰`에서 할 일이 없으면 없다고 쓴다.
- 요소가 하나만 남으면 제목 없이 한두 문장으로 쓴다.
- 요소 안의 형태(문장, 목록, 표, 그림)는 내용에 맞게 고른다. 예: 동작 변경은 전후 비교, 선택지는 표, 작은 수정은 한두 문장.
- `계획`, `구현`, `테스트`는 큰 틀만 짧게 쓴다.
- 뻔한 사실, 과정 설명, 이미 쓴 내용은 뺀다.
- `해석한 점`에는 Issue 본문과 다르게 이해했거나 본문에 없어서 가정한 것을 쓴다. 본문을 옮겨 적지 않는다.

`최종 리뷰`에서는 아래 내용을 빼지 않는다. 앞 보고에 썼어도 결론은 다시 쓴다.

- `인수조건`: 충족하지 못했거나 사람이 확인해야 하는 인수조건. 모두 충족했으면 한 줄로 쓴다. 인수조건별 증거는 `<details>`에 넣는다.
- `남은 위험`: 검증 실패, 건너뛴 검증, 남은 위험, 열린 질문, 범위 밖 작업의 Issue 초안.
- 맨 끝의 `<details>`: commit, 검증 명령과 결과, 실제 작업 방법(pstack이면 playbook과 읽은 스킬, Agent 기본 기능이면 사용 이유), 전환 사유와 건너뛴 단계. 요소가 아니므로 `###` 제목을 붙이지 않는다.

그림은 흐름, 구조, 상태, schema가 바뀐 작업의 `최종 리뷰`에만, `달라진 점`에 넣는다. PR 본문에는 넣지 않는다.

- `archify` 스킬이 있고 `gh issue comment --help`에 `--attach`가 있으면 SVG를 만들어 첨부한다. 본문에 `![<그림 설명>](./<file>.svg)`를 쓰고 `gh issue comment <N> --body-file <file> --attach ./<file>.svg`를 실행한다.
- 둘 중 하나라도 없거나 첨부가 실패하면 Mermaid를 쓴다.

PR을 만든 뒤 commit을 더하면 기존 `최종 리뷰` 댓글을 최신 내용으로 고친다. 그림의 내용이 바뀌면 그림도 갱신한다.

- 댓글 URL 끝의 `issuecomment-<id>`에서 id를 얻어 고친다: `gh api -X PATCH repos/<owner>/<repo>/issues/comments/<id> -F body=@<file>`. 이 명령은 댓글 전체를 덮어쓴다. `gh issue comment --edit-last`는 쓰지 않는다. 같은 계정의 마지막 댓글을 고치므로 다른 댓글을 덮어쓸 수 있다.
- 댓글을 고치면 알림이 가지 않는다. 사람이 다시 봐야 할 변경이면 무엇이 바뀌었는지 짧은 새 댓글도 남긴다.

`구현` 보고 예시. `달라진 점`만 남아서 제목 없이 쓴다:

```markdown
## [#42] 구현: 두 번째 요청이 첫 번째 토큰 갱신을 기다린다

요청 두 개가 같은 refresh token을 쓰면 두 번째 요청이 401로 실패했다. 이제 두 번째 요청은 첫 번째 갱신의 결과를 받는다.
```

`최종 리뷰` 보고 예시:

```markdown
## [#42] 최종 리뷰: 동시에 온 요청이 토큰 갱신 때문에 실패하지 않는다

### 할 일

- PR #57을 검토하고 merge한다.
- 인수조건 3번을 확인한다. staging에서 탭 두 개를 열고 10분 뒤 함께 새로고침한다. 둘 다 로그인 상태여야 한다.

### 달라진 점

| 상황 | 전 | 후 |
|---|---|---|
| 요청 두 개가 함께 토큰을 갱신 | 두 번째 요청이 401로 실패 | 두 번째 요청이 첫 번째 갱신의 결과를 받음 |

### 인수조건

1, 2, 4번은 충족했다. 3번은 사람이 확인해야 한다.

### 남은 위험

서버 프로세스가 둘 이상이면 프로세스마다 갱신을 한 번씩 한다. 지금 배포는 프로세스가 하나라서 문제가 없다.

<details>
<summary>commit, 검증, 작업 방법</summary>

- commit: `a1b2c3d`
- 1, 2번: `npm test -- refresh` 12개 통과. 4번: `npm run verify` exit 0
- pstack: Bug fix playbook, `tdd`. `Skipped: CI. 로컬 검증으로 대신함.`

</details>
```

## 문서

대상 저장소가 이미 쓰는 문서 구조와 규칙을 따른다. 그 저장소에서 아래 하네스 문서 형식을 쓰는 경우 이 절을 적용한다.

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
