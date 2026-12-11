#!/usr/bin/env bash
# Print one harness setting. HARNESS_<KEY> in the environment overrides .harness/config.
# Usage: scripts/harness-config.sh <BASE_BRANCH|SETUP|COORDINATOR_AGENT|PROJECT_URL>
set -euo pipefail

key=${1:?usage: harness-config.sh <KEY>}
override="HARNESS_$key"
if [ -n "${!override:-}" ]; then
  printf '%s\n' "${!override}"
  exit 0
fi

conf="$(git rev-parse --show-toplevel)/.harness/config"
[ -f "$conf" ] || { echo "missing $conf" >&2; exit 1; }
value=$(sed -n "s/^$key=//p" "$conf" | tail -n 1)
[ -n "$value" ] || { echo "$key is not set in .harness/config" >&2; exit 1; }
printf '%s\n' "$value"
