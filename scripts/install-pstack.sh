#!/usr/bin/env bash
# Install or update pstack for this machine's user, shared by Claude Code and Codex.
# Usage: scripts/install-pstack.sh [git-ref]   (default: main)
#
#   ~/.agents/plugins/pstack/                    unmodified cursor/plugins harness/pstack/claude-code
#   ~/.agents/plugins/.claude-plugin/marketplace.json   local marketplace "agents-local"
#   ~/.agents/plugins/UPSTREAM                   source commit and version
#   ~/.agents/skills/<name> -> ../plugins/pstack/skills/<name>   Codex reads ~/.agents/skills
#   Claude Code: plugin pstack@agents-local, user scope
set -euo pipefail

ref=${1:-main}
root="$HOME/.agents/plugins"
dest="$root/pstack"
skills="$HOME/.agents/skills"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

git clone -q --depth 1 --branch "$ref" --filter=blob:none --sparse https://github.com/cursor/plugins "$tmp/plugins"
git -C "$tmp/plugins" sparse-checkout set harness/pstack/claude-code
src="$tmp/plugins/harness/pstack/claude-code"
[ -f "$src/.claude-plugin/plugin.json" ] || { echo "no Claude Code tree at $ref" >&2; exit 1; }

# Refuse to replace a real skill folder that is not ours.
for d in "$src"/skills/*/; do
  name=$(basename "$d")
  link="$skills/$name"
  if [ -e "$link" ] && [ ! -L "$link" ]; then echo "refusing to replace non-link $link" >&2; exit 1; fi
done

mkdir -p "$root/.claude-plugin" "$skills"
rm -rf "$dest"
cp -a "$src" "$dest"
cat > "$root/.claude-plugin/marketplace.json" <<'EOF'
{
  "name": "agents-local",
  "owner": { "name": "local" },
  "plugins": [
    { "name": "pstack", "source": "./pstack", "description": "cursor/plugins harness/pstack/claude-code (MIT, Lauren Tan)" }
  ]
}
EOF
commit=$(git -C "$tmp/plugins" rev-parse HEAD)
version=$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$dest/.claude-plugin/plugin.json" | head -1)
printf 'repo: https://github.com/cursor/plugins\npath: harness/pstack/claude-code\ncommit: %s\nversion: %s\n' \
  "$commit" "$version" > "$root/UPSTREAM"

# Codex: one link per skill. Drop links to skills that upstream removed.
for link in "$skills"/*; do
  [ -L "$link" ] || continue
  case "$(readlink "$link")" in ../plugins/pstack/skills/*) [ -e "$link" ] || rm "$link" ;; esac
done
for d in "$dest"/skills/*/; do
  name=$(basename "$d")
  ln -sfn "../plugins/pstack/skills/$name" "$skills/$name"
done

# Claude Code: user-scope plugin from the same copy.
if command -v claude >/dev/null; then
  claude plugin marketplace list 2>/dev/null | grep -q 'agents-local' \
    || claude plugin marketplace add "$root" --scope user >/dev/null
  if claude plugin list 2>/dev/null | grep -q 'pstack@agents-local'; then
    claude plugin marketplace update agents-local >/dev/null
    claude plugin update pstack@agents-local --scope user >/dev/null
  else
    claude plugin install pstack@agents-local --scope user >/dev/null
  fi
else
  echo "skip Claude Code (claude not found)"
fi

echo "pstack $version ($commit) installed at $dest"
echo "Codex skills linked in $skills. Restart running Claude Code and Codex sessions to load them."
