#!/usr/bin/env bash
# Print or set the Status of a GitHub issue in the project PROJECT_URL from .harness/config.
# Usage: scripts/issue-status.sh <issue-number> [<Status>]
# Without <Status> it prints the current Status (an empty line if none).
# With <Status>, for example "In progress" or "In review", it sets it; an issue already there is left as is.
set -euo pipefail

num=${1:?usage: issue-status.sh <issue-number> [<Status>]}
want=${2:-}
[[ $num =~ ^[0-9]+$ ]] || { echo "issue number must be digits: $num" >&2; exit 1; }
cd "$(git rev-parse --show-toplevel)"
project=$(scripts/harness-config.sh PROJECT_URL)
# The URL goes into a jq string below, so accept only the plain GitHub form.
[[ $project =~ ^https://github\.com/(users|orgs)/[A-Za-z0-9-]+/projects/[0-9]+$ ]] \
  || { echo "PROJECT_URL must look like https://github.com/users/<owner>/projects/<number>, not '$project'" >&2; exit 1; }
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)

# One line: item id, project id, Status field id, options as name=id joined by ';', current Status.
# The current Status goes last because read collapses empty tab-separated fields in the middle.
row=$(gh api graphql -f owner="${repo%%/*}" -f name="${repo#*/}" -F number="$num" -f query='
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
}' --jq ".data.repository.issue.projectItems.nodes[] | select(.project.url == \"$project\")
  | [.id, .project.id, .project.field.id, ([.project.field.options[] | \"\(.name)=\(.id)\"] | join(\";\")),
     (.fieldValueByName.name // \"\")] | @tsv")
[ -n "$row" ] || { echo "issue #$num is not in project $project; add it first (.github/ISSUE-WRITING.md)" >&2; exit 1; }
IFS=$'\t' read -r item project_id field options current <<< "$row"

if [ -z "$want" ]; then
  printf '%s\n' "$current"
  exit 0
fi
if [ "$current" = "$want" ]; then
  echo "issue #$num Status is already $want"
  exit 0
fi

option=
names=()
IFS=';' read -ra pairs <<< "$options"
for p in "${pairs[@]}"; do
  names+=("${p%=*}")
  [ "${p%=*}" != "$want" ] || option=${p##*=}
done
if [ -z "$option" ]; then
  printf "unknown Status '%s'; valid:" "$want" >&2
  printf " '%s'" "${names[@]}" >&2
  echo >&2
  exit 1
fi

gh api graphql -f project="$project_id" -f item="$item" -f field="$field" -f option="$option" -f query='
mutation($project: ID!, $item: ID!, $field: ID!, $option: String!) {
  updateProjectV2ItemFieldValue(input: {projectId: $project, itemId: $item, fieldId: $field, value: {singleSelectOptionId: $option}}) { projectV2Item { id } }
}' >/dev/null
echo "issue #$num Status: ${current:-(none)} -> $want"
