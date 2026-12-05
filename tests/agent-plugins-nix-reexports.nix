# Verifies that agent-plugins-nixpkgs re-exports all library builders, flakeModules,
# homeManagerModules.default and darwinModules.default from agent-plugins-nix.
{
  self,
  pkgs,
  helpers,
}:
let
  inherit (pkgs) lib;
  expectedLib = [
    "mkAntigravityPlugin"
    "mkAntigravityPluginDir"
    "mkClaudePlugin"
    "mkCodexMarketplace"
    "mkCodexPlugin"
    "mkMarketplace"
    "mkOpenCodePlugin"
    "mkSafetyNetHome"
  ];
  expectedFlakeModules = [
    "antigravityPlugin"
    "claudePlugin"
    "codexPlugin"
    "openCodePlugin"
  ];
  missingLib = lib.filter (name: !(self.lib ? ${name})) expectedLib;
  missingFlakeModules = lib.filter (name: !(self.flakeModules ? ${name})) expectedFlakeModules;
in
assert lib.assertMsg (
  missingLib == [ ]
) "agent-plugins-nixpkgs.lib is missing re-exports: ${lib.concatStringsSep ", " missingLib}";
assert lib.assertMsg (missingFlakeModules == [ ])
  "agent-plugins-nixpkgs.flakeModules is missing re-exports: ${lib.concatStringsSep ", " missingFlakeModules}";
assert lib.assertMsg (
  self.homeManagerModules ? default
) "agent-plugins-nixpkgs.homeManagerModules.default is missing";
assert lib.assertMsg (
  self.darwinModules ? default
) "agent-plugins-nixpkgs.darwinModules.default is missing";
pkgs.runCommand "check-agent-plugins-nix-reexports" { } ''
  source ${helpers}
  touch $out
''
