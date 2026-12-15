---
title: 작업 일정과 GitHub Project 관리를 외부에 맡긴다
issue: "31"
date: 2026-12-15
supersedes: []
superseded_by: null
related: [12-coordinator-opens-pr-from-ready-issues, 27-user-skill, INTERNAL-agents-md-porting, INTERNAL-orca-dev-environment]
---

# 작업 일정과 GitHub Project 관리를 외부에 맡긴다

## Context

공용 스킬을 쓰려면 저장소마다 GitHub Project 보드, 정해진 Status 값, Project 접근 권한이 필요했다. 외부 자동화와 Coordinator가 같은 상태를 바꿀 수 있었다.

## Decision

사람이나 외부 자동화가 시작할 시점을 정하고 열린 Issue 번호를 전달한다. GitHub Project를 쓰는 경우 보드 관리는 사람이나 외부 자동화가 맡는다. 이 결정은 #12의 Project 상태 검사와 전이 규칙을 대체한다. Issue 본문 검사, 댓글 보고, PR 생성, 사람의 merge는 기존 절차를 따른다.

## Consequences

Orca dispatch와 Coordinator는 Project 설정 없이 작동한다. Coordinator는 재개 요청을 받으면 이전 멈춤 이유와 이후 댓글을 확인하고, 멈춘 이유가 해소되면 그 단계부터 이어서 일한다.
