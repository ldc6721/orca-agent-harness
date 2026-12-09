---
title: GitHub Issue 기반 작업 흐름, 단계별 보고 규격, 문서 스키마
issue: "INTERNAL"
date: 2026-12-09
supersedes: []
superseded_by: null
related: [INTERNAL-global-pstack-and-minimal-agents-md, INTERNAL-agents-md-porting]
---

# GitHub Issue 기반 작업 흐름, 단계별 보고 규격, 문서 스키마

## Context

`templates/AGENTS.md`에 onboard 전용 내용(로컬 Issue 파일, dispatch, Orca 설정)이 섞여 있어서 다른 repo에 그대로 쓸 수 없었다. 진행 상황을 사람이 볼 수 있는 보고 형식이 완료 시점 하나뿐이었다. 문서 위치(`docs/decisions/`, `docs/history/`)와 형식도 repo마다 정해지지 않았다.

## Decision

- 범용 template은 GitHub Issue를 입력으로 한다. Agent가 `gh issue view <N> --comments`로 왜, 무엇을, 인수조건을 뽑는다. 인수조건이 없으면 초안을 쓴다.
- pstack playbook 단계가 하나 끝날 때마다 단계 보고를, 작업이 끝나면 완료 보고를 Issue 댓글(`gh issue comment --body-file`)로 남긴다. 필드는 작업 이름, 왜, 무엇을, 인수조건, 결과, 그리고 단계 보고는 다음, 완료 보고는 기록, pstack, 열린 질문이다. 단계 보고 때 wiki를 갱신할 의무는 없다.
- 문서는 `docs/index.md`, `docs/ADR/`, `docs/wiki/`로 나누고 각 폴더에 `README.md` 목차를 둔다. 파일 이름은 wiki와 ADR 모두 `<issue-key>-<subject>.md`다. ADR 번호는 쓰지 않는다.
- frontmatter에 `status`를 두지 않는다. 고칠 시점이 정해지지 않아 낡은 값이 남기 쉽다. wiki는 `updated`, ADR은 `supersedes`와 `superseded_by`가 그 역할을 한다.
- 규칙은 `scripts/check-docs.sh`로 기계 검사한다. onboard에서는 `harness-check.sh`가 실행한다.
- onboard의 `docs/decisions/`와 `docs/wiki/`를 새 구조로 옮겼다. `docs/history/`는 비어 있어서 지웠다.

## Consequences

- 확인됨: onboard `docs/`가 `check-docs.sh`를 통과한다. 이름 규칙, 필드 누락, 키 불일치, 목차 누락을 넣은 부정 사례는 실패한다.
- 확인하지 않음: Issue 댓글 보고. onboard에는 GitHub remote가 없으므로, onboard의 AGENTS.md 절이 보고를 Issue 파일 끝에 쓰도록 바꾼다. 실제 GitHub repo에서 확인해야 한다.
- playbook 단계는 4~8개라서 Issue 하나에 댓글이 그만큼 생긴다.
- 실패한 접근은 따로 폴더를 두지 않는다. ADR의 Consequences나 wiki에 쓴다.
