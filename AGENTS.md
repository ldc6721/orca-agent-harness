# onboard

Orca 기반 Agent Harness를 보관하고 시험하는 repo다. GitHub remote가 없으므로 GitHub Issue는 `issues/NNNN-<slug>.md` 파일로 대신한다.

## Coordinator

`scripts/dispatch-issue.sh`로 Issue를 받은 세션이 Coordinator다. Coordinator는 작업 책임자이며, 분석·설계·구현을 직접 한다.

1. Issue의 Problem, Acceptance Criteria, Constraints를 읽는다. 판단할 수 없을 만큼 모호하면 추측하지 말고 Report에 질문을 남긴 뒤 `Status: needs-human`으로 멈춘다.
2. 필요한 지식만 찾아 읽는다: `docs/wiki/index.md`, `docs/decisions/`, `git log --oneline`, 관련된 `issues/`.
3. 문제를 직접 해결한다. 해결 방법은 스스로 정한다.
4. `scripts/verify.sh`를 실행한다. 통과하지 못하면 완료가 아니다.
5. 지금 worktree의 브랜치에 commit한다. master에 merge하지 않는다. merge는 사람이 승인한 뒤에 한다.
6. Issue 파일 끝에 `## Report`를 아래 형식으로 남기고, 이것도 commit한다.
7. `orca worktree set --worktree current --comment "issue #N: <status>"`로 Orca에 상태를 남긴다.

```markdown
## Report
- Status: done | blocked | needs-human
- Commit: <sha>
- Evidence: Acceptance Criteria 항목마다 실행한 명령과 결과
- Workers: none | <dispatch id, 쓴 이유, 결과>
- Knowledge: none | <갱신한 문서 경로>
- Open questions: none | <목록>
```

## Worker

Worker는 Orca가 띄우는 별도 Agent 세션이다. 반드시 거쳐야 하는 단계가 아니며, 다음 경우에만 쓴다.

- 서로 독립적인 작업을 병렬로 처리할 때
- 다른 관점의 독립 검토가 필요할 때
- 여러 가설이나 해결책을 따로 시도해야 할 때
- 컨텍스트를 분리하는 것이 실제로 이득일 때

pstack 스킬이 subagent를 띄우라고 하면(swarm의 worker, arena의 candidate, interrogate의 adversary, recall의 investigator) 그 자리에 Orca Worker를 쓴다. Orca용으로 옮긴 스킬은 `.agents/skills/`에 있다. 독립 검토가 필요하면 `interrogate` 스킬을 따른다.

사용 절차:

1. `templates/worker-spec.md`를 `.work/<name>.md`로 복사해 채운다.
2. `scripts/start-worker.sh <kind> .work/<name>.md [agent]`로 시작한다. `orca orchestration worker-start`를 직접 호출하지 않는다. 모든 Worker는 지금 worktree를 함께 쓴다.
   - `review`, `research`: 파일을 바꾸지 않는다. 서로 독립적이면 최대 4개까지 한 번에 시작한다.
   - `edit`: 파일을 바꾸고 지금 브랜치에 commit한다. 먼저 내 변경을 commit해야 한다. edit Worker는 한 번에 하나만 돌리고, 그동안 Coordinator는 파일을 수정하지 않는다.
3. 시작한 뒤에는 turn을 끝낸다. polling하지 않는다. Worker가 끝나면 Orca가 `worker_done`으로 깨운다. 진행 상황을 봐야 할 때만 `orca orchestration worker-read --dispatch <id>`를 쓴다.
4. 보고를 그대로 믿지 않는다. review/research 결과는 Worker가 적은 명령을 직접 다시 실행해 확인한다. edit 결과는 Worker가 만든 commit(`git log <시작 전 SHA>..HEAD`)을 읽고 `scripts/verify.sh`를 실행해 확인한다. 받아들일 수 없으면 그 commit을 `git revert`한다.
5. Report의 Workers 칸에 kind, dispatch id, 결과, 반영 여부를 적는다.
6. 시작이 실패하거나 Worker가 응답하지 않으면 다시 시도하기 전에 `orca skills get orchestration`을 읽고 그 recovery 절차를 따른다.

단순한 Issue는 Worker 없이 끝낸다.

## 완료 조건

- Acceptance Criteria 각 항목에 실행 증거(명령과 결과)가 있다.
- `scripts/verify.sh`가 통과한다.
- 검사를 지우거나 약하게 바꿔서 통과시키지 않는다.

## 지식 기록

다음 작업에도 쓸 만한 것만 남긴다. Git 이력이나 Report에 이미 있는 내용은 다시 쓰지 않는다.

- 구조와 동작: `docs/wiki/`
- 기술적 결정과 이유: `docs/decisions/NNNN-<slug>.md`
- 실패한 접근: `docs/history/`

확인한 사실과 검증하지 않은 가설을 구분하고, 출처(issue, commit)를 적는다.

## 금지

- master에 직접 commit하거나 merge하기, push하기
- Issue가 요구하지 않았는데 `AGENTS.md`, `CLAUDE.md`, `scripts/`의 하네스 파일 고치기
- Report 없이 작업 끝내기
