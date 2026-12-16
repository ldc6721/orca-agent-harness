---
title: 문서 목차를 frontmatter에서 생성한다
issue: "46"
date: 2026-12-16
supersedes: []
superseded_by: null
related: [INTERNAL-github-issue-workflow-and-docs-schema, 35-resolve-rebase-conflicts, INTERNAL-orca-dev-environment]
---

## Context

문서를 추가할 때 `docs/index.md`와 폴더의 `README.md`를 손으로 함께 고쳤다. 같은 문서의 설명이 두 목차와 frontmatter에서 서로 달라졌고, wiki 목차의 `paths`는 frontmatter보다 적었다. 여러 Issue가 동시에 문서를 추가하면 표의 같은 위치에서 충돌했다(#27, #31). `check-docs.sh`는 문서가 목차에 있는지만 확인하므로 내용 차이와 삭제된 문서를 찾지 못한다.

## Decision

- 문서 파일을 목차의 유일한 원본으로 정한다. `scripts/docs-index.sh`가 frontmatter로 표 세 개를 생성한다.
- 생성 범위를 시작 표식과 끝 표식으로 구분한다. 명령은 표식 사이만 다시 쓴다. 그래서 사람이 쓴 안내문을 보존하고, 표 안의 충돌 표시는 내용을 판단하지 않고 없앨 수 있다.
- 표 밖이나 frontmatter에 충돌 표시가 있으면 어떤 파일도 쓰지 않고 실패한다. 이 충돌은 내용을 판단해야 풀 수 있다.
- ADR 설명은 `title`을, wiki 설명은 새 필드 `summary`를 쓴다. `summary`는 이 저장소에만 필요하다. 그래서 다른 저장소에 복사할 수 있는 `check-docs.sh`가 아니라 생성 명령이 이 필드를 검사한다.
- `verify.sh`는 `--check`로 차이를 찾기만 한다. 검증 명령이 작업 파일을 바꾸면 commit하지 않은 변경이 생기기 때문이다.
- 바이트 순서(`LC_ALL=C`)로 정렬한다. 그래서 `12-…`가 `8-…`보다 앞에 온다.

Git merge driver와 pre-commit hook은 쓰지 않는다. 둘 다 clone마다 설정해야 한다.

## Consequences

- 문서를 추가하거나 바꾸거나 삭제한 뒤 명령을 한 번 실행한다. 잊으면 `verify.sh`가 실패하고 실행할 명령을 알려 준다.
- 동시에 문서를 추가하면 표는 여전히 충돌한다. 명령을 실행하고 파일을 스테이징하면 풀린다.
- 목차의 설명을 바꾸려면 문서의 `title`이나 `summary`를 고친다.
- frontmatter 값은 한 줄이어야 한다. YAML 전체를 해석하지 않는다.
- 공통 Coordinator 절차와 `templates/AGENTS.md`의 수동 갱신 규칙은 그대로다. 다른 저장소에는 생성 명령이 없다.
