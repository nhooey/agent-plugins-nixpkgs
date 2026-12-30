#!/usr/bin/env bash
set -euo pipefail

out_file="$1"

# shellcheck source=/dev/null
source "$HELPERS"

top_entries() {
  find "$1" -mindepth 1 -maxdepth 1 -exec basename {} \; | sort | tr '\n' ' '
}

# cc-safety-net-antigravity layout and metadata
assert_json "$CCSN/plugin.json" '.name == "cc-safety-net"' "cc-safety-net-antigravity manifest name"
assert_json "$CCSN/plugin.json" ".version == \"$CCSN_VERSION\"" "cc-safety-net-antigravity version"
assert_json "$CCSN/plugin.json" '.logo == "assets/logo.svg"' "cc-safety-net-antigravity logo"
test "$CCSN_DRV_NAME" = "antigravity-plugin-cc-safety-net-$CCSN_VERSION" ||
  fail "derivation name $CCSN_DRV_NAME"
test "$(top_entries "$CCSN")" = "assets dist hooks.json plugin.json skills " ||
  fail "top level of cc-safety-net-antigravity: $(top_entries "$CCSN")"
test -f "$CCSN/assets/logo.svg" || fail "cc-safety-net-antigravity lacks assets/logo.svg"
test -f "$CCSN/skills/cc-safety-net/SKILL.md" || fail "cc-safety-net-antigravity lacks SKILL.md"
assert_missing "$CCSN/hooks/hooks.json" "Claude hooks/hooks.json in Antigravity plugin"
assert_json "$CCSN/hooks.json" 'type == "object" and (has("hooks") | not)' \
  "cc-safety-net-antigravity hooks.json uses named top-level hooks"
assert_json "$CCSN/hooks.json" \
  ".[\"cc-safety-net\"].PreToolUse[0].hooks[0].command | startswith(\"$NODE_BIN \") and endswith(\" hook --agy-cli\")" \
  "cc-safety-net-antigravity hook runs pinned node with --agy-cli"
assert_missing "$CCSN_TRIMMED/skills/cc-safety-net" "excluded cc-safety-net skill"

# superpowers-antigravity layout, metadata, and excludeSkills
assert_json "$SP/.antigravity-plugin/plugin.json" '.name == "superpowers"' \
  "superpowers-antigravity manifest name"
assert_json "$SP/.antigravity-plugin/plugin.json" ".version == \"$SP_VERSION\"" \
  "superpowers-antigravity version"
assert_json "$SP/.antigravity-plugin/plugin.json" '.logo == "assets/antigravity-logo.png"' \
  "superpowers-antigravity logo"
test "$SP_DRV_NAME" = "antigravity-plugin-superpowers-$SP_VERSION" ||
  fail "derivation name $SP_DRV_NAME"
test "$(top_entries "$SP")" = ".antigravity-plugin assets skills " ||
  fail "top level of superpowers-antigravity: $(top_entries "$SP")"
test -f "$SP/assets/antigravity-logo.png" ||
  fail "superpowers-antigravity lacks assets/antigravity-logo.png"
test -f "$SP/skills/using-superpowers/references/antigravity-tools.md" ||
  fail "superpowers-antigravity lacks antigravity-tools.md"
assert_missing "$SP/AGENTS.md" "root AGENTS.md in superpowers-antigravity"
assert_missing "$SP/GEMINI.md" "root GEMINI.md in superpowers-antigravity"
assert_missing "$SP/hooks/hooks.json" "hooks/hooks.json in superpowers-antigravity"

upstream=$(ls "$SP_SRC/skills")
test "$(ls "$SP/skills")" = "$upstream" || fail "superpowers-antigravity skills differ from upstream"
echo "$upstream" | grep -qx diagnosing-superpowers ||
  fail "upstream no longer has diagnosing-superpowers; pick another skill to exclude"
assert_missing "$SP_TRIMMED/skills/diagnosing-superpowers" "excluded skill"
want=$(echo "$upstream" | grep -vx diagnosing-superpowers)
got=$(ls "$SP_TRIMMED/skills")
test "$want" = "$got" || fail "trimmed superpowers-antigravity skills differ: want [$want] got [$got]"

# All six Antigravity plugins assemble cleanly into one mkAntigravityPluginDir
for name in agentelegraph cc-safety-net coding-agent-skills document-skills git-worktree-manager superpowers; do
  test -d "$PLUGIN_DIR/$name" || fail "mkAntigravityPluginDir did not include $name"
done

# End-to-end cc-safety-net --agy-cli execution from the assembled plugin directory
export HOME="$TMPDIR"
export CC_SAFETY_NET_HOME="$SAFETY_NET_HOME"
hook=$(jq -r '.["cc-safety-net"].PreToolUse[0].hooks[0].command' "$PLUGIN_DIR/cc-safety-net/hooks.json")

run_cmd() {
  local status=0
  (
    cd "$PLUGIN_DIR/cc-safety-net"
    jq --arg c "$1" '.toolCall.args.CommandLine = $c' "$RUN_COMMAND_PAYLOAD" |
      eval "$hook" >"$TMPDIR/out"
  ) || status=$?
  test "$status" = 0 || fail "antigravity hook exited $status for '$1': $(cat "$TMPDIR/out")"
}

expect_deny_cmd() {
  run_cmd "$1"
  assert_json "$TMPDIR/out" '.decision == "deny"' "'$1' is denied"
  assert_json "$TMPDIR/out" ".reason | contains(\"Rule: $2\")" "'$1' is denied by $2"
}

expect_deny_cmd 'git add -A' custom.git-avoid-sweeping-operations/add-sweep
expect_deny_cmd 'git describe --dirty' custom.check-rules/block-git-describe-dirty
expect_deny_cmd 'git reset --hard' git.reset-hard
expect_deny_cmd 'git stash' custom.git-avoid-sweeping-operations-with-exclusions/stash-sweep
expect_deny_cmd 'op item get X --format json' custom.check-paths/op-item-get-format
expect_deny_cmd 'nix develop --command op item get X --format json' custom.check-paths/op-item-get-format

expect_allow_cmd() {
  run_cmd "$1"
  if test -s "$TMPDIR/out"; then
    assert_json "$TMPDIR/out" '(.decision // "allow") == "allow"' "'$1' is allowed"
  fi
}

expect_allow_cmd 'git status'
expect_allow_cmd 'op item list --format json'
expect_allow_cmd 'nix develop --command op item list --format json'

# Secret file read via Antigravity read_file tool
status=0
(
  cd "$PLUGIN_DIR/cc-safety-net"
  eval "$hook" <"$READ_ENV_PAYLOAD" >"$TMPDIR/out"
) || status=$?
test "$status" = 0 || fail "antigravity hook exited $status for read_file .env: $(cat "$TMPDIR/out")"
assert_json "$TMPDIR/out" '.decision == "deny"' "read_file .env is denied"
assert_json "$TMPDIR/out" '.reason | contains("Rule: secret.basename.env")' \
  "read_file .env is denied by secret.basename.env"

touch "$out_file"
