{
  inputs,
  self,
  ...
}:
{
  imports = [
    inputs.treefmt-nix.flakeModule
  ];

  perSystem =
    { pkgs, system, ... }:
    let
      # The `agent-plugins` command-line tool, kept out of `packages`, which lists plugins and
      # git-skills' git hooks folder.
      agentPluginsTool = pkgs.callPackage ../scripts/agent-plugins.nix { };
      markdownSentencePerLine = inputs.document-skills.packages.${system}.markdown-sentence-per-line;
      plansPkg = inputs.declarative-plans.packages.${system}.plans;
    in
    {
      treefmt = {
        projectRootFile = "flake.nix";
        programs.nixfmt.enable = true;
        programs.ruff-format.enable = true;
        settings.formatter.markdown-sentence-per-line = {
          command = pkgs.lib.getExe markdownSentencePerLine;
          includes = [ "*.md" ];
        };
      };

      # The dev shell: `menu` lists its commands, and entering it installs the agent skills
      # (see devshell.nix).
      devShells.default = import ../devshell.nix {
        inherit pkgs;
        mkShell = inputs.devshell.legacyPackages.${system}.mkShell;
        agent-plugins = agentPluginsTool;
        extraPackages = [
          plansPkg
          markdownSentencePerLine
          pkgs.babashka
        ];
      };

      # Behaviour checks live in tests/, one file per concern; formatting is wired by
      # treefmt-nix, and plan graph validation runs via declarative-plans.
      checks =
        (import ../tests {
          inherit self pkgs;
          inherit (inputs) devshell;
          agent-plugins = agentPluginsTool;
        })
        // {
          plans =
            pkgs.runCommand "plans-check"
              {
                src = pkgs.lib.fileset.toSource {
                  root = ../.;
                  fileset = pkgs.lib.fileset.unions (
                    map pkgs.lib.fileset.maybeMissing [
                      ../plans
                      ../.agents/skills/software-design-declarative-plan-graph.preferences.md
                    ]
                  );
                };
                nativeBuildInputs = [
                  plansPkg
                  pkgs.jq
                ];
              }
              ''
                set -euo pipefail
                if [ ! -d "$src/plans" ] && [ ! -f "$src/.agents/skills/software-design-declarative-plan-graph.preferences.md" ]; then
                  echo "No plans directory present; skipping plans check."
                  touch "$out"
                  exit 0
                fi
                out_json=$(plans -C "$src" check --json)
                echo "$out_json"
                jq -e '.ok == true and (.errors | length == 0) and (.warnings | length == 0)' <<<"$out_json" >/dev/null
                touch "$out"
              '';
        };
    };
}
