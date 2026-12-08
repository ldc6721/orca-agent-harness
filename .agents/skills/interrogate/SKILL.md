---
name: interrogate
description: "적대적 검토. 여러 Orca review Worker가 변경을 깨뜨리려 시도하고, 실행으로 증명된 결함만 남긴다. 'interrogate', 'adversarial review', '독립 검토', 'challenge this', 'find blind spots', 또는 Issue가 독립 검토를 요구할 때나 위험한 변경을 commit한 뒤에 쓴다."
---

# Interrogate

pstack `interrogate`(MIT, `LICENSE-pstack`)를 Orca Worker 기반으로 옮긴 것이다. 검토자(adversary)들이 변경이나 설계를 깨뜨리려 한다. 실행으로 증명된 결함만 남긴다. 이 스킬은 결함을 보고만 하고 고치지 않는다. 고칠지는 Coordinator가 그 다음에 판단한다.

## 1. Frame

- 범위는 사용자나 Issue가 지정한 것이다. 지정이 없으면 `git diff "$(scripts/harness-config.sh BASE_BRANCH)"...HEAD`다.
- 검토자는 commit된 상태만 본다. 시작하기 전에 commit한다. `git status --porcelain`이 비어 있어야 한다.
- 의도(intent)를 자기 말로 다시 쓴다. Issue의 Problem과 Acceptance Criteria, commit 메시지를 근거로 한다. 판단할 수 없을 만큼 모호하면 Report에 질문을 남기고 멈춘다.

## 2. Fan out

검토자마다 spec 파일을 만들고 Orca review Worker로 동시에 시작한다.

- 검토자: 기본은 2명이고 Agent가 서로 다르다(`claude`, `codex`). 같은 모델끼리는 같은 맹점을 공유하기 때문이다. 범위가 넓으면 같은 Agent를 한 명 더 둘 수 있다. 최대 4명.
- spec: `.work/interrogate-<agent>.md`. 내용은 범위(base와 head SHA, 파일 목록), 의도, 그리고 아래 brief를 그대로 넣는다.

> 이 변경을 깨뜨려라. 각 결함은 실제 코드에 대한 실행으로 증명하라. 예: 실패하는 테스트, 재현 스크립트, 잘못된 동작을 보여 주는 명령 출력. 설계나 계획이면 prototype을 돌리거나 현재 tree를 직접 찔러 보라. 재현 파일은 `mktemp -d`로 만든 repo 밖 디렉터리에 두고, repo 파일은 수정하지 마라. 결함마다 제목, 정확한 명령, 실제로 나온 출력, 의도대로라면 나와야 할 출력을 보고하라. 실행하지 않은 것은 빼라. 스타일, 이름, 구조, 미래의 변경이 있어야 문제가 되는 위험도 뺀다. 결함 없음도 유효한 결과다. worker_done 본문에 위 형식으로 모두 적어라.

- 시작은 한 셸 명령으로 동시에 한다. 순서대로 시작하면 각각 준비될 때까지 기다리게 된다.

```sh
scripts/start-worker.sh review .work/interrogate-claude.md claude > .work/w-claude.out 2>&1 & p1=$!
scripts/start-worker.sh review .work/interrogate-codex.md codex  > .work/w-codex.out  2>&1 & p2=$!
wait $p1; echo "claude exit $?"; wait $p2; echo "codex exit $?"; cat .work/w-*.out
```

- 시작이 실패한 검토자는 다시 시도하지 않는다. 나머지 인원(N-1)으로 진행하고 dropout으로 기록한다. 원인을 알아야 하면 `orca skills get orchestration`의 recovery 절차를 따른다.
- 시작한 뒤에는 turn을 끝낸다. polling하지 않는다. Orca가 `worker_done`마다 깨운다. 모든 검토자가 settled된 뒤에 3단계로 간다.

## 3. Verify

- 결함마다 검토자가 적은 명령을 직접 다시 실행한다.
- 출력이 실패를 보여 주고, 그 실패가 의도를 깨뜨릴 때만 남긴다. 나머지는 버린다.
- 원인이 같은 결함은 하나로 합친다.
- 검토자가 찾는 결함은 서로 다르다. 그러니 한 검토자의 목록을 고르지 말고 검증된 결함을 모두 남긴다.

## 4. Output

Issue Report의 Workers 칸에, 또는 사용자에게 다음을 남긴다.

- **Intent**: 다시 쓴 의도
- **Findings**: 검증된 결함마다 명령, 출력, 의도를 어떻게 깨뜨리는지, 찾은 검토자(dispatch id). 없으면 "검증된 결함 없음"
- **Dropped**: 검토자별로 버린 결함 수와 이유, dropout
