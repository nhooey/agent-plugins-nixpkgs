# First-party multi-runtime plugins passed through from nhooey/agentelegraph: each preserves its
# agent-plugins-nix passthru metadata, ships its expected manifest/skills/hooks/MCP files, and
# builds cleanly into its runtime's collection builder.
{
  self,
  pkgs,
  helpers,
}:
let
  inherit (pkgs) lib;
  p = self.packages.${pkgs.stdenv.hostPlatform.system};
  claudeMarket = self.lib.mkMarketplace pkgs {
    name = "agentelegraph-check";
    owner = "nix";
    plugins = [ p.agentelegraph ];
  };
  antigravityDir = self.lib.mkAntigravityPluginDir pkgs {
    name = "agentelegraph-check";
    plugins = [ p.agentelegraph-antigravity ];
  };
  codexMarket = self.lib.mkCodexMarketplace pkgs {
    name = "agentelegraph-check";
    owner = "nix";
    plugins = [ p.agentelegraph-codex ];
  };
in
assert lib.assertMsg (
  p.agentelegraph.claudePluginName == "agentelegraph"
) "agentelegraph claudePluginName mismatch: ${p.agentelegraph.claudePluginName}";
assert lib.assertMsg (p.agentelegraph-antigravity.antigravityPluginName == "agentelegraph")
  "agentelegraph-antigravity antigravityPluginName mismatch: ${p.agentelegraph-antigravity.antigravityPluginName}";
assert lib.assertMsg (
  p.agentelegraph-codex.codexPluginName == "agentelegraph"
) "agentelegraph-codex codexPluginName mismatch: ${p.agentelegraph-codex.codexPluginName}";
assert lib.assertMsg (p.agentelegraph-opencode.openCodePluginName == "agentelegraph")
  "agentelegraph-opencode openCodePluginName mismatch: ${p.agentelegraph-opencode.openCodePluginName}";
assert lib.assertMsg (p.agentelegraph-opencode.openCodePluginKind == "file")
  "agentelegraph-opencode openCodePluginKind mismatch: ${p.agentelegraph-opencode.openCodePluginKind}";
pkgs.runCommand "check-agentelegraph-plugins" { nativeBuildInputs = [ pkgs.jq ]; } ''
  source ${helpers}

  # Claude Code plugin
  test -f ${p.agentelegraph}/.claude-plugin/plugin.json || fail "claude plugin lacks plugin.json"
  test -f ${p.agentelegraph}/.mcp.json || fail "claude plugin lacks .mcp.json"
  test -f ${p.agentelegraph}/hooks/hooks.json || fail "claude plugin lacks hooks/hooks.json"
  test -f ${p.agentelegraph}/skills/agentelegraph/SKILL.md || fail "claude plugin lacks SKILL.md"
  grep -q '/nix/store/.*-agentelegraph.*/bin/agentelegraph hook' ${p.agentelegraph}/hooks/hooks.json \
    || fail "claude plugin hooks.json does not reference a store agentelegraph binary"
  test -d ${claudeMarket}/agentelegraph || fail "mkMarketplace did not include agentelegraph"

  # Antigravity plugin
  test -f ${p.agentelegraph-antigravity}/plugin.json || fail "antigravity plugin lacks plugin.json"
  test -f ${p.agentelegraph-antigravity}/mcp_config.json || fail "antigravity plugin lacks mcp_config.json"
  test -f ${p.agentelegraph-antigravity}/hooks.json || fail "antigravity plugin lacks root hooks.json"
  test -f ${p.agentelegraph-antigravity}/skills/agentelegraph/SKILL.md || fail "antigravity plugin lacks SKILL.md"
  grep -q '/nix/store/.*-agentelegraph.*/bin/agentelegraph hook' ${p.agentelegraph-antigravity}/hooks.json \
    || fail "antigravity plugin hooks.json does not reference a store agentelegraph binary"
  test -d ${antigravityDir}/agentelegraph || fail "mkAntigravityPluginDir did not include agentelegraph"

  # Codex plugin
  if [ ! -f ${p.agentelegraph-codex}/plugin.json ] && [ ! -f ${p.agentelegraph-codex}/.codex-plugin/plugin.json ]; then
    fail "codex plugin lacks plugin.json"
  fi
  test -f ${p.agentelegraph-codex}/.mcp.json || fail "codex plugin lacks .mcp.json"
  test -f ${p.agentelegraph-codex}/skills/agentelegraph/SKILL.md || fail "codex plugin lacks SKILL.md"
  test -d ${codexMarket}/plugins/agentelegraph || fail "mkCodexMarketplace did not include agentelegraph"

  # OpenCode plugin
  test -s ${p.agentelegraph-opencode} || fail "opencode plugin file is missing or empty"

  touch $out
''
