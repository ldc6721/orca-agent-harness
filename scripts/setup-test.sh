#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/test home"
export CODEX_HOME="$HOME/.codex"
export CLAUDE_CONFIG_DIR="$HOME/.claude"
export GIT_CONFIG_NOSYSTEM=1
export GIT_CONFIG_GLOBAL=/dev/null
SETUP_TEST_GIT=$(command -v git)
export SETUP_TEST_GIT
export SETUP_TEST_REPO="$tmp/upstream"
export SETUP_TEST_CALLS="$tmp/calls"
mkdir -p "$HOME" "$tmp/bin"

git init -q "$SETUP_TEST_REPO"
git -C "$SETUP_TEST_REPO" config uploadpack.allowFilter true
src="$SETUP_TEST_REPO/harness/pstack/claude-code"
mkdir -p "$src/skills/"{poteto-mode,tdd,retired} "$src/.claude-plugin" "$src/docs/harness"
echo fixture > "$src/skills/poteto-mode/SKILL.md"
echo bundled-tdd > "$src/skills/tdd/SKILL.md"
echo retired > "$src/skills/retired/SKILL.md"
echo fixture > "$src/docs/harness/claude-code.md"
echo '{"version": "fixture"}' > "$src/.claude-plugin/plugin.json"
git -C "$SETUP_TEST_REPO" add .
git -C "$SETUP_TEST_REPO" -c user.name=fixture -c user.email=fixture@example.invalid -c commit.gpgSign=false commit -qm fixture
git -C "$SETUP_TEST_REPO" branch -M main
SETUP_TEST_REVISION=$(git -C "$SETUP_TEST_REPO" rev-parse HEAD)
export SETUP_TEST_REVISION

cat > "$tmp/bin/git" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
args=()
for arg in "$@"; do
  case "$arg" in
    https://github.com/cursor/plugins) args+=("file://$SETUP_TEST_REPO") ;;
    e8c120c934bfba4e95da2644a9fa573181c92bff)
      echo pinned-fetch >> "$SETUP_TEST_CALLS"
      args+=("$SETUP_TEST_REVISION")
      ;;
    *) args+=("$arg") ;;
  esac
done
exec "$SETUP_TEST_GIT" -c protocol.allow=never -c protocol.file.allow=always "${args[@]}"
EOF
cat > "$tmp/bin/claude" <<'EOF'
#!/usr/bin/env bash
echo "claude $*" >> "$SETUP_TEST_CALLS"
case "$*" in
  'plugin marketplace list')
    if [[ -e $CLAUDE_CONFIG_DIR/test-marketplace ]]; then echo 'agents-local'; fi ;;
  'plugin list')
    if [[ -e $CLAUDE_CONFIG_DIR/test-installed ]]; then echo 'pstack@agents-local'; fi ;;
  'plugin marketplace add '*)
    mkdir -p "$CLAUDE_CONFIG_DIR"
    touch "$CLAUDE_CONFIG_DIR/test-marketplace" ;;
  'plugin marketplace update agents-local'|'plugin update pstack@agents-local --scope user') exit 0 ;;
  'plugin install pstack@agents-local --scope user')
    if [[ -e $CLAUDE_CONFIG_DIR/fail-install ]]; then
      rm "$CLAUDE_CONFIG_DIR/fail-install"
      exit 1
    fi
    touch "$CLAUDE_CONFIG_DIR/test-installed" ;;
  *) exit 1 ;;
esac
EOF
cat > "$tmp/bin/orca" <<'EOF'
#!/usr/bin/env bash
echo "unexpected ${0##*/} $*" >> "$SETUP_TEST_CALLS"
exit 1
EOF
cp "$tmp/bin/orca" "$tmp/bin/npx"
chmod +x "$tmp/bin/"*
export PATH="$tmp/bin:$PATH"

external_tdd="$HOME/.agents/external-skills/tdd"
tdd_link="$HOME/.agents/skills/tdd"
mkdir -p "$external_tdd" "${tdd_link%/*}"
echo external-tdd > "$external_tdd/SKILL.md"
cp "$external_tdd/SKILL.md" "$tmp/original-tdd.md"
ln -s ../external-skills/tdd "$tdd_link"

scripts/setup.sh
grep -qx pinned-fetch "$SETUP_TEST_CALLS"
grep -qx 'claude plugin install pstack@agents-local --scope user' "$SETUP_TEST_CALLS"
if grep -q '^unexpected ' "$SETUP_TEST_CALLS"; then
  cat "$SETUP_TEST_CALLS" >&2
  exit 1
fi
dest="$HOME/.agents/plugins/pstack"
cmp "$dest/skills/poteto-mode/SKILL.md" "$HOME/.agents/skills/poteto-mode/SKILL.md"
grep -Fx "commit: $SETUP_TEST_REVISION" "$HOME/.agents/plugins/UPSTREAM"
echo 'ok   setup: pinned first install with no Orca or skills CLI calls'
test -L "$tdd_link"
test "$(readlink "$tdd_link")" = ../external-skills/tdd
cmp "$tmp/original-tdd.md" "$external_tdd/SKILL.md"
cmp "$tmp/original-tdd.md" "$tdd_link/SKILL.md"
grep -qx bundled-tdd "$dest/skills/tdd/SKILL.md"
echo 'ok   setup: first install preserves an external tdd symlink and its target'

echo local-edit > "$dest/skills/poteto-mode/SKILL.md"
cp -a "$HOME/.agents" "$tmp/installed"
: > "$SETUP_TEST_CALLS"
scripts/setup.sh
test "$(cat "$SETUP_TEST_CALLS")" = 'claude plugin list'
diff -r "$tmp/installed" "$HOME/.agents"
echo 'ok   setup: rerun preserves the installed copy and skips downloads'
: > "$SETUP_TEST_CALLS"

test -L "$HOME/.agents/skills/retired"
dangling_link="$HOME/.agents/skills/unavailable"
dangling_target=../plugins/pstack/skills/../../../external-skills/unavailable
ln -s "$dangling_target" "$dangling_link"
rm "$src/skills/retired/SKILL.md"
mkdir -p "$src/skills/replacement"
echo replacement > "$src/skills/replacement/SKILL.md"
echo updated-poteto-mode > "$src/skills/poteto-mode/SKILL.md"
echo updated-bundled-tdd > "$src/skills/tdd/SKILL.md"
echo '{"version": "fixture-update"}' > "$src/.claude-plugin/plugin.json"
git -C "$SETUP_TEST_REPO" add -A
git -C "$SETUP_TEST_REPO" -c user.name=fixture -c user.email=fixture@example.invalid -c commit.gpgSign=false commit -qm update
updated_revision=$(git -C "$SETUP_TEST_REPO" rev-parse HEAD)

scripts/install-pstack.sh
test -L "$tdd_link"
test "$(readlink "$tdd_link")" = ../external-skills/tdd
cmp "$tmp/original-tdd.md" "$external_tdd/SKILL.md"
cmp "$tmp/original-tdd.md" "$tdd_link/SKILL.md"
test -L "$dangling_link"
test "$(readlink "$dangling_link")" = "$dangling_target"
test ! -L "$HOME/.agents/skills/retired"
test "$HOME/.agents/skills/replacement" -ef "$dest/skills/replacement"
test "$HOME/.agents/skills/poteto-mode" -ef "$dest/skills/poteto-mode"
grep -qx updated-poteto-mode "$HOME/.agents/skills/poteto-mode/SKILL.md"
grep -qx updated-bundled-tdd "$dest/skills/tdd/SKILL.md"
grep -Fx "commit: $updated_revision" "$HOME/.agents/plugins/UPSTREAM"
grep -qx 'version: fixture-update' "$HOME/.agents/plugins/UPSTREAM"
grep -qx 'claude plugin update pstack@agents-local --scope user' "$SETUP_TEST_CALLS"
echo 'ok   setup: manual update preserves external links and updates managed skills after first install'
: > "$SETUP_TEST_CALLS"

export HOME="$tmp/external home"
export CODEX_HOME="$HOME/custom codex"
export CLAUDE_CONFIG_DIR="$HOME/.claude"
mkdir -p "$CODEX_HOME/skills/poteto-mode"
echo external > "$CODEX_HOME/skills/poteto-mode/SKILL.md"
scripts/setup.sh
test ! -s "$SETUP_TEST_CALLS"
test ! -e "$HOME/.agents"
grep -qx external "$CODEX_HOME/skills/poteto-mode/SKILL.md"
echo 'ok   setup: existing standalone skill skips installation'

export HOME="$tmp/claude home"
export CODEX_HOME="$HOME/.codex"
export CLAUDE_CONFIG_DIR="$HOME/custom claude"
mkdir -p "$CLAUDE_CONFIG_DIR/plugins"
registry="$CLAUDE_CONFIG_DIR/plugins/installed_plugins.json"
printf '%s\n' '{"version":2,"plugins":{"pstack@custom":[{"scope":"user"}]}}' > "$registry"
cp "$registry" "$tmp/registry"
scripts/setup.sh
test ! -s "$SETUP_TEST_CALLS"
test ! -e "$HOME/.agents"
cmp "$tmp/registry" "$registry"
echo 'ok   setup: existing Claude Code plugin registration is preserved'

export HOME="$tmp/incomplete home"
export CODEX_HOME="$HOME/.codex"
export CLAUDE_CONFIG_DIR="$HOME/.claude"
mkdir -p "$HOME/.agents/plugins/pstack/skills/poteto-mode"
echo keep > "$HOME/.agents/plugins/pstack/local-file"
echo partial > "$HOME/.agents/plugins/pstack/skills/poteto-mode/SKILL.md"
if scripts/setup.sh; then
  echo 'FAIL setup: incomplete pstack unexpectedly accepted' >&2
  exit 1
fi
test ! -s "$SETUP_TEST_CALLS"
grep -qx keep "$HOME/.agents/plugins/pstack/local-file"
echo 'ok   setup: incomplete pstack is preserved'

export HOME="$tmp/marketplace home"
export CODEX_HOME="$HOME/.codex"
export CLAUDE_CONFIG_DIR="$HOME/.claude"
marketplace="$HOME/.agents/plugins/.claude-plugin/marketplace.json"
mkdir -p "$(dirname "$marketplace")" "$CLAUDE_CONFIG_DIR"
cat > "$marketplace" <<'EOF'
{
  "name": "agents-local",
  "owner": {"name": "Custom owner", "email": "owner@example.invalid"},
  "metadata": {"description": "Local catalog"},
  "plugins": [{"name": "other", "source": "./other", "description": "Keep me"}]
}
EOF
cp "$marketplace" "$tmp/original-marketplace.json"
echo '{"enabledPlugins":{"other@agents-local":true},"permissions":{"deny":["WebFetch"]}}' > "$CLAUDE_CONFIG_DIR/settings.json"
cp "$CLAUDE_CONFIG_DIR/settings.json" "$tmp/original-settings.json"
touch "$CLAUDE_CONFIG_DIR/test-marketplace"
scripts/setup.sh
jq -e --slurpfile original "$tmp/original-marketplace.json" '
  ([.plugins[] | select(.name == "pstack" and .source == "./pstack")] | length) == 1
  and (del(.plugins[] | select(.name == "pstack")) == $original[0])
' "$marketplace" >/dev/null
cmp "$tmp/original-settings.json" "$CLAUDE_CONFIG_DIR/settings.json"
echo 'ok   setup: existing marketplace entries and settings are preserved'

export HOME="$tmp/retry home"
export CODEX_HOME="$HOME/.codex"
export CLAUDE_CONFIG_DIR="$HOME/.claude"
mkdir -p "$CLAUDE_CONFIG_DIR"
touch "$CLAUDE_CONFIG_DIR/fail-install"
: > "$SETUP_TEST_CALLS"
if scripts/setup.sh; then
  echo 'FAIL setup: first Claude plugin installation unexpectedly succeeded' >&2
  exit 1
fi
grep -qx pinned-fetch "$SETUP_TEST_CALLS"
grep -qx 'claude plugin install pstack@agents-local --scope user' "$SETUP_TEST_CALLS"
test ! -e "$CLAUDE_CONFIG_DIR/test-installed"
dest="$HOME/.agents/plugins/pstack"
echo keep > "$dest/local-file"
cp -a "$HOME/.agents" "$tmp/retry-before"
: > "$SETUP_TEST_CALLS"
scripts/setup.sh
test -e "$CLAUDE_CONFIG_DIR/test-installed"
if grep -qx pinned-fetch "$SETUP_TEST_CALLS"; then exit 1; fi
diff -r "$tmp/retry-before" "$HOME/.agents"
echo 'ok   setup: Claude registration retries without replacing pstack or downloading'
