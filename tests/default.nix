# The flake's checks, one file per concern. Each takes the flake's `self` and the `pkgs` of the
# system being checked (agent-plugins-cli also the dev shell's tool); tests/lib/helpers.sh holds the shell they share,
# and tests/lib/darwin-activation.nix the module evaluation the module's checks share.
{
  self,
  pkgs,
  devshell,
  agent-plugins,
}:
let
  args = {
    inherit self pkgs;
    helpers = ./lib/helpers.sh;
  };
  inherit (import ./lib/darwin-activation.nix { inherit self pkgs; }) evalConfig activationText;
in
{
  agent-plugins-nix-reexports = import ./agent-plugins-nix-reexports.nix args;
  vendored-plugins = import ./vendored-plugins.nix args;
  first-party-plugins = import ./first-party-plugins.nix args;
  agentelegraph-plugins = import ./agentelegraph-plugins.nix args;
  git-push-force-safely-hooks = import ./git-push-force-safely-hooks.nix args;
  exclude-skills-unknown-name = import ./exclude-skills-unknown-name.nix args;
  mk-claude-plugin-include = import ./mk-claude-plugin-include.nix args;
  claude-plugin-flake-module = import ./claude-plugin-flake-module.nix (
    args // { inherit devshell; }
  );
  marketplace = import ./marketplace.nix args;
  safety-net-home = import ./safety-net-home.nix args;
  cc-safety-net-hook = import ./cc-safety-net-hook.nix args;
  safety-net-rulebooks = import ./safety-net-rulebooks.nix args;
  darwin-module = import ./darwin-module.nix (args // { inherit evalConfig activationText; });
  hook-mode = import ./hook-mode.nix (args // { inherit activationText; });
  agent-plugins-cli = import ./agent-plugins-cli.nix { inherit self pkgs agent-plugins; };
}
