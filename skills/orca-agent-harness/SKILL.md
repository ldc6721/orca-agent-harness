---
name: orca-agent-harness
description: 열린 GitHub Issue 번호와 함께 명시적으로 호출되면 현재 작업 위치에서 Coordinator 절차를 수행한다. 인수조건 검증, Issue 댓글 보고, rebase와 PR 생성을 처리하며, 사용법이나 템플릿 위치도 안내한다.
---

# orca-agent-harness

## Issue 번호로 명시적으로 호출한 경우

1. 이 파일과 같은 설치 디렉터리의 [Coordinator 절차](references/coordinator.md)를 끝까지 읽는다. 파일이 없거나, 비어 있거나, 읽을 수 없으면 경로와 이유를 사용자에게 알리고 구현과 PR 작업을 시작하기 전에 멈춘다.
2. 전달받은 Issue 번호로 절차를 수행한다. 현재 작업 위치에 적용되는 `AGENTS.md`, `CLAUDE.md` 등 저장소 자체 지침을 함께 따른다. 기존 작업 위치를 사용한다. Orca worktree와 Agent 세션은 dispatch의 책임이다.

## 사용 안내 또는 Issue 번호 없는 호출

작업을 시작하려면 현재 작업 위치의 Agent 세션에서 Issue 번호를 넘긴다.

- Codex: `$orca-agent-harness 42`
- Claude Code: `/orca-agent-harness 42`

두 Agent 모두 일반 입력으로도 스킬 이름과 번호를 명시할 수 있다. 예를 들어 “설치된 orca-agent-harness 스킬로 GitHub issue #42를 처리해”라고 요청한다. 스킬을 찾거나 읽을 수 없으면 이유를 알리고 작업을 멈춘다.

프로젝트에 템플릿을 복사할 필요는 없다. 프로젝트 자체 지침이나 Issue 작성 규칙이 필요하면 이 파일과 같은 설치 디렉터리의 [AGENTS.md 예시](templates/AGENTS.md)와 [Issue 작성 규칙](templates/ISSUE-WRITING.md)을 안내한다.
