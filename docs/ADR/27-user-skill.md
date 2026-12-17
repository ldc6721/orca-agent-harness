---
title: Codex와 Claude Code가 사용자 홈의 하네스 스킬을 공유한다
issue: "27"
date: 2026-12-15
supersedes: []
superseded_by: 55-install-skill-with-skills-cli
related: [INTERNAL-agents-md-porting]
---

# Codex와 Claude Code가 사용자 홈의 하네스 스킬을 공유한다

## Context

여러 프로젝트에서 같은 안내와 템플릿을 쓰려면 원본 저장소를 따로 유지해야 했다. 두 에이전트에 각각 복사하면 서로 다른 버전을 읽을 수 있다.

## Decision

GitHub 압축 파일에서 설치할 때 `SKILL.md`와 기존 `templates/`의 두 파일을 사용자 홈의 Codex 스킬 디렉터리에 모은다. Claude Code의 스킬 디렉터리에는 그 위치로 연결되는 심볼릭 링크를 만든다.

## Consequences

설치 후 압축을 푼 디렉터리를 지워도 두 에이전트에서 안내를 읽을 수 있다. 심볼릭 링크를 만들 수 있는 환경이 필요하다. 기존 설치를 교체하거나 대상 프로젝트를 초기화하는 작업은 포함하지 않는다.
