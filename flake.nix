{
  description = "agent-plugins-nixpkgs: AI coding agent plugins packaged with Nix, backed by agent-plugins-nix";

  # Two kinds of plugin packages, as in agent-skills-nixpkgs:
  # 1. VENDORED third-party plugins: upstream ships no Nix package, so pkgs/ builds them from the
  #    `flake = false` *-src inputs below.
  # 2. FIRST-PARTY plugins: a repository that exports its plugin as a flake package of its own
  #    is taken as an input and passed through: coding-agent-skills and git-skills as their
  #    `hooks-plugin` packages, git-worktree-manager as its `hooks-plugin` and `antigravity-plugin`
  #    packages, and agentelegraph as its multi-runtime plugin packages.
  #    agentree-statusline, claffeinate, terminal-width and nix-devshell-cached-exports are the
  #    exception: their flakes export no plugin package with the passthru the module reads, so
  #    pkgs/ builds them from `flake = false` *-src inputs, as it does the vendored plugins.
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    systems.url = "github:nix-systems/default";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    # Pure Nix plugin builder library and Home Manager / nix-darwin module flake.
    agent-plugins-nix = {
      url = "github:nhooey/agent-plugins-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        flake-parts.follows = "flake-parts";
        agent-skills-nix.inputs = {
          nixpkgs.follows = "nixpkgs";
          systems.follows = "systems";
          flake-parts.follows = "flake-parts";
          treefmt-nix.follows = "agent-plugins-nix/treefmt-nix";
          document-skills.inputs = {
            nixpkgs.follows = "nixpkgs";
            systems.follows = "systems";
            flake-parts.follows = "flake-parts";
            treefmt-nix.follows = "agent-plugins-nix/treefmt-nix";
            agent-skills-nix.follows = "agent-plugins-nix/agent-skills-nix";
          };
        };
      };
    };

    # ---- vendored third-party sources ----
    # No rev in the URL: flake.lock pins it. Update with `nix flake update cc-safety-net-src`.
    cc-safety-net-src = {
      url = "github:kenryu42/cc-safety-net/plugin";
      flake = false;
    };
    superpowers-src = {
      url = "github:obra/superpowers";
      flake = false;
    };
    trailofbits-skills-src = {
      url = "github:trailofbits/skills";
      flake = false;
    };
    # ---- first-party plugin repositories ----
    # On their default branches. Flakes for their `hooks-plugin` or `plugin` packages (packages
    # below), except the *-src ones, plain sources pkgs/ builds with mkClaudePlugin.
    coding-agent-skills = {
      url = "github:nhooey/coding-agent-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        flake-parts.follows = "flake-parts";
        treefmt-nix.follows = "agent-plugins-nix/treefmt-nix";
        agent-plugins-nix.follows = "agent-plugins-nix";
        agent-skills-nix.follows = "agent-plugins-nix/agent-skills-nix";
        document-skills.follows = "agent-plugins-nix/agent-skills-nix/document-skills";
      };
    };
    git-skills = {
      url = "github:nhooey/git-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        flake-parts.follows = "flake-parts";
        treefmt-nix.follows = "agent-plugins-nix/treefmt-nix";
        agent-plugins-nix.follows = "agent-plugins-nix";
        agent-skills-nix.follows = "agent-plugins-nix/agent-skills-nix";
        document-skills.follows = "agent-plugins-nix/agent-skills-nix/document-skills";
        git-worktree-manager.follows = "git-worktree-manager";
        git-marshal.inputs = {
          systems.follows = "systems";
          flake-parts.follows = "flake-parts";
          treefmt-nix.follows = "agent-plugins-nix/treefmt-nix";
          agent-skills-nix.follows = "agent-plugins-nix/agent-skills-nix";
        };
      };
    };
    # Keeps its own nixpkgs and crane pins (no nixpkgs.follows or crane.follows) so Crane's
    # buildDepsOnly derivation stays cache-aligned with upstream builds across independent
    # nixpkgs bumps.
    git-worktree-manager = {
      url = "github:nhooey/git-worktree-manager";
      inputs = {
        systems.follows = "systems";
        flake-parts.follows = "flake-parts";
        treefmt-nix.follows = "agent-plugins-nix/treefmt-nix";
        agent-skills-nix.follows = "agent-plugins-nix/agent-skills-nix";
      };
    };
    # Local Streamable HTTP MCP broker for peer-to-peer messaging across agent sessions,
    # exporting Claude Code, Antigravity, Codex, and OpenCode plugins via agent-plugins-nix.
    # Keeps its own nixpkgs (no nixpkgs.follows) so Crane's agentelegraph-deps derivation
    # stays cache-aligned with upstream agentelegraph builds across independent nixpkgs bumps.
    agentelegraph = {
      url = "github:nhooey/agentelegraph";
      inputs = {
        systems.follows = "systems";
        flake-parts.follows = "flake-parts";
        treefmt-nix.follows = "agent-plugins-nix/treefmt-nix";
        agent-plugins-nix.follows = "agent-plugins-nix";
        agent-skills-nix.follows = "agent-plugins-nix/agent-skills-nix";
      };
    };
    # The agent tree status line's mod, built in pkgs/ from its plugin/ folder with
    # lib.mkClaudePlugin, for the passthru the module reads. A plain source: its flake's
    # dev-shell inputs aren't needed here.
    agentree-statusline-src = {
      url = "github:nhooey/agentree-statusline";
      flake = false;
    };
    # Plugins whose repository root is the plugin, built in pkgs/ like agentree-statusline.
    claffeinate-src = {
      url = "github:nhooey/claffeinate";
      flake = false;
    };
    claude-code-terminal-width-src = {
      url = "github:nhooey/claude-code-terminal-width";
      flake = false;
    };
    nix-devshell-cached-exports-src = {
      url = "github:nhooey/nix-devshell-cached-exports";
      flake = false;
    };

    # CC Safety Net rulebooks published in shell-skills (safetyNetRulebooks below).
    # Taken as a plain source on its default branch: only the rulebook files are read,
    # not the repo's flake.
    shell-skills-src = {
      url = "github:nhooey/shell-skills";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-parts,
      ...
    }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];

      # Partition development-only outputs (`checks`, `devShells`, `formatter`) into `./dev`,
      # keeping `devshell`, `treefmt-nix`, `document-skills`, and `declarative-plans` out of the
      # root `flake.lock` for downstream consumers.
      imports = [
        inputs.flake-parts.flakeModules.partitions
      ];

      partitionedAttrs = {
        checks = "dev";
        devShells = "dev";
        formatter = "dev";
      };

      partitions.dev = {
        extraInputsFlake = ./dev;
        module = {
          imports = [
            ./dev/flake-module.nix
          ];
        };
      };

      flake = {
        # Re-exported from agent-plugins-nix for backwards compatibility and convenience.
        lib = inputs.agent-plugins-nix.lib;

        # CC Safety Net rulebooks as attribute sets, for services.agent-plugins.ccSafetyNet.rulebooks.
        # shell-hygiene-secrets is exported once the pinned shell-skills-src has it.
        safetyNetRulebooks =
          let
            path = src: name: "${src}/.cc-safety-net/rules/${name}/rulebook.json";
            rulebook = src: name: nixpkgs.lib.importJSON (path src name);
          in
          {
            git-avoid-sweeping-operations = rulebook inputs.git-skills "git-avoid-sweeping-operations";
            git-avoid-sweeping-operations-with-exclusions = rulebook inputs.git-skills "git-avoid-sweeping-operations-with-exclusions";
            shell-hygiene = rulebook inputs.shell-skills-src "shell-hygiene";
          }
          //
            nixpkgs.lib.optionalAttrs
              (builtins.pathExists (path inputs.shell-skills-src "shell-hygiene-secrets"))
              {
                shell-hygiene-secrets = rulebook inputs.shell-skills-src "shell-hygiene-secrets";
              };

        darwinModules = inputs.agent-plugins-nix.darwinModules;
        homeManagerModules = inputs.agent-plugins-nix.homeManagerModules;
        flakeModules = inputs.agent-plugins-nix.flakeModules;
      };

      perSystem =
        { pkgs, ... }:
        {
          packages = import ./pkgs {
            inherit pkgs inputs;
            pluginLib = self.lib;
          };
        };
    };
}
