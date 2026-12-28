# The flake's checks, one file per concern under tests/unit/. Each takes the flake's `self` and
# the `pkgs` of the system being checked; shared shell assertions come from
# agent-plugins-nix's tests/helpers/helpers.sh.
{
  self,
  pkgs,
}:
let
  args = {
    inherit self pkgs;
    helpers = "${self.inputs.agent-plugins-nix}/tests/helpers/helpers.sh";
  };
in
{
  agent-plugins-nix-reexports = import ./unit/agent-plugins-nix-reexports.nix args;
  vendored-plugins = import ./unit/vendored-plugins.nix args;
  antigravity-vendored-plugins = import ./unit/antigravity-vendored-plugins.nix args;
  first-party-plugins = import ./unit/first-party-plugins.nix args;
  agentelegraph-plugins = import ./unit/agentelegraph-plugins.nix args;
  git-push-force-safely-hooks = import ./unit/git-push-force-safely-hooks.nix args;
  mk-claude-plugin-include = import ./unit/mk-claude-plugin-include.nix args;
  cc-safety-net-hook = import ./unit/cc-safety-net-hook.nix args;
  safety-net-rulebooks = import ./unit/safety-net-rulebooks.nix args;
}
