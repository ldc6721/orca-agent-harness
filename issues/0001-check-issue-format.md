# #1 Issue 파일 형식 검사 추가

- Type: harness
- Labels: test

## Problem

`issues/*.md` 파일에 필수 섹션이 빠져도 알아챌 방법이 없다. Coordinator는 Issue의 Problem과 Acceptance Criteria를 기준으로 작업하므로, 섹션이 빠진 Issue는 dispatch되기 전에 걸러야 한다.

## Acceptance Criteria

1. `scripts/check-issues.sh`는 `issues/` 아래 모든 `.md` 파일에 `## Problem`과 `## Acceptance Criteria` 섹션이 있는지 검사한다.
2. 섹션이 빠진 파일이 있으면 해당 파일 경로와 빠진 섹션을 출력하고 0이 아닌 코드로 종료한다. 모두 갖췄으면 0으로 종료한다.
3. `scripts/verify.sh`가 `scripts/check-issues.sh`를 실행한다.
4. 1과 2를 실제로 확인한 증거가 있다. 섹션이 빠진 임시 파일로 실패하는 것을 보여 주되, 그 파일은 commit하지 않는다.
5. Orca 하네스 동작 확인을 위해, commit한 변경을 review Worker 1개로 독립 검토받는다. 검증된 결함이 있으면 고치고, 결과를 Report의 Workers에 기록한다.

## Constraints

- 추가 의존성 없이 bash와 coreutils만 쓴다.
- `## Report` 섹션은 검사 대상이 아니다.
