---
title: Issue 작성 규칙을 정한 조사
summary: Issue 작성 규칙을 정한 조사, 섹션 비교, 출처 URL, GitHub Project 명령 확인
issue: "8"
kind: rule
paths: [skills/orca-agent-harness/templates/ISSUE-WRITING.md, .github/ISSUE-WRITING.md, .github/ISSUE_TEMPLATE/task.md]
updated: 2026-12-11
sources: ["#8",
  "https://github.com/facebook/react/tree/main/.github/ISSUE_TEMPLATE",
  "https://github.com/pytorch/pytorch/tree/main/.github/ISSUE_TEMPLATE",
  "https://github.com/facebook/docusaurus/tree/main/.github/ISSUE_TEMPLATE",
  "https://github.com/kubernetes/kubernetes/tree/master/.github/ISSUE_TEMPLATE",
  "https://github.com/golang/go/tree/master/.github/ISSUE_TEMPLATE",
  "https://github.com/openai/codex/tree/main/.github/ISSUE_TEMPLATE",
  "https://github.com/anthropics/claude-code/tree/main/.github/ISSUE_TEMPLATE",
  "https://github.com/reactjs/rfcs/blob/main/0000-template.md",
  "https://github.com/rust-lang/rfcs/blob/main/0000-template.md",
  "https://github.com/kubernetes/enhancements/blob/master/keps/NNNN-kep-template/README.md",
  "https://github.com/golang/proposal/blob/master/design/TEMPLATE.md",
  "https://docs.github.com/en/copilot/tutorials/cloud-agent/get-the-best-results"]
related: [8-copy-issue-writing-rules, INTERNAL-agents-md-porting]
tags: [issue]
---

# Issue 작성 규칙을 정한 조사

`ISSUE-WRITING.md`의 섹션과 규칙은 아래 조사로 정했다. 2026-12-10에 처음 조사했고, 2026-12-11에 `gh api`로 파일을 다시 읽어 확인했다. 다시 확인하지 않은 내용은 따로 표시한다.

## 큰 repo의 Issue 템플릿

템플릿은 모두 `.github/ISSUE_TEMPLATE/`에 있다. 아래는 2026-12-11에 읽은 파일 목록이다. `config.yml`은 뺐다.

| repo | 템플릿 파일 |
|---|---|
| [facebook/react](https://github.com/facebook/react/tree/main/.github/ISSUE_TEMPLATE) | `bug_report.md`, `compiler_bug_report.yml`, `devtools_bug_report.yml` |
| [pytorch/pytorch](https://github.com/pytorch/pytorch/tree/main/.github/ISSUE_TEMPLATE) | `bug-report.yml`, `feature-request.yml`, `documentation.yml`, `pt2-bug-report.yml`, `deprecation.yml`, `release-feature-request.yml`, `blank.md`, `ci-sev.md`, `disable-autorevert.md`, `disable-ci-jobs.md` |
| [facebook/docusaurus](https://github.com/facebook/docusaurus/tree/main/.github/ISSUE_TEMPLATE) | `bug.yml`, `feature.yml`, `proposal.yml`, `documentation.yml` |
| [kubernetes/kubernetes](https://github.com/kubernetes/kubernetes/tree/master/.github/ISSUE_TEMPLATE) | `bug-report.yaml`, `enhancement.yaml`, `failing-test.yaml`, `flaking-test.yaml` |
| [golang/go](https://github.com/golang/go/tree/master/.github/ISSUE_TEMPLATE) | `00-bug.yml`, `10-proposal.yml`, `11-language-change.yml`, `01-pkgsite.yml`, `02-pkgsite-removal.yml`, `03-gopls.yml`, `04-vuln.yml`, `12-telemetry.yml` |
| [openai/codex](https://github.com/openai/codex/tree/main/.github/ISSUE_TEMPLATE) | `4-bug-report.yml`, `5-feature-request.yml`, `1-codex-app.yml`, `2-extension.yml`, `3-cli.yml`, `6-docs-issue.yml` |
| [anthropics/claude-code](https://github.com/anthropics/claude-code/tree/main/.github/ISSUE_TEMPLATE) | `bug_report.yml`, `feature_request.yml`, `documentation.yml`, `github_connection.yml`, `model_behavior.yml` |

- 확인함: 템플릿은 외부 사용자가 버그, 기능 요청, 문서 문제를 접수하는 용도다. 파일 이름이 그 종류를 나타낸다.
- 확인함: 7개 repo가 모두 GitHub Issue Forms(`.yml`, `.yaml`)를 쓴다. react와 pytorch는 Markdown 템플릿도 함께 쓴다.
- 확인함: 7개 repo의 템플릿 파일 전체에서 `acceptance`, `done when`, `definition of done`을 찾으면 0건이다. 인수조건 필드가 없다.
- 다시 확인하지 않음: 모든 템플릿이 문제나 동기 필드를 필수로 둔다. 2026-12-10 조사의 결과다(#8 Problem).

## 설계 문서 템플릿

2026-12-11에 읽은 섹션 제목이다. KEP는 일부만 적는다.

| 문서 | 섹션 제목 |
|---|---|
| [React RFC](https://github.com/reactjs/rfcs/blob/main/0000-template.md) | Summary, Basic example, Motivation, Detailed design, Drawbacks, Alternatives, Adoption strategy, How we teach this, Unresolved questions |
| [Rust RFC](https://github.com/rust-lang/rfcs/blob/main/0000-template.md) | Summary, Motivation, Guide-level explanation, Reference-level explanation, Drawbacks, Rationale and alternatives, Prior art, Unresolved questions, Future possibilities |
| [Kubernetes KEP](https://github.com/kubernetes/enhancements/blob/master/keps/NNNN-kep-template/README.md) | Summary, Motivation (Goals, Non-Goals), Proposal, Design Details (Test Plan, Graduation Criteria), Drawbacks, Alternatives |
| [Go proposal](https://github.com/golang/proposal/blob/master/design/TEMPLATE.md) | Abstract, Background, Proposal, Rationale, Compatibility, Implementation, Open issues |

## GitHub Copilot 문서

[GitHub Copilot cloud agent 사용 안내](https://docs.github.com/en/copilot/tutorials/cloud-agent/get-the-best-results)는 Agent에게 맡길 Issue에 아래 내용을 쓰라고 한다. 예전 `.../coding-agent/...` 주소는 이 주소로 옮겨진다.

- 문제를 분명하게 설명한다.
- 완전한 인수조건을 쓴다. 문서는 이것을 "what a good solution looks like"라고 한다.
- 바꿀 파일을 알려 준다.

같은 문서는 요구사항이 모호하거나 끝이 열린 작업을 Agent에게 맡기지 말라고 한다.

## 섹션 비교

"대응 없음"은 위에서 읽은 섹션 제목이나 파일에 맞는 것이 없다는 뜻이다.

| 출처 | Problem | Acceptance Criteria | Constraints와 범위 밖 | 열린 질문 |
|---|---|---|---|---|
| Issue 템플릿 7개 | 문제나 동기 필드 (다시 확인하지 않음) | 대응 없음 (0건) | 확인하지 않음 | 확인하지 않음 |
| React RFC | Motivation | 대응 없음 | 대응 없음 | Unresolved questions |
| Rust RFC | Motivation | 대응 없음 | 대응 없음 | Unresolved questions |
| Kubernetes KEP | Motivation, Goals | Test Plan, Graduation Criteria | Non-Goals | 일부만 읽어 확인하지 않음 |
| Go proposal | Background | 대응 없음 | Compatibility | Open issues |
| Copilot 문서 | 문제 설명 | 완전한 인수조건 | 바꿀 파일 안내 | 모호한 작업은 맡기지 않는다 |

## 고른 것과 이유

- `## Problem`은 모든 출처에 있다. 설계 문서는 Motivation과 해결안(Proposal, Detailed design)을 다른 섹션으로 나눈다. 그래서 Problem에는 해결 방법을 쓰지 않고, 정해진 방법은 `## Constraints`에 쓴다.
- `## Acceptance Criteria`는 Issue 템플릿과 RFC에 없다. 그 문서들은 사람이 읽고 토론하는 데 쓴다. Coordinator는 혼자 작업하므로 Copilot 문서처럼 인수조건을 필수로 둔다. KEP의 Test Plan처럼 항목마다 확인 명령과 기대 결과를 쓴다.
- `## Constraints`의 범위 밖(Non-Goals)은 KEP에서 가져왔다. Copilot 문서의 바꿀 파일 안내는 별도 섹션 없이 Problem이나 Constraints에 쓴다.
- RFC와 Go proposal은 열린 질문을 섹션으로 남긴다. 사람이 검토하면서 답을 정하기 때문이다. Coordinator는 Issue를 받은 뒤 혼자 작업한다. 그래서 열린 질문 섹션을 두지 않고, 열린 질문이 남은 Issue는 dispatch하지 않는다.
- Drawbacks, Alternatives, Rationale은 가져오지 않았다. 설계를 검토하는 섹션이고, 설계는 Coordinator가 작업 중에 정한다.
- Issue Forms는 7개 repo가 모두 쓰지만 가져오지 않았다. Forms는 섹션 제목을 `###`로 만들어서 `scripts/check-issues.sh`의 `##` 검사와 맞지 않는다.

## GitHub Project 명령 확인

당시 `ISSUE-WRITING.md`에 있던 `gh api graphql` 명령을 2026-12-11에 gh 2.4.0으로 확인했다. #31에서 배포 지침의 Project 명령을 제거했다.

- 확인함: 이 gh에는 `gh project` 명령이 없다.
- 확인함: 1단계 query를 문서에 적힌 그대로 `ldc6721`, `3`으로 실행했다. Project id, Status 필드 id, option 5개(`Backlog`, `Ready`, `In progress`, `In review`, `Done`)가 나온다.
- 확인함: 2단계 `gh issue view 8 --json id --jq .id`가 Issue node id를 출력한다.
- 확인함: #8은 Project 3에 있고 Status가 `Backlog`다. #8 timeline에 2026-12-11 `added_to_project_v2` 기록이 있다.
- 확인함 (schema만): 3단계와 4단계의 mutation 이름, 입력 필드(`projectId`, `contentId`, `itemId`, `fieldId`, `value.singleSelectOptionId`), 결과 필드(`item`, `projectV2Item`)는 GraphQL introspection으로 확인했다. 문서의 3단계, 4단계 명령을 그대로 실행하지는 않았다.
