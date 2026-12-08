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

## Report
- Status: done
- Commit: 21536cb (구현 611b618, review 반영 21536cb)
- Evidence:
  1. `scripts/check-issues.sh` → `ok   1 issue file(s) have required sections`, exit 0. `issues/` 아래를 `find`로 재귀 검사하고 `## Report`는 보지 않는다.
  2. 임시 파일 `issues/9998-tmp-missing-ac.md`(Problem만 있음)와 `issues/9999-tmp-missing-both.md`(섹션 없음)를 만들고 `scripts/check-issues.sh` 실행 → `issues/9998-tmp-missing-ac.md: missing ## Acceptance Criteria`, `issues/9999-tmp-missing-both.md: missing ## Problem`, `... missing ## Acceptance Criteria`, exit 1. 21536cb 기준으로 9998 파일로 다시 실행 → 같은 출력, exit 1.
  3. 같은 상태에서 `scripts/verify.sh` → `FAIL scripts/check-issues.sh`, exit 1. 임시 파일 삭제 후 `scripts/verify.sh` → `ok   scripts/check-issues.sh`, exit 0.
  4. 임시 파일은 `rm`으로 지웠고 commit 전 `git status --short`에 남지 않음을 확인했다. 추가 edge case fixture는 scratchpad에 두었다(repo 밖).
  5. review Worker 1개로 611b618을 검토받았다(아래 Workers). 보고된 결함을 scratchpad fixture로 직접 재현한 뒤 21536cb에서 고쳤다. fenced.md, comment.md, link.md는 이제 missing으로 보고되고 exit 1이다. `   ## Problem`, `## Acceptance Criteria ##`, CRLF, fence 안의 `## ...`가 있는 정상 파일은 exit 0이다.
  - `scripts/verify.sh` exit 0 (21536cb). shellcheck가 설치되어 있지 않아 shellcheck 단계는 건너뛰었다.
- Workers: review `ctx_f806ab5782c0` (task_b06fe2eac954). AC 5의 독립 검토. 결과: (1) code fence나 HTML 주석 안의 heading을 섹션으로 인정하는 false negative. (2) symlink `.md`를 건너뛰고, `.MD`와 빈 디렉터리도 통과시킨다. (3) 들여쓴 heading과 닫는 `#`가 있는 heading을 missing으로 본다. (1), (2)의 symlink, (3)은 재현한 뒤 반영했다. `.MD` 확장자와 빈 디렉터리는 Issue 범위(`.md` 파일)에 들어가지 않아 반영하지 않았다.
- Knowledge: docs/wiki/harness.md (구성 요소 표에 Issue 형식 검사 추가)
- Open questions: none
