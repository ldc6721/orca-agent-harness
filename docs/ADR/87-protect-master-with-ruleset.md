---
title: master를 GitHub ruleset으로 보호한다
issue: "87"
date: 2026-12-18
supersedes: []
superseded_by: null
related: [INTERNAL-trunk-based-branching-and-tags, 67-run-verify-in-github-actions, 68-check-pr-ci-before-final-review, INTERNAL-stage-branch-and-versioning, INTERNAL-orca-dev-environment]
---

# master를 GitHub ruleset으로 보호한다

## Context

이 저장소는 private repo였고 무료 계정을 썼다. 이 조건에서 브랜치 보호와 ruleset API는 403을 돌려주었다. 그래서 `master`는 약속으로만 지켰다([INTERNAL-stage-branch-and-versioning](INTERNAL-stage-branch-and-versioning.md)).

세 ADR이 이 상태를 결과로 적었다. [INTERNAL-trunk-based-branching-and-tags](INTERNAL-trunk-based-branching-and-tags.md)는 "브랜치 보호는 여전히 없다"라고 적었다. [67-run-verify-in-github-actions](67-run-verify-in-github-actions.md)는 검사가 실패해도 merge를 막지 않는다고 적었다. [68-check-pr-ci-before-final-review](68-check-pr-ci-before-final-review.md)는 "branch protection은 여전히 없다"라고 적었다.

저장소를 public으로 바꾼 뒤에는 ruleset을 쓸 수 있다.

## Decision

- 기본 브랜치(`~DEFAULT_BRANCH`)에 ruleset "master 보호"를 적용한다. enforcement는 `active`다.
- 규칙은 아래 네 개다.
  - `deletion`: 브랜치 삭제를 막는다.
  - `non_fast_forward`: force push를 막는다.
  - `pull_request`: PR로만 바꿀 수 있다. `required_approving_review_count`는 0이다.
  - `required_status_checks`: context `verify`가 통과해야 merge할 수 있다. `strict_required_status_checks_policy`는 `false`다.
- `bypass_actors`는 없다.

이 결정은 세 ADR의 "브랜치 보호 없음" 결과만 바꾼다. 세 ADR의 다른 결정은 그대로이므로 세 ADR의 `superseded_by`는 `null`로 둔다.

## Consequences

- 확인됨: 2026-12-18에 `gh api`로 ruleset을 읽어 위 설정을 확인했다.
- `verify` 검사가 실패하면 PR을 merge할 수 없다.
- 필요한 승인 수가 0명이라 혼자서도 PR을 merge할 수 있다.
- 우회 허용이 없어 설정상 관리자도 `master`에 직접 push할 수 없다.
- strict 정책이 꺼져 있다. `master`가 작업 브랜치보다 앞서가도 브랜치를 갱신하지 않고 merge할 수 있다. 그래서 Coordinator의 "push한 브랜치는 다시 rebase하지 않는다" 규칙과 부딪히지 않는다.
- 확인하지 않음: `master`에 직접 push해서 실제로 거부되는지 시험하지 않았다.
