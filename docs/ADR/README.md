# ADR 목차

결정 하나당 한 문서다. 파일 이름은 `<issue-key>-<subject>.md`이고, frontmatter와 본문 형식은 `AGENTS.md`의 문서 절을 따른다.

<!-- docs-index:begin (scripts/docs-index.sh) -->
| 문서 | 결정 | 날짜 | 대체됨 |
|---|---|---|---|
| [INTERNAL-local-issues-and-claude-coordinator](INTERNAL-local-issues-and-claude-coordinator.md) | 로컬 Issue 파일과 Claude Coordinator | 2026-12-08 | INTERNAL-dispatch-from-github-issues |
| [INTERNAL-orca-workers-as-subagents](INTERNAL-orca-workers-as-subagents.md) | Orca Worker를 subagent로 사용 | 2026-12-08 | INTERNAL-global-pstack-and-minimal-agents-md |
| [INTERNAL-pstack-skills-ported-to-orca](INTERNAL-pstack-skills-ported-to-orca.md) | pstack 스킬을 선별해 Orca용으로 옮김 | 2026-12-08 | INTERNAL-global-pstack-and-minimal-agents-md |
| [INTERNAL-dispatch-from-github-issues](INTERNAL-dispatch-from-github-issues.md) | dispatch 입력을 로컬 Issue 파일에서 GitHub Issue로 바꿈 | 2026-12-09 | |
| [INTERNAL-github-issue-workflow-and-docs-schema](INTERNAL-github-issue-workflow-and-docs-schema.md) | GitHub Issue 기반 작업 흐름, 단계별 보고 규격, 문서 스키마 | 2026-12-09 | |
| [INTERNAL-global-pstack-and-minimal-agents-md](INTERNAL-global-pstack-and-minimal-agents-md.md) | pstack은 전역에, 새 repo에는 최소 AGENTS.md만 | 2026-12-09 | |
| [INTERNAL-portable-harness-layout](INTERNAL-portable-harness-layout.md) | 다른 repo로 옮길 수 있는 하네스 배치 | 2026-12-09 | INTERNAL-global-pstack-and-minimal-agents-md |
| [INTERNAL-stage-branch-and-versioning](INTERNAL-stage-branch-and-versioning.md) | stage 통합 브랜치, master 릴리스 브랜치, VERSION 파일 | 2026-12-09 | INTERNAL-trunk-based-branching-and-tags |
| [INTERNAL-trunk-based-branching-and-tags](INTERNAL-trunk-based-branching-and-tags.md) | master 하나와 작업 브랜치, 태그로 릴리스 | 2026-12-09 | |
| [12-coordinator-opens-pr-from-ready-issues](12-coordinator-opens-pr-from-ready-issues.md) | Coordinator가 Ready Issue만 시작하고 PR까지 만든다 | 2026-12-11 | |
| [8-copy-issue-writing-rules](8-copy-issue-writing-rules.md) | Issue 작성 규칙 파일을 새 repo에도 복사 | 2026-12-11 | |
| [22-report-at-four-points](22-report-at-four-points.md) | 보고를 계획, 구현, 테스트, 최종 리뷰 네 번으로 나누고 큰 틀만 쓴다 | 2026-12-15 | |
| [24-split-reports-into-fixed-elements](24-split-reports-into-fixed-elements.md) | 보고를 정해진 요소로 나누고 빈 요소는 뺀다 | 2026-12-15 | |
| [26-set-issue-metadata-at-creation](26-set-issue-metadata-at-creation.md) | Issue를 만들 때 담당자, type, label, milestone, 관계를 정한다 | 2026-12-15 | |
| [27-user-skill](27-user-skill.md) | Codex와 Claude Code가 사용자 홈의 하네스 스킬을 공유한다 | 2026-12-15 | 55-install-skill-with-skills-cli |
| [30-dispatch-requesting-agent](30-dispatch-requesting-agent.md) | dispatch를 실행한 Agent와 같은 종류의 Coordinator를 시작한다 | 2026-12-15 | |
| [31-external-issue-scheduling](31-external-issue-scheduling.md) | 작업 일정과 GitHub Project 관리를 외부에 맡긴다 | 2026-12-15 | |
| [33-dispatch-session-settings](33-dispatch-session-settings.md) | 같은 Agent로 dispatch할 때 현재 세션의 모델과 effort를 상속한다 | 2026-12-15 | |
| [35-resolve-rebase-conflicts](35-resolve-rebase-conflicts.md) | 첫 push 전 양립 가능한 rebase 충돌은 Coordinator가 해결한다 | 2026-12-15 | |
| [45-independent-review-before-push](45-independent-review-before-push.md) | push 전에 구현 의도를 모르는 Agent가 diff를 리뷰한다 | 2026-12-16 | |
| [46-generate-docs-index](46-generate-docs-index.md) | 문서 목차를 frontmatter에서 생성한다 | 2026-12-16 | |
| [48-coordinator-skill](48-coordinator-skill.md) | 설치된 스킬로 Coordinator 절차를 호출한다 | 2026-12-16 | |
| [49-coordinator-work-branch](49-coordinator-work-branch.md) | Coordinator가 수정 전에 작업 브랜치를 확인한다 | 2026-12-16 | |
| [55-install-skill-with-skills-cli](55-install-skill-with-skills-cli.md) | 하네스 스킬을 skills CLI로 설치하고 갱신한다 | 2026-12-16 | |
| [57-install-pstack-on-first-setup](57-install-pstack-on-first-setup.md) | 초기 설정에서 pstack이 비어 있는 환경만 준비한다 | 2026-12-17 | |
| [63-delegate-pstack-implementation](63-delegate-pstack-implementation.md) | pstack playbook이 요구하는 구현 위임을 절차가 명시적으로 요청한다 | 2026-12-17 | |
| [67-run-verify-in-github-actions](67-run-verify-in-github-actions.md) | GitHub Actions에서 scripts/verify.sh를 실행하고 CI에서는 ShellCheck를 필수로 한다 | 2026-12-17 | |
| [68-check-pr-ci-before-final-review](68-check-pr-ci-before-final-review.md) | Coordinator가 PR 검사 결과를 확인한 뒤 최종 리뷰를 남긴다 | 2026-12-17 | |
| [71-run-fast-checks-per-unit](71-run-fast-checks-per-unit.md) | Coordinator가 구현 단위마다 빠른 검사를 실행하고 git hook을 건너뛰지 않는다 | 2026-12-17 | |
| [73-harness-pr-format-over-pstack](73-harness-pr-format-over-pstack.md) | PR 제목과 본문 형식은 pstack보다 하네스 규칙이 우선한다 | 2026-12-18 | |
| [74-docs-rules-follow-repo-guidelines](74-docs-rules-follow-repo-guidelines.md) | 문서 목차와 frontmatter 규칙은 저장소 지침을 먼저 따른다 | 2026-12-18 | |
| [87-protect-master-with-ruleset](87-protect-master-with-ruleset.md) | master를 GitHub ruleset으로 보호한다 | 2026-12-18 | |
<!-- docs-index:end -->
