# Vendored Antigravity plugins (`cc-safety-net-antigravity` and `superpowers-antigravity`):
# verifies manifests, logos, strict root `hooks.json` structure (named hook group without a
# Claude-style `"hooks"` wrapper), `excludeSkills`, symlink-free `mkAntigravityPluginDir`
# assembly across all Antigravity packages, and end-to-end `cc-safety-net` `--agy-cli`
# enforcement against read-only rulebooks and `nix` transparent wrapping.
{
  self,
  pkgs,
  helpers,
}:
let
  inherit (pkgs) lib;
  p = self.packages.${pkgs.stdenv.hostPlatform.system};
  sources = import ../../npins;
  ccsn = p.cc-safety-net-antigravity;
  ccsnTrimmed = ccsn.override { excludeSkills = [ "cc-safety-net" ]; };
  sp = p.superpowers-antigravity;
  spTrimmed = sp.override { excludeSkills = [ "diagnosing-superpowers" ]; };
  pluginDir = self.lib.mkAntigravityPluginDir pkgs {
    name = "antigravity-all-check";
    plugins = [
      p.agentelegraph-antigravity
      p.cc-safety-net-antigravity
      p.coding-agent-skills-antigravity
      p.document-skills-antigravity
      p.git-worktree-manager-antigravity
      p.superpowers-antigravity
    ];
  };
  home = self.lib.mkSafetyNetHome pkgs {
    rulebooks = [
      self.safetyNetRulebooks.git-avoid-sweeping-operations
      self.safetyNetRulebooks.git-avoid-sweeping-operations-with-exclusions
      (lib.importJSON ../fixtures/antigravity-rulebooks/check-rules.json)
      (lib.importJSON ../fixtures/antigravity-rulebooks/check-paths.json)
    ];
    transparentWrappers = [ "nix" ];
  };
in
assert lib.assertMsg (
  ccsn.antigravityPluginName == "cc-safety-net"
) "cc-safety-net-antigravity antigravityPluginName mismatch: ${ccsn.antigravityPluginName}";
assert lib.assertMsg (
  sp.antigravityPluginName == "superpowers"
) "superpowers-antigravity antigravityPluginName mismatch: ${sp.antigravityPluginName}";
pkgs.runCommand "check-antigravity-vendored-plugins"
  {
    nativeBuildInputs = [ pkgs.jq ];
    HELPERS = helpers;
    CCSN = ccsn;
    CCSN_VERSION = ccsn.version;
    CCSN_DRV_NAME = ccsn.name;
    CCSN_TRIMMED = ccsnTrimmed;
    SP = sp;
    SP_VERSION = sp.version;
    SP_DRV_NAME = sp.name;
    SP_SRC = sources.superpowers;
    SP_TRIMMED = spTrimmed;
    PLUGIN_DIR = pluginDir;
    SAFETY_NET_HOME = home;
    NODE_BIN = "${pkgs.nodejs}/bin/node";
    RUN_COMMAND_PAYLOAD = ../fixtures/antigravity-payloads/run-command.json;
    READ_ENV_PAYLOAD = ../fixtures/antigravity-payloads/read-env.json;
  }
  ''
    bash ${./check-antigravity-vendored-plugins.sh} "$out"
  ''
