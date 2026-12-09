---
title: pstack 스킬을 선별해 Orca용으로 옮김
issue: "INTERNAL"
date: 2026-12-08
supersedes: []
superseded_by: INTERNAL-global-pstack-and-minimal-agents-md
---

# pstack 스킬을 선별해 Orca용으로 옮김

## Context

pstack(github.com/cursor/plugins `pstack/`, MIT)은 Cursor Task 도구, `~/.cursor` 경로, `pstack-models.mdc` 모델 설정에 의존한다. 원본을 그대로 설치하면 subagent를 띄우는 단계가 이 환경에서 동작하지 않는다.

## Decision

- 필요한 스킬만 `.agents/skills/<name>/`에 옮기고, `.claude/skills/<name>`에서 symlink로 연결한다. `verify.sh`가 이 링크를 검사한다.
- subagent 단계는 `scripts/start-worker.sh`로 바꾼다. 모델 slug를 고르는 대신 서로 다른 Orca Agent(claude, codex)를 쓴다.
- Coordinator가 스스로 판단해 호출하는 스킬은 `disable-model-invocation`을 빼고 둔다.
- 원본 라이선스를 각 스킬 폴더에 `LICENSE-pstack`으로 함께 둔다.
- 첫 스킬은 `interrogate`다. 다음 후보는 arena, swarm(필요하면), recall, reflect, correct, no-prose.

## Consequences

- 확인됨(Issue #2): Coordinator가 `interrogate` 절차를 따랐다. 서로 다른 Agent(claude, codex) 검토자 2명을 동시에 시작했고, 보고된 결함을 직접 재현해서 판정했다. CommonMark상 올바른 동작 1건은 버리고, 원인이 같은 2건은 하나로 합쳤다. codex 검토자도 정상 동작했다.
- 확인됨: Claude Code는 `.claude/skills/interrogate` 링크를 프로젝트 스킬로 인식한다(세션 스킬 목록에 나타남).
- 주의: Coordinator는 Skill 도구로 스킬을 불러오지 않았다. AGENTS.md가 가리키는 `SKILL.md`를 직접 읽고 따랐다. 스킬 설명만 보고 자동으로 불려 오는지는 확인하지 않았다. 지금은 AGENTS.md의 경로 안내가 그 역할을 한다.
- 확인하지 않음: Codex가 repo 안의 `.agents/skills`를 직접 읽는지. 지금 구조에서는 Coordinator(claude)만 이 스킬을 읽으면 된다.
