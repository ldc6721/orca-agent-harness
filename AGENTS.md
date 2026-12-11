# orca-agent-harness

Orca 기반 Agent 개발 환경을 만들고 시험하는 repo다. 다른 repo에는 두 파일만 복사한다. `templates/AGENTS.md`는 `AGENTS.md`로, `templates/ISSUE-WRITING.md`는 `.github/ISSUE-WRITING.md`로 간다(`docs/wiki/INTERNAL-agents-md-porting.md`). 검증 명령: `scripts/verify.sh`

## orca-agent-harness 개발 환경

아래 Agent 지침에 더하는 것만 적는다.

- `scripts/dispatch-issue.sh <N>`이 GitHub Issue #N마다 Orca worktree와 Coordinator 세션 하나를 만든다. 설정은 `.harness/config`(`scripts/harness-config.sh <KEY>`)에 있다. 끝나면 `orca worktree set --worktree current --comment "issue #N: <status>"`로 상태를 남긴다.
- Issue는 `.github/ISSUE_TEMPLATE/task.md` 형식(Problem, Acceptance Criteria, Constraints)으로 쓴다. dispatch가 이 형식을 검사한다.
- GitHub Project: `https://github.com/users/ldc6721/projects/3`. 새 Issue는 이 Project에 넣는다(`.github/ISSUE-WRITING.md`).
- Issue가 요구하지 않으면 `.harness/`, `.github/`, `scripts/`, `templates/`, 아래 harness 블록을 고치지 않는다.
- pstack 전역 설치와 갱신은 `scripts/install-pstack.sh`로 한다.
- 브랜치: `master`가 기본 브랜치다. 작업 브랜치는 `master`에서 만들고 PR로 merge한다. 릴리스는 `master`의 commit에 `v<VERSION>` 태그로 표시한다. 현재 버전은 `VERSION`에 있다.

<!-- harness:begin -->
## Agent 지침

### 작업 흐름

1. GitHub Issue를 읽는다: `gh issue view <N> --comments`. 본문과 댓글에서 왜(문제와 목적), 무엇을(범위), 인수조건을 뽑는다. 인수조건이 없으면 검증할 수 있는 초안을 쓰고 첫 단계 보고에 넣는다. 판단할 수 없을 만큼 모호하면 추측하지 않는다. 질문을 Issue 댓글로 남기고 멈춘다.
2. 코드 작업 전에 관련 wiki를 확인한다. 바꿀 파일 경로와 `docs/wiki/*.md` frontmatter의 `paths`를 맞춰 보고, `docs/index.md`도 본다.
3. pstack으로 작업한다(아래 pstack 절). playbook 단계 하나가 끝날 때마다 단계 보고를 Issue 댓글로 남긴다.
4. 끝나면 완료 보고를 Issue 댓글로 남긴다.

Issue 없이 시작한 작업은 키를 `INTERNAL`로 하고, 보고는 응답에 쓴다. 댓글은 `gh issue comment <N> --body-file <file>`로 남긴다.

### pstack

pstack이 전역에 설치되어 있다. 위치는 `~/.agents/plugins/pstack`이고, 아래에서 `<pstack>`이라고 쓴다. 사소하지 않은 작업은 `<pstack>/skills/poteto-mode/SKILL.md`를 읽고 따른다. 단계가 다른 pstack 스킬을 요구하면 `<pstack>/skills/<name>/SKILL.md`를 읽는다.

- Claude Code: 먼저 `<pstack>/docs/harness/claude-code.md`를 읽고 그 표대로 Cursor 이름을 바꾼다.
- Codex: 어댑터가 없다. Cursor 전용 도구가 필요한 단계는 같은 일을 하는 Codex 기능으로 한다. 그런 기능이 없으면 `Skipped: <step>. <reason>.` 한 줄을 남기고 넘어간다.
- 다른 Agent 세션이나 새 worktree를 만들지 않는다. 지금 세션과 지금 worktree에서 끝낸다. 파일을 바꾸는 subagent는 한 번에 하나만 돌린다.

### 규칙

- 작업은 기본 브랜치에서 만든 작업 브랜치에서 한다. 기본 브랜치에 직접 commit하거나 merge하지 않는다. push하지 않는다. PR, push, CI 단계는 `Skipped:` 한 줄로 넘기고 지금 브랜치에 commit한다. merge는 사람이 PR로 한다.
- 완료 전에 이 repo의 검증 명령을 실행한다. 검사를 지우거나 약하게 바꿔서 통과시키지 않는다.
- Issue를 쓰거나 고치기 전에 `.github/ISSUE-WRITING.md`를 읽고 따른다.
- 범위 밖 작업을 찾으면 Issue를 직접 만들지 않는다. `.github/ISSUE-WRITING.md` 형식으로 Issue 초안을 써서 완료 보고의 "열린 질문"에 넣는다.

### 보고 규격

단계 보고 (playbook 단계마다):

```markdown
### [#<issue>] <단계 번호>/<전체 단계 수> <단계 이름> — done | blocked | needs-human
- 작업 이름: <이 Issue 작업의 짧은 이름>
- 왜: <이 단계를 한 이유, 1~2문장>
- 무엇을: <이 단계에서 한 것. 바뀐 파일, commit, 쓴 스킬>
- 인수조건: <관련 AC 번호와 상태 met | not met | n/a>
- 결과: <실행한 명령과 결과, 또는 산출물 경로>
- 다음: <다음 단계 | 사람이 내려야 할 결정>
```

완료 보고 (끝에 한 번):

```markdown
## [#<issue>] 완료 보고 — done | blocked | needs-human
- 작업 이름:
- 왜: <Issue의 문제와 목적>
- 무엇을: <전체 변경 요약, commit 목록>
- 인수조건:
  | AC | 내용 | 상태 | 증거(명령과 결과) |
  |---|---|---|---|
- 결과: <검증 명령 결과, 남은 위험>
- 기록: <추가하거나 갱신한 wiki, ADR 경로 | none>
- pstack: <playbook, 읽은 스킬, subagent, 건너뛴 단계>
- 열린 질문: <none | 목록. 범위 밖 작업은 Issue 초안으로>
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
