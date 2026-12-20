{
  inputs,
  self,
  ...
}:
{
  imports = [
    inputs.devshell.flakeModule
    inputs.treefmt-nix.flakeModule
    inputs.nix-dev-modules.flakeModules.treefmt-presets
  ];

  perSystem =
    { pkgs, system, ... }:
    let
      markdownSentencePerLine = inputs.document-skills.packages.${system}.markdown-sentence-per-line;
    in
    {
      nixDevModules.treefmtPresets = {
        enable = true;
        markdown = false;
        markdownSentencePerLinePkg = markdownSentencePerLine;
      };

      # Exclude npins-generated boilerplate so `npins init` / `npins upgrade`
      # does not conflict with nixfmt or nixf-diagnose.
      treefmt.settings.global.excludes = [ "npins/default.nix" ];

      # The dev shell: `menu` lists its commands.
      devshells.default = {
        name = "agent-plugins-nixpkgs";
        motd = ''
          {bold}{14}🚀 Entering agent-plugins-nixpkgs dev shell{reset}
          Run {bold}menu{reset} to list available commands.
        '';
        packages = [
          pkgs.nixfmt
          pkgs.npins
          markdownSentencePerLine
        ];
        commands = [
          # maintenance
          {
            category = "maintenance";
            name = "update-sources";
            help = "Update vendored third-party plugin pins in npins/sources.json";
            command = ''exec npins --directory "$PRJ_ROOT/npins" update "$@"'';
          }
        ];
      };

      # Behaviour checks live in tests/unit/, one file per concern; formatting is wired by
      # treefmt-nix via nix-dev-modules.
      checks = import ../tests {
        inherit self pkgs;
      };
    };
}
