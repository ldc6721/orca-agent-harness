# Issue 작성 규칙

사람과 Agent가 GitHub Issue를 쓰거나 고칠 때 이 규칙을 따른다. Coordinator는 Issue 하나를 맡아 처리하는 Agent 세션이다. Coordinator는 Issue 본문을 prompt로 읽고 혼자 작업한다. 본문이 모호하면 Coordinator가 추측하거나 범위를 넓힌다.

## Issue 하나의 범위

- Issue 하나는 Coordinator 세션 하나가 PR 하나로 끝낼 수 있는 크기다.
- 아래 경우에는 Issue를 나눈다.
  - 따로 merge해도 각각 쓸모가 있는 결과가 둘 이상이다.
  - 한 부분의 결과를 보고 나서야 다른 부분을 정할 수 있다. 앞부분만 Issue로 쓰고, 뒷부분은 앞부분이 끝난 뒤 쓴다.
- 다른 Issue가 먼저 끝나야 하면 `## Problem` 위에 `Depends on #N` 줄을 쓴다. 그런 Issue가 여럿이면 한 줄에 하나씩 쓴다. GitHub의 blocked by 관계도 함께 연결한다(아래 "관계" 절).

## 제목

- 끝났을 때의 결과를 동사로 쓴다. 예: `Issue 작성 규칙 파일을 만들고 AGENTS.md에서 읽게 한다`
- 60자 이하로 쓴다.
- `feat:`, `[Bug]` 같은 분류 접두사를 쓰지 않는다.

## 본문

- 섹션 제목은 아래 영어 `##` 제목을 그대로 쓴다.
- 본문은 한국어로 쓴다. 코드, 경로, 명령은 그대로 둔다.
- 관련 파일과 링크는 `## Problem`이나 `## Constraints`에 쓴다. `## References` 같은 별도 섹션은 두지 않는다.

### Problem (필수)

- 지금 상태, 원하는 상태, 그 이유를 쓴다.
- 해결 방법은 쓰지 않는다. 방법이 정해져 있으면 `## Constraints`에 쓴다.

### Acceptance Criteria (필수)

- 항목에 번호를 붙인다.
- 항목 하나에 조건 하나를 쓴다.
- Agent가 혼자 확인할 수 있는 조건을 쓴다. "잘 동작한다"처럼 판단이 갈리는 조건은 쓰지 않는다.
- 할 수 있으면 확인 명령과 기대 결과를 쓴다. 예: "확인: `scripts/verify.sh`가 exit 0으로 끝난다."
- 사람만 확인할 수 있는 항목은 앞에 `(human)`을 붙인다.

### Constraints (선택)

필요 없으면 섹션을 지운다. 아래 내용을 쓴다.

- 하지 말아야 할 것
- 정해진 방법. 예: 쓸 도구, 바꾸지 않을 인터페이스
- 범위 밖(Non-Goals): 관련 있어 보이지만 이 Issue에서 하지 않는 것. 다른 Issue가 맡으면 그 번호를 쓴다.
- 이 Issue가 허용하는 harness 경로. `AGENTS.md`가 Issue 허용 없이는 고치지 못하게 한 경로를 고쳐야 할 때 쓴다. orca-agent-harness에서는 `.harness/`, `.github/`, `scripts/`, `templates/`가 그 경로다.

### 예시

`Depends on` 줄과 `## Constraints`는 필요할 때만 쓴다.

```markdown
Depends on #<N>

## Problem

<지금 상태>. <원하는 상태>. <이유>.
관련 파일: `<path>`

## Acceptance Criteria

1. <조건 하나>. 확인: `<명령>`이 <기대 결과>.
2. `<검증 명령>`이 exit 0으로 끝난다.
3. (human) <사람만 확인할 수 있는 조건>.

## Constraints

- <하지 말아야 할 것>
- <정해진 방법>
- 범위 밖(Non-Goals): <이 Issue에서 하지 않는 것>
- 이 Issue는 `<harness 경로>`를 고치는 것을 허용한다.
```

## 담당자, type, label, milestone, 관계

Issue를 만들 때 아래 값도 함께 정한다. Agent는 새 label, type, milestone을 만들지 않는다.

### 값을 정하는 규칙

| 값 | 규칙 |
|---|---|
| 담당자 | 만드는 사람이 따로 말하지 않으면 본인이다. `--assignee @me`를 쓴다. `@me`는 `gh`에 로그인한 계정이다 |
| type | repo에 있는 type 가운데 하나를 고른다. type이 없는 repo에서는 건너뛴다. 예: orca-agent-harness에는 `Bug`(잘못된 동작), `Feature`(새 기능이나 규칙), `Task`(그 밖의 작업)가 있다 |
| label | `gh label list`에 있는 것 가운데 내용에 맞는 것만 고른다. 맞는 것이 없으면 붙이지 않는다 |
| milestone | 열린 milestone이 있고 내용이 맞을 때만 정한다. 없으면 묻지 않고 건너뛴다 |
| 관계 | 아래 "관계" 표에서 상황에 맞는 것을 고른다. 맞는 상황이 없으면 연결하지 않는다 |

### 묻는 방법

1. 만드는 사람이 이미 말한 값은 다시 묻지 않는다.
2. 남은 값은 Agent가 제안값을 정해서 한 번에 묻는다. 하나씩 여러 번 묻지 않는다.
3. 만드는 사람이 어떤 값에 답하지 않거나 알아서 하라고 하면 제안값으로 만든다. 물어볼 사람이 없는 세션에서도 제안값으로 만든다.
4. Issue를 만든 뒤 정한 값을 알린다.

### 관계

| 상황 | 관계 | 방법 |
|---|---|---|
| 다른 Issue에서 나왔거나 그 결과를 잇는다 | relates to | Issue를 만든 뒤 GraphQL `addRelatesTo` |
| 다른 Issue가 먼저 끝나야 한다 | blocked by | `--blocked-by <N>`. 본문의 `Depends on #N` 줄도 쓴다 |
| 큰 Issue를 나눈 한 부분이다 | parent | `--parent <N>` |

- 본문에서 예로 들었을 뿐인 Issue는 연결하지 않는다.
- `Depends on #N` 줄과 blocked by는 늘 함께 쓴다. 줄은 본문을 읽는 Coordinator가 보고, blocked by는 GitHub 화면과 검색에 나온다.

### 값을 설정하고 읽는 명령

2026-12-15에 gh 2.107.0으로 읽는 명령과 `addRelatesTo`를 orca-agent-harness #26에 실행해 확인했다. `gh issue create`의 옵션은 `--help`로, 맨 아래 GraphQL mutation은 없는 id를 넣어 형식만 확인했다. `<...>`는 실제 값으로 바꾼다.

1. 고를 수 있는 값을 읽는다. `issueTypes`에 type이 없으면 type을 건너뛴다.

   ```sh
   gh label list --limit 100
   gh api graphql -f owner=<owner> -f name=<repo> -f query='
   query($owner: String!, $name: String!) {
     repository(owner: $owner, name: $name) {
       issueTypes(first: 20) { nodes { id name description } }
       milestones(first: 20, states: OPEN) { nodes { title description } }
     }
   }'
   ```

2. Issue를 만든다. 정하지 않은 값의 옵션은 뺀다. label이 여럿이면 `--label`을 여러 번 쓴다.

   ```sh
   gh issue create --title <제목> --body-file <file> --assignee @me --type <type> --label <label> --milestone <milestone> --blocked-by <N> --parent <N>
   ```

3. relates to를 연결한다. gh 2.107.0의 `gh issue create`와 `gh issue edit`에는 이 옵션이 없다. 한쪽에서만 연결하면 두 Issue에 모두 나온다. node id는 `gh issue view <N> --json id --jq .id`로 읽는다.

   ```sh
   gh api graphql -f issue=<issue-id> -f related=<related-issue-id> -f query='
   mutation($issue: ID!, $related: ID!) {
     addRelatesTo(input: {issueId: $issue, relatedIssueId: $related}) { issue { number } relatedIssue { number } }
   }'
   ```

4. 설정한 값을 읽어 확인한다. `gh issue view --json`에는 `relatesTo`가 없어서 GraphQL로 읽는다.

   ```sh
   gh api graphql -f owner=<owner> -f name=<repo> -F number=<N> --jq .data.repository.issue -f query='
   query($owner: String!, $name: String!, $number: Int!) {
     repository(owner: $owner, name: $name) {
       issue(number: $number) {
         assignees(first: 10) { nodes { login } }
         issueType { name }
         labels(first: 20) { nodes { name } }
         milestone { title }
         parent { number }
         blockedBy(first: 20) { nodes { number } }
         relatesTo(first: 20) { nodes { number } }
       }
     }
   }'
   ```

`gh issue create --help`에 `--type`, `--parent`, `--blocked-by`가 없으면 그 옵션을 빼고 Issue를 만든다. 그다음 필요한 값만 GraphQL로 설정한다. `<type-id>`는 1번 출력에 있다.

```sh
# type
gh api graphql -f issue=<issue-id> -f type=<type-id> -f query='
mutation($issue: ID!, $type: ID!) {
  updateIssueIssueType(input: {issueId: $issue, issueTypeId: $type}) { issue { number } }
}'
# blocked by: <blocking-issue-id>가 먼저 끝나야 하는 Issue다
gh api graphql -f issue=<issue-id> -f blocking=<blocking-issue-id> -f query='
mutation($issue: ID!, $blocking: ID!) {
  addBlockedBy(input: {issueId: $issue, blockingIssueId: $blocking}) { issue { number } }
}'
# parent: <parent-issue-id>가 큰 Issue다
gh api graphql -f parent=<parent-issue-id> -f issue=<issue-id> -f query='
mutation($parent: ID!, $issue: ID!) {
  addSubIssue(input: {issueId: $parent, subIssueId: $issue}) { issue { number } }
}'
```

### 범위 밖 작업의 Issue 초안

Agent가 범위 밖 작업의 Issue 초안을 쓸 때는 제안하는 type, label, milestone, 관계를 초안 위에 적는다. 값이 없는 항목은 뺀다. 초안은 지금 하는 Issue에서 나왔으므로 관계에는 보통 `relates to #<지금 Issue>`가 들어간다. 그 초안으로 Issue를 만드는 사람이나 Agent는 이 값을 제안값으로 쓴다.

## dispatch 전과 후

dispatch는 Issue를 Coordinator 세션에 맡기는 일이다. orca-agent-harness에서는 `scripts/dispatch-issue.sh <N>`이 dispatch한다.

- 열린 질문이 남은 Issue는 dispatch하지 않는다. 먼저 답을 정하고 본문에 반영한다.
- Status가 `Ready`가 아닌 Issue는 dispatch하지 않는다. orca-agent-harness의 dispatch 스크립트는 이것을 검사한다.
- dispatch 후 본문을 고치면 바꾼 내용을 Issue 댓글로 알린다.

## GitHub Project

- Project 위치는 각 repo의 `AGENTS.md`에 있다.
- Issue를 만든 사람은 바로 그 Issue를 Project에 넣고 Status를 `Backlog`로 둔다.
- Agent는 Issue의 Status를 `Backlog`에서 `Ready`로 옮기지 않는다.

### Status 흐름

| Status | 바꾸는 때 | 바꾸는 쪽 |
|---|---|---|
| `Backlog` | Issue를 Project에 넣을 때 | Issue를 만든 사람이나 Agent |
| `Ready` | 바로 시작해도 될 때 | 사람 |
| `In progress` | 작업을 시작할 때, 사람이 `Blocked` Issue에 답했을 때 | dispatch 스크립트 또는 Coordinator. `Blocked`에서 되돌리는 것은 사람 |
| `In review` | PR을 만들었을 때 | Coordinator |
| `Blocked` | Coordinator가 `멈춤` 보고를 남기고 사람의 답을 기다릴 때 | Coordinator |
| `Done` | PR이 merge되었을 때 | 사람 또는 GitHub Project workflow |

- Coordinator는 Status가 `Ready`인 Issue만 시작한다. dispatch가 이미 `In progress`로 바꾼 Issue도 시작한다.
- 시작을 거절할 때(Status가 `Ready`나 `In progress`가 아님)는 Status를 바꾸지 않는다. Coordinator는 Status가 `In progress`인 Issue만 `Blocked`로 바꾼다.
- Coordinator는 `Blocked`를 다른 Status로 바꾸지 않는다. 사람이 답을 Issue 댓글로 남긴 뒤 `In progress`로 바꾼다.
- 나중에 Status 변경에 bot이나 trigger를 붙인다. 그래서 Status는 작업 상태와 늘 맞아야 한다.

### `gh api graphql` 명령

gh에 `gh project` 명령이 없으면 `gh api graphql`로 다룬다. 2026-12-11에 gh 2.4.0으로 orca-agent-harness #8을 Project 3의 `Backlog`에 넣어 이 방법을 확인했다. `<...>`는 실제 값으로 바꾼다. orca-agent-harness에서는 `scripts/issue-status.sh`가 아래 읽기와 바꾸기를 한다.

Issue를 Project에 넣는다.

1. Project id, Status 필드 id, Status 값마다의 option id를 읽는다. 조직의 Project이면 `user`를 `organization`으로 바꾼다.

   ```sh
   gh api graphql -f owner=<owner> -F number=<project-number> -f query='
   query($owner: String!, $number: Int!) {
     user(login: $owner) {
       projectV2(number: $number) {
         id
         field(name: "Status") { ... on ProjectV2SingleSelectField { id options { id name } } }
       }
     }
   }'
   ```

2. Issue의 node id를 읽는다.

   ```sh
   gh issue view <N> --json id --jq .id
   ```

3. Issue를 Project에 넣는다. 출력이 item id다.

   ```sh
   gh api graphql -f project=<project-id> -f content=<issue-id> --jq .data.addProjectV2ItemById.item.id -f query='
   mutation($project: ID!, $content: ID!) {
     addProjectV2ItemById(input: {projectId: $project, contentId: $content}) { item { id } }
   }'
   ```

4. Status를 `Backlog`로 둔다. 아래 "Status를 바꾼다"의 명령에 `Backlog`의 option id를 넣는다.

Issue의 지금 Status를 읽는다. Issue가 들어 있는 Project마다 item id, Project id, Project URL, Status 필드와 option id, 지금 Status가 나온다. Project URL이 `AGENTS.md`의 Project와 같은 항목을 쓴다. 항목이 없으면 Issue가 그 Project에 없다.

```sh
gh api graphql -f owner=<owner> -f name=<repo> -F number=<N> -f query='
query($owner: String!, $name: String!, $number: Int!) {
  repository(owner: $owner, name: $name) {
    issue(number: $number) {
      projectItems(first: 20) {
        nodes {
          id
          project { id url field(name: "Status") { ... on ProjectV2SingleSelectField { id options { id name } } } }
          fieldValueByName(name: "Status") { ... on ProjectV2ItemFieldSingleSelectValue { name } }
        }
      }
    }
  }
}'
```

Status를 바꾼다. `<option-id>`는 바꿀 Status(`Backlog`, `In progress`, `In review` 등)의 option id다. 위 읽기 명령의 출력에 있다.

```sh
gh api graphql -f project=<project-id> -f item=<item-id> -f field=<status-field-id> -f option=<option-id> -f query='
mutation($project: ID!, $item: ID!, $field: ID!, $option: String!) {
  updateProjectV2ItemFieldValue(input: {projectId: $project, itemId: $item, fieldId: $field, value: {singleSelectOptionId: $option}}) { projectV2Item { id } }
}'
```

## 형식 검사

- orca-agent-harness의 `scripts/check-issues.sh`는 `## Problem`과 `## Acceptance Criteria` 제목이 있는지만 검사한다. 나머지 규칙은 Issue를 쓰는 사람과 Agent가 지킨다.
- GitHub Issue Forms(`.yml` 템플릿)는 쓰지 않는다. Forms는 섹션 제목을 `###`로 만들어서 `check-issues.sh`가 찾지 못한다. Markdown 템플릿 `.github/ISSUE_TEMPLATE/task.md`를 쓴다.
