<!-- harness:begin -->
## Agent Harness

이 repo는 Orca Coordinator 하네스를 쓴다. 설정은 `.harness/config`에 있고 `scripts/harness-config.sh <KEY>`로 읽는다.

- Coordinator(`scripts/dispatch-issue.sh`로 시작된 세션)는 `.harness/coordinator.md`를 따른다.
- Worker는 받은 spec의 범위와 보고 형식을 따른다.
- 모든 Agent: 기본 브랜치에 직접 commit하거나 merge하지 않는다. push하지 않는다. Issue가 요구하지 않으면 하네스 파일(`.harness/`, `scripts/`, `templates/`, `.agents/skills/`, 이 블록)을 고치지 않는다.
- 완료 전에 `scripts/verify.sh`를 실행한다. 검사를 지우거나 약하게 바꿔서 통과시키지 않는다.
<!-- harness:end -->
