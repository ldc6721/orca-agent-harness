# Worker spec 템플릿

이 파일을 `.work/<name>.md`로 복사해서 채운 뒤 `scripts/start-worker.sh`에 넘긴다. `.work/`는 Git이 추적하지 않는다.

```markdown
Goal: <한 문장. 이 Worker가 끝내야 하는 것>

Context:
- Issue: issues/NNNN-<slug>.md
- Base commit: <sha>
- 읽을 것: <파일, 문서>

Scope:
- 수정해도 되는 것: <경로, 또는 "없음(read-only)">
- 하지 말 것: 기본 브랜치(`scripts/harness-config.sh BASE_BRANCH`)에 commit이나 merge, push. 범위 밖 파일 수정.

Done when:
- <실행으로 확인할 수 있는 완료 조건>

Report (worker_done --body):
- 무엇을 했는지, 무엇을 발견했는지, 무엇이 남았는지 세 문장으로 쓴다.
- 실행한 명령과 결과를 적는다. 실행하지 않은 주장은 적지 않는다.
- edit Worker는 commit SHA와 브랜치를 적는다.
```

## kind별 brief

- **review**: 적대적 검토는 `.agents/skills/interrogate/SKILL.md`의 brief를 그대로 쓴다. 요약하면 이렇다: "이 변경을 깨뜨려라. 결함은 실제 실행(실패하는 명령, 재현 스크립트)으로 증명한 것만 보고한다. 스타일이나 추측성 위험은 빼라. 결함이 없다는 것도 유효한 결과다. 파일을 수정하지 않는다."
- **research**: "질문에 답하라. 근거로 파일 경로, 명령 출력, commit을 적는다. 파일을 수정하지 않는다."
- **edit**: "이 범위 안에서만 구현하고 지금 브랜치에 commit하라. 다른 브랜치를 만들거나 checkout하지 마라. `scripts/verify.sh`의 결과를 보고하라."
