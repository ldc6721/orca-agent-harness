# wiki 목차

주제 하나당 한 문서다. 코드 작업 전에 바꿀 경로와 각 문서의 `paths`를 맞춰 보고 관련 문서를 읽는다.

<!-- docs-index:begin (scripts/docs-index.sh) -->
| 문서 | 종류 | 내용 | paths |
|---|---|---|---|
| [8-issue-writing-research](8-issue-writing-research.md) | rule | Issue 작성 규칙을 정한 조사, 섹션 비교, 출처 URL, GitHub Project 명령 확인 | `templates/ISSUE-WRITING.md`, `.github/ISSUE-WRITING.md`, `.github/ISSUE_TEMPLATE/task.md` |
| [INTERNAL-agents-md-porting](INTERNAL-agents-md-porting.md) | guide | Coordinator 직접 호출, 대상 저장소 준비, 선택 pstack 설치 | `skills/orca-agent-harness/**`, `scripts/install-skill.sh`, `templates/AGENTS.md`, `templates/ISSUE-WRITING.md`, `.github/ISSUE-WRITING.md`, `scripts/install-pstack.sh`, `scripts/check-docs.sh` |
| [INTERNAL-orca-dev-environment](INTERNAL-orca-dev-environment.md) | architecture | orca-agent-harness 구성 요소, Issue dispatch 흐름, 검사 스크립트, `check-issues.sh`의 한계 | `scripts/**`, `.harness/**`, `.github/**`, `AGENTS.md`, `templates/AGENTS.md`, `skills/orca-agent-harness/**` |
<!-- docs-index:end -->
