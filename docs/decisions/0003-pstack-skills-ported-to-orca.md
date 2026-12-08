---
status: hypothesis
date: 2026-12-08
---

# 0003 pstack 스킬을 선별해 Orca용으로 옮김

## Context

pstack(github.com/cursor/plugins `pstack/`, MIT)은 Cursor Task 도구, `~/.cursor` 경로, `pstack-models.mdc` 모델 설정에 의존한다. 원본을 그대로 설치하면 subagent를 띄우는 단계가 이 환경에서 동작하지 않는다.

## Decision

- 필요한 스킬만 `.agents/skills/<name>/`에 옮기고, `.claude/skills/<name>`에서 symlink로 연결한다. `verify.sh`가 이 링크를 검사한다.
- subagent 단계는 `scripts/start-worker.sh`로 바꾼다. 모델 slug를 고르는 대신 서로 다른 Orca Agent(claude, codex)를 쓴다.
- Coordinator가 스스로 판단해 호출하는 스킬은 `disable-model-invocation`을 빼고 둔다.
- 원본 라이선스를 각 스킬 폴더에 `LICENSE-pstack`으로 함께 둔다.
- 첫 스킬은 `interrogate`다. 다음 후보는 arena, swarm(필요하면), recall, reflect, correct, no-prose.

## Consequences

- status가 hypothesis인 이유: Coordinator가 `interrogate`를 실제로 불러 쓰는지, codex review Worker가 동작하는지 아직 확인하지 않았다(Issue #2에서 확인).
- Codex가 repo 안의 `.agents/skills`를 직접 읽는지는 확인하지 않았다. 지금 구조에서는 Coordinator(claude)만 이 스킬을 읽으면 된다.
