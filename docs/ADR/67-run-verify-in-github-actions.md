---
title: GitHub Actions에서 scripts/verify.sh를 실행하고 CI에서는 ShellCheck를 필수로 한다
issue: "67"
date: 2026-12-17
supersedes: []
superseded_by: null
related: [45-independent-review-before-push, INTERNAL-orca-dev-environment, 87-protect-master-with-ruleset]
---

# GitHub Actions에서 scripts/verify.sh를 실행하고 CI에서는 ShellCheck를 필수로 한다

## Context

이 저장소에는 CI가 없었다. PR 검증은 Coordinator가 로컬에서 실행한 `scripts/verify.sh`에만 의존했다. `scripts/harness-check.sh`는 `shellcheck`가 없으면 검사를 건너뛴다. 로컬에 `shellcheck`가 설치되어 있지 않아서 ShellCheck는 한 번도 실행되지 않았다. ShellCheck 0.12.0으로 `scripts/*.sh`를 검사하니 4개 파일에서 9건(warning 3건, info 6건)이 나왔다. GitHub의 `ubuntu-latest`(Ubuntu 24.04) 이미지에는 ShellCheck 0.9.0이 있다. 0.9.0은 `harness-check.sh`의 `config_set` 결과를 SC2329 대신 SC2317로 보고하고, `check-docs.sh`에서 0.12.0에 없는 SC2015 1건을 더 보고한다.

## Decision

- `.github/workflows/verify.yml`이 `master`를 향하는 PR과 `master` push마다 `ubuntu-latest`에서 `scripts/verify.sh`를 실행한다. 로컬과 같은 명령이다.
- workflow 권한은 `contents: read`뿐이다. secret을 쓰지 않는다. checkout 말고는 네트워크를 쓰지 않는다. `npx`, `claude`, `codex`, `orca`를 설치하지 않는다.
- `GITHUB_ACTIONS`가 `true`이고 `shellcheck`가 없으면 `scripts/harness-check.sh`가 `FAIL shellcheck (required in CI, not installed)`를 출력하고 실패한다. 로컬에서는 지금처럼 건너뛴다.
- 스크립트는 CI의 ShellCheck 0.9.0과 최신 0.12.0을 모두 통과한다. ShellCheck 결과는 코드로 고친다. 고칠 수 없는 경우에만 `# shellcheck disable=`을 쓰고 같은 줄이나 바로 위 줄에 이유를 적는다.

## Consequences

- PR마다 사람이 Coordinator의 로컬 결과와 별도로 GitHub에서 검증 결과를 볼 수 있다.
- 로컬에 `shellcheck`가 없으면 ShellCheck 실패는 CI에서 처음 드러난다.
- `ubuntu-latest` 이미지가 `shellcheck`, `jq`, GNU `realpath`를 계속 제공한다고 가정한다. 이미지에서 `shellcheck`가 빠지면 CI가 실패해서 바로 드러난다.
- 브랜치 보호는 이 결정에 포함하지 않는다. 검사가 실패해도 merge를 막지는 않는다.
