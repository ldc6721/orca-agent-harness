#!/usr/bin/env bash
# Install or update pstack for this machine's user, shared by Claude Code and Codex.
# Usage: scripts/install-pstack.sh [branch-or-tag]   (default: main)
#        scripts/install-pstack.sh --if-missing <full-commit-sha>
#
#   ~/.agents/plugins/pstack/                    unmodified cursor/plugins harness/pstack/claude-code
#   ~/.agents/plugins/.claude-plugin/marketplace.json   local marketplace "agents-local"
#   ~/.agents/plugins/UPSTREAM                   source commit and version
#   ~/.agents/skills/<name> -> ../plugins/pstack/skills/<name>   Codex reads ~/.agents/skills
#   Claude Code: plugin pstack@agents-local, user scope
set -euo pipefail

if_missing=false
if [[ ${1:-} == --if-missing ]]; then
  if_missing=true
  shift
fi

ref=${1:-main}
root="$HOME/.agents/plugins"
dest="$root/pstack"
skills="$HOME/.agents/skills"
marketplace="$root/.claude-plugin/marketplace.json"
plugin='{"name":"pstack","source":"./pstack","description":"cursor/plugins harness/pstack/claude-code (MIT, Lauren Tan)"}'
default_marketplace='{"name":"agents-local","owner":{"name":"local"},"plugins":['"$plugin"']}'

ensure_marketplace() {
  if [[ ! -e $marketplace && ! -L $marketplace ]]; then
    mkdir -p "${marketplace%/*}"
    printf '%s\n' "$default_marketplace" > "$marketplace"
    return
  fi
  if [[ -f $marketplace && -r $marketplace && $(< "$marketplace") == "$default_marketplace" ]]; then
    return
  fi

  if ! command -v jq >/dev/null; then
    echo "jq is required to preserve the existing marketplace at $marketplace." >&2
    return 1
  fi
  if jq -e '.name == "agents-local" and (.plugins | type == "array" and any(.[]; .name == "pstack"))' "$marketplace" >/dev/null; then
    return
  fi

  local updated
  updated=$(mktemp "$marketplace.XXXXXX")
  if cp -p "$marketplace" "$updated" && jq -e --argjson plugin "$plugin" '
    if .name == "agents-local" and (.plugins | type == "array") then .plugins += [$plugin]
    else error("expected an agents-local marketplace with a plugins array") end
  ' "$marketplace" > "$updated" && mv -f "$updated" "$marketplace"; then
    return
  fi
  rm -f "$updated"
  echo "Could not add pstack to $marketplace." >&2
  return 1
}

register_claude_plugin() {
  local installed marketplaces
  installed=$(claude plugin list)
  if "$if_missing" && [[ $installed == *pstack@agents-local* ]]; then
    return
  fi

  ensure_marketplace
  if [[ $installed == *pstack@agents-local* ]]; then
    claude plugin marketplace update agents-local >/dev/null
    claude plugin update pstack@agents-local --scope user >/dev/null
    return
  fi

  marketplaces=$(claude plugin marketplace list)
  if [[ $marketplaces == *agents-local* ]]; then
    claude plugin marketplace update agents-local >/dev/null
  else
    claude plugin marketplace add "$root" --scope user >/dev/null
  fi
  claude plugin install pstack@agents-local --scope user >/dev/null
}

if "$if_missing"; then
  if [[ ! $ref =~ ^[0-9a-fA-F]{40}$ ]]; then
    echo 'Initial installation requires a full commit SHA.' >&2
    exit 2
  fi
  claude_config=${CLAUDE_CONFIG_DIR:-$HOME/.claude}
  managed_skill="$dest/skills/poteto-mode"
  adapter="$dest/docs/harness/claude-code.md"
  for skill in "$skills" "${CODEX_HOME:-$HOME/.codex}/skills" "$claude_config/skills"; do
    entry="$skill/poteto-mode/SKILL.md"
    if [[ -f $entry && -r $entry && -s $entry ]]; then
      if [[ $entry -ef $managed_skill/SKILL.md ]]; then
        [[ -f $adapter && -r $adapter && -s $adapter ]] || continue
        [[ "$skills/poteto-mode" -ef $managed_skill ]] || continue
        if command -v claude >/dev/null; then
          register_claude_plugin
        fi
      fi
      echo "pstack already available at $entry"
      exit 0
    fi
  done
  registry="$claude_config/plugins/installed_plugins.json"
  if [[ -r $registry ]] && grep -Eq '"pstack@[^"[:space:]]+"[[:space:]]*:' "$registry"; then
    echo "Preserving the pstack registration in $registry. Use Claude Code to check or repair that installation."
    exit 0
  fi
  for path in "$dest" "$skills/poteto-mode"; do
    if [[ -e $path || -L $path ]]; then
      echo "Existing pstack path needs attention: $path. Inspect it before running scripts/install-pstack.sh to repair the installation." >&2
      exit 1
    fi
  done
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

upstream=https://github.com/cursor/plugins
if "$if_missing"; then
  git init -q "$tmp/plugins"
  git -C "$tmp/plugins" fetch -q --depth 1 "$upstream" "$ref"
  git -C "$tmp/plugins" sparse-checkout set harness/pstack/claude-code
  git -C "$tmp/plugins" checkout -q --detach FETCH_HEAD
else
  git clone -q --depth 1 --branch "$ref" --filter=blob:none --sparse "$upstream" "$tmp/plugins"
  git -C "$tmp/plugins" sparse-checkout set harness/pstack/claude-code
fi
src="$tmp/plugins/harness/pstack/claude-code"
[ -f "$src/.claude-plugin/plugin.json" ] || { echo "no Claude Code tree at $ref" >&2; exit 1; }

skill_names=()
for d in "$src"/skills/*/; do
  name=$(basename "$d")
  link="$skills/$name"
  if [[ -L $link ]]; then
    if "$if_missing"; then
      echo "Preserving existing skill link at $link"
      continue
    fi
  elif [[ -e $link ]]; then
    echo "refusing to replace non-link $link" >&2
    exit 1
  fi
  skill_names+=("$name")
done

mkdir -p "$root" "$skills"
if "$if_missing"; then
  # Claim the destination without replacing an installation created during the fetch.
  mkdir "$dest"
else
  rm -rf "$dest"
fi
cp -a "$src/." "$dest"
commit=$(git -C "$tmp/plugins" rev-parse HEAD)
version=$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$dest/.claude-plugin/plugin.json" | head -1)
printf 'repo: https://github.com/cursor/plugins\npath: harness/pstack/claude-code\ncommit: %s\nversion: %s\n' \
  "$commit" "$version" > "$root/UPSTREAM"

# Codex: one link per skill. Drop links to skills that upstream removed.
for link in "$skills"/*; do
  [ -L "$link" ] || continue
  target=$(readlink "$link")
  if "$if_missing" && [[ $target != "../plugins/pstack/skills/${link##*/}" ]]; then
    continue
  fi
  case "$target" in ../plugins/pstack/skills/*) [ -e "$link" ] || rm "$link" ;; esac
done
for name in "${skill_names[@]}"; do
  if "$if_missing"; then
    ln -sn "../plugins/pstack/skills/$name" "$skills/$name"
  else
    ln -sfn "../plugins/pstack/skills/$name" "$skills/$name"
  fi
done

# Claude Code: user-scope plugin from the same copy.
if command -v claude >/dev/null; then
  register_claude_plugin
else
  ensure_marketplace
  echo "skip Claude Code (claude not found)"
fi

echo "pstack $version ($commit) installed at $dest"
echo "Codex skills linked in $skills. Restart running Claude Code and Codex sessions to load them."
