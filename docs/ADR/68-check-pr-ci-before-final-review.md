---
title: Coordinator가 PR 검사 결과를 확인한 뒤 최종 리뷰를 남긴다
issue: "68"
date: 2026-12-17
supersedes: []
superseded_by: null
related: [67-run-verify-in-github-actions, 12-coordinator-opens-pr-from-ready-issues, 45-independent-review-before-push, INTERNAL-orca-dev-environment, 87-protect-master-with-ruleset]
---

# Coordinator가 PR 검사 결과를 확인한 뒤 최종 리뷰를 남긴다

## Context

Coordinator 절차의 규칙 절은 "CI 단계는 `Skipped: <step>. <reason>.` 한 줄로 넘긴다"였다. 이 규칙은 [12-coordinator-opens-pr-from-ready-issues](12-coordinator-opens-pr-from-ready-issues.md)에서 "CI 단계는 계속 `Skipped:` 한 줄로 넘긴다"로 정했다. 그때 이 저장소에는 CI가 없었다.

#67부터 `.github/workflows/verify.yml`이 `master`를 향하는 PR마다 `scripts/verify.sh`를 실행한다([67-run-verify-in-github-actions](67-run-verify-in-github-actions.md)). 그래도 Coordinator는 검사 결과를 보지 않고 `최종 리뷰`를 남겼다. 사람은 Coordinator가 merge해도 된다고 보고한 뒤에야 검사 실패를 볼 수 있었다. 이 스킬은 다른 저장소에서도 쓴다. 그래서 검사가 있는 저장소와 없는 저장소를 모두 다뤄야 한다.

gh 2.107.0에서 이 저장소의 PR로 확인한 동작은 아래와 같다.

- 검사가 없는 PR #66에서 `gh pr checks 66`과 `gh pr checks 66 --watch`는 모두 `no checks reported on the 'ldc6721/issue-64' branch`를 출력하고 exit 1로 끝난다. PR을 만든 직후에는 검사가 있는 저장소에서도 아직 검사가 등록되지 않았을 수 있다. 그래서 이 출력 한 번으로는 검사가 없다고 판단할 수 없다.
- 검사가 있는 PR #69에서 `gh pr checks 69 --json name,state,bucket,link,workflow`는 `verify` 검사 하나를 `bucket` `pass`로 보여 준다. `link`는 `https://github.com/ldc6721/orca-agent-harness/actions/runs/<run-id>/job/<job-id>` 형식이다.
- `gh pr checks --help`에 따르면 `bucket`은 `pass`, `fail`, `pending`, `skipping`, `cancel` 중 하나다. 대기 중인 검사가 있으면 exit 8로 끝난다.

## Decision

- PR을 만든 뒤와 commit을 더해 push한 뒤마다 Coordinator가 PR의 검사 결과를 확인한다. `최종 리뷰`는 검사가 모두 통과했거나 검사가 없다고 확인한 뒤에 남긴다. 완료 기준에도 이 항목을 넣는다.
- `gh pr checks <PR>`이 `no checks reported`를 출력하면 10초마다 다시 실행한다. PR을 만들거나 push한 때부터 2분 안에 검사가 나오지 않으면 검사가 없는 것으로 본다. 이때 `최종 리뷰`의 맨 끝 `<details>`에 `Skipped: CI. <reason>.`을 기록한다. 인증 오류나 네트워크 오류는 검사가 없다는 근거로 쓰지 않는다. 2분이 지나도 계속되면 `멈춤` 보고를 남긴다.
- 결과를 읽기 전에 PR의 `headRefOid`가 로컬 `HEAD`와 같은지 확인한다. push 직후 PR이 아직 이전 commit을 가리키면 이전 commit의 검사 결과를 읽기 때문이다.
- `gh pr checks <PR> --watch`로 모든 검사가 끝날 때까지 기다린다. Agent의 명령 시간 제한으로 끊기면 다시 실행한다. `--watch`가 없는 gh에서는 30초마다 다시 확인한다.
- workflow가 여럿이면 일부 검사만 등록된 채 `--watch`가 끝날 수 있다. 그래서 기다림이 끝나면 `gh pr checks <PR>`을 한 번 더 실행하고, 새로 등록된 검사가 `pending`이면 다시 기다린다.
- `bucket`이 `pass` 또는 `skipping`이면 통과다. `fail` 또는 `cancel`이면 실패다. GitHub Actions 검사의 실패 로그는 `link`의 run id로 `gh run view <run-id> --log-failed`를 실행해 읽는다.
- 이번 변경이 원인인 실패는 고쳐서 commit하고, 전체 검증을 통과시킨 뒤 push하고, 처음부터 다시 확인한다. 한 번 push한 브랜치를 rebase하지 않는 규칙(ADR 12)과 독립 리뷰를 PR마다 한 번만 하는 규칙([45-independent-review-before-push](45-independent-review-before-push.md))은 그대로 둔다.
- 이번 변경과 관계없는 실패, 원인을 판단할 수 없는 실패, 고칠 수 없는 실패는 `멈춤` 보고로 넘긴다. `이유`에 검사 이름, run 링크, 실패 로그 요약을 쓴다. `최종 리뷰`는 남기지 않는다.
- 이때 이전 push에서 남긴 `최종 리뷰` 댓글이 있으면 맨 위에 이 commit의 검사가 실패해 멈췄다는 줄과 `멈춤` 댓글 링크를 넣는다. 옛 댓글의 검사 통과 기록을 보고 사람이 merge하지 않게 하기 위해서다.
- 이번 변경과 관계없는 일시 실패로 보이면 `멈춤` 전에 검사를 한 번 다시 실행할 수 있다. pstack Babysit playbook의 "Flake earns one fresh build"와 같다. 다시 실행해도 실패하면 `멈춤` 보고를 남긴다.
- 검사를 다시 실행해서 통과해도 처음 실패를 해결한 것으로 보고하지 않는다. 다시 실행했으면 그 사실과 이유, 처음 실패 내용을 `최종 리뷰`의 `<details>`와 `남은 위험`에 쓴다.
- `최종 리뷰`의 맨 끝 `<details>`에 확인한 commit과 검사마다 이름과 결과를 적는다. 검사가 없었으면 `Skipped: CI` 사유를 적는다.
- pstack playbook의 CI 단계(예: Babysit playbook의 CI 처리)도 이 절차를 따른다.

이 결정은 ADR 12의 "CI 단계는 계속 `Skipped:` 한 줄로 넘긴다"만 바꾼다. ADR 12의 다른 결정은 그대로이므로 ADR 12의 `superseded_by`는 `null`로 둔다.

## Consequences

- 검사가 없는 저장소에서는 PR을 만들 때와 push할 때마다 Coordinator가 최대 2분을 더 기다린다. 그 밖에 바뀌는 것은 `Skipped: CI` 기록뿐이다.
- PR을 만들거나 push한 뒤 2분이 지나서 등록되는 검사는 놓친다. 이때 `최종 리뷰`에는 `Skipped: CI`가 남는다.
- CI가 오래 걸리면 그 시간만큼 Coordinator 세션이 기다린다. 끝나지 않는 검사를 기다리는 상한은 정하지 않았다.
- 실패 원인이 이번 변경인지는 Coordinator가 로그를 읽고 판단한다. 판단할 수 없으면 멈추므로 사람의 판단이 필요한 경우가 늘 수 있다.
- branch protection은 여전히 없다. 검사가 실패해도 merge를 막지 않는다. 사람은 `최종 리뷰`의 검사 결과를 보고 merge를 판단한다.
- 새 절차는 merge 후 `npx skills update orca-agent-harness -g`로 설치본을 갱신해야 Coordinator에 적용된다.
- 확인하지 않음: 실패한 검사에서 `gh run view <run-id> --log-failed`로 로그를 읽는 흐름. `--watch`나 `--json`이 없는 오래된 gh(예: 2.4.0)에서 `gh pr checks`의 출력과 종료 코드.
