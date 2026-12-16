# The flake's checks, one file per concern under tests/unit/. Each takes the flake's `self` and
# the `pkgs` of the system being checked; tests/helpers/helpers.sh holds the shell they share,
# and tests/helpers/darwin-activation.nix the module evaluation the module's checks share.
{
  self,
  pkgs,
  devshell,
}:
let
  args = {
    inherit self pkgs;
    helpers = ./helpers/helpers.sh;
  };
  inherit (import ./helpers/darwin-activation.nix { inherit self pkgs; }) evalConfig activationText;
in
{
  agent-plugins-nix-reexports = import ./unit/agent-plugins-nix-reexports.nix args;
  vendored-plugins = import ./unit/vendored-plugins.nix args;
  first-party-plugins = import ./unit/first-party-plugins.nix args;
  agentelegraph-plugins = import ./unit/agentelegraph-plugins.nix args;
  git-push-force-safely-hooks = import ./unit/git-push-force-safely-hooks.nix args;
  exclude-skills-unknown-name = import ./unit/exclude-skills-unknown-name.nix args;
  mk-claude-plugin-include = import ./unit/mk-claude-plugin-include.nix args;
  claude-plugin-flake-module = import ./unit/claude-plugin-flake-module.nix (
    args // { inherit devshell; }
  );
  marketplace = import ./unit/marketplace.nix args;
  safety-net-home = import ./unit/safety-net-home.nix args;
  cc-safety-net-hook = import ./unit/cc-safety-net-hook.nix args;
  safety-net-rulebooks = import ./unit/safety-net-rulebooks.nix args;
  darwin-module = import ./unit/darwin-module.nix (args // { inherit evalConfig activationText; });
  hook-mode = import ./unit/hook-mode.nix (args // { inherit activationText; });
}
