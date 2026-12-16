---
title: 하네스 스킬을 skills CLI로 설치하고 갱신한다
issue: "55"
date: 2026-12-16
supersedes: [27-user-skill]
superseded_by: null
related: [48-coordinator-skill, 8-copy-issue-writing-rules, INTERNAL-agents-md-porting]
---

# 하네스 스킬을 skills CLI로 설치하고 갱신한다

## Context

`scripts/install-skill.sh`는 설치 경로가 이미 있으면 중단했다. 그래서 설치본을 갱신할 수 없었고, #45와 #49가 merge된 뒤에도 설치본은 옛 절차로 남았다.

`skills` CLI(`npx skills`)는 비공개 저장소의 스킬도 설치하고 갱신한다. 이 CLI는 스킬 폴더만 복사한다. 스킬 폴더 밖의 `templates/`나 그 폴더를 가리키는 심볼릭 링크는 설치되지 않는다(1.11.0에서 확인).

## Decision

- `npx skills add`로 설치하고 `npx skills update`로 갱신한다. `scripts/install-skill.sh`는 지운다. 전용 스크립트에 갱신 기능을 더하면 CLI가 이미 하는 일을 따로 유지해야 한다.
- 템플릿 원본을 `skills/orca-agent-harness/templates/`로 옮긴다. 사본을 따로 두지 않으므로 원본과 설치본의 배치가 같다.
- 설치와 갱신은 기본 브랜치를 따른다. 태그를 지정하면 릴리스마다 설치 명령을 바꿔야 한다.
- `scripts/skill-test.sh`는 스킬 폴더만 복사해 문서의 상대 링크를 검사한다. `npx`를 실행하지 않으므로 네트워크 없이 검증할 수 있다.

두 Agent가 `~/.agents/skills/orca-agent-harness`를 함께 읽는 배치는 [27-user-skill](27-user-skill.md)과 같다. Claude Code는 심볼릭 링크로 읽는다.

## Consequences

- 설치와 갱신에 Node.js와 저장소 읽기 권한이 필요하다.
- 릴리스하지 않은 변경도 `master`에 merge하면 다음 설치와 갱신에 들어간다.
- 갱신은 자동이 아니다. 사용자가 갱신 명령을 실행할 때까지 설치본은 옛 내용이다.
- 설치 명령은 기존 파일을 묻지 않고 바꾼다. 설치본을 직접 고친 내용은 사라진다.
- CLI의 설치 동작이 바뀌어도 `verify.sh`는 알 수 없다. 실제 설치는 따로 확인해야 한다.
- 스킬 폴더 밖의 파일에 링크하면 `verify.sh`가 실패한다.
