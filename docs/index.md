# 문서 인덱스

- [ADR 목차](ADR/README.md): 기술적 결정과 이유
- [wiki 목차](wiki/README.md): 구조, 규칙, 패턴, 사용 방법
- [README](../README.md): repo 소개와 빠른 시작

| 문서 | 종류 | 요약 |
|---|---|---|
| [wiki/INTERNAL-orca-dev-environment.md](wiki/INTERNAL-orca-dev-environment.md) | wiki | orca-agent-harness Orca 개발 환경의 구성과 흐름 |
| [wiki/INTERNAL-agents-md-porting.md](wiki/INTERNAL-agents-md-porting.md) | wiki | 다른 저장소에서 Coordinator 스킬 사용하기 |
| [wiki/8-issue-writing-research.md](wiki/8-issue-writing-research.md) | wiki | Issue 작성 규칙을 정한 조사. Issue 템플릿, 설계 문서 템플릿, Copilot 문서 비교 |
| [ADR/INTERNAL-local-issues-and-claude-coordinator.md](ADR/INTERNAL-local-issues-and-claude-coordinator.md) | ADR | 로컬 Issue 파일과 Claude Coordinator (대체됨) |
| [ADR/INTERNAL-orca-workers-as-subagents.md](ADR/INTERNAL-orca-workers-as-subagents.md) | ADR | Orca Worker를 subagent로 사용 (대체됨) |
| [ADR/INTERNAL-pstack-skills-ported-to-orca.md](ADR/INTERNAL-pstack-skills-ported-to-orca.md) | ADR | pstack 스킬 선별 이식 (대체됨) |
| [ADR/INTERNAL-portable-harness-layout.md](ADR/INTERNAL-portable-harness-layout.md) | ADR | 이식 가능한 하네스 배치 (대체됨) |
| [ADR/INTERNAL-global-pstack-and-minimal-agents-md.md](ADR/INTERNAL-global-pstack-and-minimal-agents-md.md) | ADR | pstack 전역 설치와 최소 AGENTS.md |
| [ADR/INTERNAL-github-issue-workflow-and-docs-schema.md](ADR/INTERNAL-github-issue-workflow-and-docs-schema.md) | ADR | GitHub Issue 작업 흐름, 보고 규격, 문서 스키마 |
| [ADR/INTERNAL-dispatch-from-github-issues.md](ADR/INTERNAL-dispatch-from-github-issues.md) | ADR | dispatch 입력을 GitHub Issue로 바꿈 |
| [ADR/INTERNAL-stage-branch-and-versioning.md](ADR/INTERNAL-stage-branch-and-versioning.md) | ADR | stage 통합 브랜치, master 릴리스, VERSION (대체됨) |
| [ADR/INTERNAL-trunk-based-branching-and-tags.md](ADR/INTERNAL-trunk-based-branching-and-tags.md) | ADR | master 하나와 작업 브랜치, 태그로 릴리스 |
| [ADR/8-copy-issue-writing-rules.md](ADR/8-copy-issue-writing-rules.md) | ADR | Issue 작성 규칙 파일을 새 repo에도 복사 |
| [ADR/12-coordinator-opens-pr-from-ready-issues.md](ADR/12-coordinator-opens-pr-from-ready-issues.md) | ADR | Coordinator가 Ready Issue만 시작하고 PR까지 만든다 |
| [ADR/22-report-at-four-points.md](ADR/22-report-at-four-points.md) | ADR | 보고를 계획, 구현, 테스트, 최종 리뷰 네 번으로 나누고 큰 틀만 쓴다 |
| [ADR/24-split-reports-into-fixed-elements.md](ADR/24-split-reports-into-fixed-elements.md) | ADR | 보고를 정해진 요소로 나누고 빈 요소는 뺀다 |
| [ADR/26-set-issue-metadata-at-creation.md](ADR/26-set-issue-metadata-at-creation.md) | ADR | Issue를 만들 때 담당자, type, label, milestone, 관계를 정한다 |
| [ADR/27-user-skill.md](ADR/27-user-skill.md) | ADR | Codex와 Claude Code가 사용자 홈의 하네스 스킬을 공유한다 |
| [ADR/30-dispatch-requesting-agent.md](ADR/30-dispatch-requesting-agent.md) | ADR | dispatch를 실행한 Agent와 같은 종류의 Coordinator를 시작한다 |
| [ADR/33-dispatch-session-settings.md](ADR/33-dispatch-session-settings.md) | ADR | 같은 Agent로 dispatch할 때 현재 세션의 모델과 effort를 상속한다 |
| [ADR/31-external-issue-scheduling.md](ADR/31-external-issue-scheduling.md) | ADR | 작업 일정과 GitHub Project 관리를 외부에 맡긴다 |
| [ADR/35-resolve-rebase-conflicts.md](ADR/35-resolve-rebase-conflicts.md) | ADR | 첫 push 전 rebase 충돌 해결과 중단 기준 |
| [ADR/48-coordinator-skill.md](ADR/48-coordinator-skill.md) | ADR | 설치된 스킬로 Coordinator 절차를 직접 또는 dispatch로 호출 |
| [ADR/45-independent-review-before-push.md](ADR/45-independent-review-before-push.md) | ADR | push 전에 구현 의도를 모르는 Agent가 diff를 리뷰한다 |
| [ADR/49-coordinator-work-branch.md](ADR/49-coordinator-work-branch.md) | ADR | 실제 작업 위치에서 수정 전에 브랜치를 확인한다 |
