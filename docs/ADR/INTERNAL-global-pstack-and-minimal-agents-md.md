---
title: pstack은 전역에, 새 repo에는 최소 AGENTS.md만
issue: "INTERNAL"
date: 2026-12-09
supersedes: [INTERNAL-orca-workers-as-subagents, INTERNAL-pstack-skills-ported-to-orca, INTERNAL-portable-harness-layout]
superseded_by: null
---

# pstack은 전역에, 새 repo에는 최소 AGENTS.md만

## Context

INTERNAL-orca-workers-as-subagents, INTERNAL-pstack-skills-ported-to-orca, INTERNAL-portable-harness-layout 구조는 동작했지만(Issue #1, #2) 복잡했다. Orca Worker spec, 시작 스크립트, kind 규칙, 하네스 파일 여러 개를 대상 repo에 설치해야 했다. pstack도 `interrogate` 하나만 Orca용으로 옮겨져 있었다.

조사 결과(2026-12-09):

- pstack은 Claude Code용 배포본 `harness/pstack/claude-code`(cursor/plugins `e8c120c`, v0.15.51, 스킬 60개, agent 2개)과 어댑터 `docs/harness/claude-code.md`를 공식으로 제공한다. Codex용 배포본은 없다.
- Codex 0.174.0은 `~/.agents/skills/`를 전역 스킬 폴더(`r0`)로 읽는다. symlink로 연결한 스킬도 읽는다.
- Claude Code 2.1.337은 로컬 디렉터리 marketplace에서 user scope 플러그인을 설치할 수 있다.

## Decision

- 역할을 셋으로 나눈다.
  - 머신 전역: pstack. `scripts/install-pstack.sh`가 배포본을 수정하지 않고 `~/.agents/plugins/pstack`에 둔다. Codex에는 `~/.agents/skills/<name>` 링크로, Claude Code에는 user 플러그인 `pstack@agents-local`로 연결한다. 두 Agent가 같은 사본을 쓴다.
  - 새 repo: `templates/AGENTS.md` 하나만 복사한다. 내용은 pstack 사용 방법, 규칙, 완료 보고, 지식 기록뿐이다.
  - onboard: Orca 개발 환경(Issue 파일, dispatch, verify, harness-check, pstack 설치 스크립트)과 기록.
- Orca Worker를 쓰지 않는다. 한 세션이 지금 worktree에서 끝낸다. pstack이 subagent를 요구하면 Agent 자체 기능을 쓴다(Claude Code는 어댑터의 `Agent` 도구).
- onboard의 AGENTS.md는 onboard 전용 절 + `templates/AGENTS.md`와 같은 harness 블록이다. `harness-check.sh`가 두 블록이 같은지 검사한다. 그래서 onboard에서 시험한 지침이 새 repo에 가는 지침과 같다.
- `.harness/coordinator.md`, `start-worker.sh`, `worker-spec.md`, `install-harness.sh`, Orca용 `interrogate`를 지운다.

## Consequences

- 확인됨: `install-pstack.sh` 실행 뒤 onboard와 무관한 빈 폴더에서
  - Claude Code headless 세션에 `pstack:poteto-agent`, `pstack:comment-sicko`, `pstack:setup-pstack`이 보인다. 나머지 59개는 `disable-model-invocation: true`라서 목록에 없고, AGENTS.md가 `SKILL.md`를 직접 읽게 한다.
  - Codex 세션 로그에 `~/.agents/skills`의 63개(pstack 60 + 기존 3) 스킬이 모두 나온다.
- 확인하지 않음: AGENTS.md만 있는 repo에서 Coordinator가 poteto-mode를 실제로 따르는지. 다음 Issue로 확인한다.
- 확인하지 않음: Codex가 pstack의 Cursor 전용 단계(`Task` subagent 등)를 어떻게 처리하는지. AGENTS.md는 "같은 기능으로 하고, 없으면 Skipped 한 줄"로만 정했다.
- Codex는 `disable-model-invocation`을 따르지 않는 것으로 보인다. 60개 스킬 설명이 모두 Codex 컨텍스트에 들어간다.
- 이 머신의 Codex 설정 모델 `gpt-5.5`는 ChatGPT 계정에서 거부된다. 확인할 때는 `-m gpt-6-luna`로 실행했다. 설정은 바꾸지 않았다.
- 역할별 모델 파일 `~/.claude/rules/pstack-models.md`는 아직 없다. pstack 기본값을 쓴다.
