---
title: master 하나와 작업 브랜치, 태그로 릴리스
issue: "INTERNAL"
date: 2026-12-09
supersedes: [INTERNAL-stage-branch-and-versioning]
superseded_by: null
related: [INTERNAL-orca-dev-environment, 87-protect-master-with-ruleset]
---

# master 하나와 작업 브랜치, 태그로 릴리스

## Context

[INTERNAL-stage-branch-and-versioning](INTERNAL-stage-branch-and-versioning.md)에서 `stage` 통합 브랜치를 두고 `master`를 릴리스 브랜치로 정했다. 이 repo는 혼자 쓰고, 배포 환경이 없고, 한 버전만 유지한다. 통합 브랜치를 따로 두면 기본 브랜치와 릴리스 상태가 어긋난다. 이 방식은 여러 버전을 동시에 유지하거나 배포 전 관문이 필요할 때 이득이 있는데, 이 repo에는 그런 경우가 없다.

## Decision

- 오래 유지하는 브랜치는 `master` 하나다. `master`가 GitHub 기본 브랜치다.
- 작업 브랜치는 `master`에서 만들고 PR로 merge한다. `master`에 직접 commit하지 않는다.
- 릴리스는 `VERSION`을 올린 `master` commit에 `v<VERSION>` 태그로 표시한다. 첫 태그는 `v0.1.0`이다.
- `stage` 브랜치는 #4, #5를 `master`에 fast-forward로 넣은 뒤 지웠다. `BASE_BRANCH`는 `master`로 되돌렸다.
- 범용 template 규칙에서 "릴리스 브랜치"를 뺐다. "기본 브랜치에서 만든 작업 브랜치에서 일한다"만 남는다.

## Consequences

- 확인됨: GitHub 기본 브랜치가 `master`이고, 원격에 `stage`가 없다.
- PR 본문의 `Closes #N`이 기본 브랜치 merge로 Issue를 닫는다(#4가 #3을 닫음).
- 여러 버전을 동시에 유지해야 하면 그때 `release/<major>.x` 브랜치를 만든다.
- 브랜치 보호는 여전히 없다. private repo, 무료 계정 제약은 같다.
