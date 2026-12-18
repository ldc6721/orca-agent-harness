# 문서 인덱스

- [ADR 목차](ADR/README.md): 기술적 결정과 이유
- [wiki 목차](wiki/README.md): 구조, 규칙, 패턴, 사용 방법
- [README](../README.md): repo 소개와 빠른 시작

<!-- docs-index:begin (scripts/docs-index.sh) -->
| 문서 | 종류 | 요약 |
|---|---|---|
| [wiki/8-issue-writing-research.md](wiki/8-issue-writing-research.md) | wiki | Issue 작성 규칙을 정한 조사, 섹션 비교, 출처 URL, GitHub Project 명령 확인 |
| [wiki/INTERNAL-agents-md-porting.md](wiki/INTERNAL-agents-md-porting.md) | wiki | Coordinator 직접 호출, 대상 저장소 준비, 선택 pstack 설치 |
| [wiki/INTERNAL-orca-dev-environment.md](wiki/INTERNAL-orca-dev-environment.md) | wiki | orca-agent-harness 구성 요소, Issue dispatch 흐름, 검사 스크립트, `check-issues.sh`의 한계 |
| [ADR/INTERNAL-local-issues-and-claude-coordinator.md](ADR/INTERNAL-local-issues-and-claude-coordinator.md) | ADR | 로컬 Issue 파일과 Claude Coordinator (대체됨) |
| [ADR/INTERNAL-orca-workers-as-subagents.md](ADR/INTERNAL-orca-workers-as-subagents.md) | ADR | Orca Worker를 subagent로 사용 (대체됨) |
| [ADR/INTERNAL-pstack-skills-ported-to-orca.md](ADR/INTERNAL-pstack-skills-ported-to-orca.md) | ADR | pstack 스킬을 선별해 Orca용으로 옮김 (대체됨) |
| [ADR/INTERNAL-dispatch-from-github-issues.md](ADR/INTERNAL-dispatch-from-github-issues.md) | ADR | dispatch 입력을 로컬 Issue 파일에서 GitHub Issue로 바꿈 |
| [ADR/INTERNAL-github-issue-workflow-and-docs-schema.md](ADR/INTERNAL-github-issue-workflow-and-docs-schema.md) | ADR | GitHub Issue 기반 작업 흐름, 단계별 보고 규격, 문서 스키마 |
| [ADR/INTERNAL-global-pstack-and-minimal-agents-md.md](ADR/INTERNAL-global-pstack-and-minimal-agents-md.md) | ADR | pstack은 전역에, 새 repo에는 최소 AGENTS.md만 |
| [ADR/INTERNAL-portable-harness-layout.md](ADR/INTERNAL-portable-harness-layout.md) | ADR | 다른 repo로 옮길 수 있는 하네스 배치 (대체됨) |
| [ADR/INTERNAL-stage-branch-and-versioning.md](ADR/INTERNAL-stage-branch-and-versioning.md) | ADR | stage 통합 브랜치, master 릴리스 브랜치, VERSION 파일 (대체됨) |
| [ADR/INTERNAL-trunk-based-branching-and-tags.md](ADR/INTERNAL-trunk-based-branching-and-tags.md) | ADR | master 하나와 작업 브랜치, 태그로 릴리스 |
| [ADR/12-coordinator-opens-pr-from-ready-issues.md](ADR/12-coordinator-opens-pr-from-ready-issues.md) | ADR | Coordinator가 Ready Issue만 시작하고 PR까지 만든다 |
| [ADR/8-copy-issue-writing-rules.md](ADR/8-copy-issue-writing-rules.md) | ADR | Issue 작성 규칙 파일을 새 repo에도 복사 |
| [ADR/22-report-at-four-points.md](ADR/22-report-at-four-points.md) | ADR | 보고를 계획, 구현, 테스트, 최종 리뷰 네 번으로 나누고 큰 틀만 쓴다 |
| [ADR/24-split-reports-into-fixed-elements.md](ADR/24-split-reports-into-fixed-elements.md) | ADR | 보고를 정해진 요소로 나누고 빈 요소는 뺀다 |
| [ADR/26-set-issue-metadata-at-creation.md](ADR/26-set-issue-metadata-at-creation.md) | ADR | Issue를 만들 때 담당자, type, label, milestone, 관계를 정한다 |
| [ADR/27-user-skill.md](ADR/27-user-skill.md) | ADR | Codex와 Claude Code가 사용자 홈의 하네스 스킬을 공유한다 (대체됨) |
| [ADR/30-dispatch-requesting-agent.md](ADR/30-dispatch-requesting-agent.md) | ADR | dispatch를 실행한 Agent와 같은 종류의 Coordinator를 시작한다 |
| [ADR/31-external-issue-scheduling.md](ADR/31-external-issue-scheduling.md) | ADR | 작업 일정과 GitHub Project 관리를 외부에 맡긴다 |
| [ADR/33-dispatch-session-settings.md](ADR/33-dispatch-session-settings.md) | ADR | 같은 Agent로 dispatch할 때 현재 세션의 모델과 effort를 상속한다 |
| [ADR/35-resolve-rebase-conflicts.md](ADR/35-resolve-rebase-conflicts.md) | ADR | 첫 push 전 양립 가능한 rebase 충돌은 Coordinator가 해결한다 |
| [ADR/45-independent-review-before-push.md](ADR/45-independent-review-before-push.md) | ADR | push 전에 구현 의도를 모르는 Agent가 diff를 리뷰한다 |
| [ADR/46-generate-docs-index.md](ADR/46-generate-docs-index.md) | ADR | 문서 목차를 frontmatter에서 생성한다 |
| [ADR/48-coordinator-skill.md](ADR/48-coordinator-skill.md) | ADR | 설치된 스킬로 Coordinator 절차를 호출한다 |
| [ADR/49-coordinator-work-branch.md](ADR/49-coordinator-work-branch.md) | ADR | Coordinator가 수정 전에 작업 브랜치를 확인한다 |
| [ADR/55-install-skill-with-skills-cli.md](ADR/55-install-skill-with-skills-cli.md) | ADR | 하네스 스킬을 skills CLI로 설치하고 갱신한다 |
| [ADR/57-install-pstack-on-first-setup.md](ADR/57-install-pstack-on-first-setup.md) | ADR | 초기 설정에서 pstack이 비어 있는 환경만 준비한다 |
| [ADR/63-delegate-pstack-implementation.md](ADR/63-delegate-pstack-implementation.md) | ADR | pstack playbook이 요구하는 구현 위임을 절차가 명시적으로 요청한다 |
| [ADR/67-run-verify-in-github-actions.md](ADR/67-run-verify-in-github-actions.md) | ADR | GitHub Actions에서 scripts/verify.sh를 실행하고 CI에서는 ShellCheck를 필수로 한다 |
| [ADR/68-check-pr-ci-before-final-review.md](ADR/68-check-pr-ci-before-final-review.md) | ADR | Coordinator가 PR 검사 결과를 확인한 뒤 최종 리뷰를 남긴다 |
| [ADR/71-run-fast-checks-per-unit.md](ADR/71-run-fast-checks-per-unit.md) | ADR | Coordinator가 구현 단위마다 빠른 검사를 실행하고 git hook을 건너뛰지 않는다 |
| [ADR/73-harness-pr-format-over-pstack.md](ADR/73-harness-pr-format-over-pstack.md) | ADR | PR 제목과 본문 형식은 pstack보다 하네스 규칙이 우선한다 |
| [ADR/74-docs-rules-follow-repo-guidelines.md](ADR/74-docs-rules-follow-repo-guidelines.md) | ADR | 문서 목차와 frontmatter 규칙은 저장소 지침을 먼저 따른다 |
| [ADR/87-protect-master-with-ruleset.md](ADR/87-protect-master-with-ruleset.md) | ADR | master를 GitHub ruleset으로 보호한다 |
<!-- docs-index:end -->
