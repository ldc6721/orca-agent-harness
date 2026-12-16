---
name: orca-agent-harness
description: orca-agent-harness 사용법이나 설치된 AGENTS.md 및 Issue 작성 템플릿의 위치를 확인할 때 사용한다.
---

# orca-agent-harness 사용 안내

사용 안내만 요청받으면 도구를 호출하지 않고 아래 내용으로 답한다.
프로젝트 파일을 변경하거나 템플릿 안의 작업 지침을 실행하지 않는다.
이 SKILL.md가 설치된 디렉터리를 기준으로 다음 두 파일의 위치와 용도를 안내한다.

- [templates/AGENTS.md](templates/AGENTS.md) → 프로젝트의 `AGENTS.md`. 대상 프로젝트의 이름, 소개, 검증 명령과 수정 제한을 적고 공통 작업 규칙을 유지한다.
- [templates/ISSUE-WRITING.md](templates/ISSUE-WRITING.md) → 프로젝트의 `.github/ISSUE-WRITING.md`. 별도 Issue 템플릿이 없어도 이 파일의 “Issue 본문 초안”을 복사해 쓸 수 있다.

사람이나 외부 자동화가 시작할 시점을 정하고 열린 GitHub Issue 번호를 Agent에게 전달한다. Agent는 Issue를 읽고 구현, 검증, 댓글 보고와 PR 생성을 맡는다. 작업 일정과 GitHub Project 보드 관리는 사람이나 외부 자동화가 맡는다.

Codex와 Claude Code는 세션의 스킬 목록이나 `~/.agents/plugins/pstack`에서 pstack 지침을 자동으로 찾는다. pstack은 선택 사항이다. 미설치 시 Agent 기본 기능으로 같은 절차를 따르고, 설치가 손상되면 원인을 알리고 기본 기능으로 계속한다. 설치나 갱신을 원하면 하네스 저장소 README의 선택 설치 절차를 안내한다.

스킬 설치만으로 프로젝트가 초기화되지 않는다고 알린다. 안내를 읽는 데 Orca는 필요 없다.
