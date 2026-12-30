# Vendored third-party plugins: upstream ships no Nix package, so they're built here from the
# sources pinned in npins/sources.json. First-party plugins, at the end, are passed through from
# their repositories' flakes, except those built here from their own *-src flake inputs.
{
  pkgs,
  inputs,
  pluginLib,
}:
let
  inherit (pkgs) lib;
  sources = import ../npins;
  mkClaudePlugin = pluginLib.mkClaudePlugin pkgs;
in
{
  # CC Safety Net blocks destructive shell commands and secret reads before Claude runs them.
  # Its own marketplace (kenryu42/cc-marketplace) follows the moving `plugin` branch; this
  # build changes only when npins/sources.json's cc-safety-net pin does.
  cc-safety-net = mkClaudePlugin {
    src = sources.cc-safety-net;
    # Run the hook with this node rather than whatever `node` is first on PATH.
    postPatch = ''
      substituteInPlace hooks/hooks.json --replace-fail '"node ' '"${pkgs.nodejs}/bin/node '
    '';
  };

  # Native Antigravity variant of CC Safety Net: uses upstream's built-in `--agy-cli` PreToolUse
  # adapter with pinned `node`, a root `hooks.json` named hook group, and `assets/logo.svg`.
  # Drop skills with `.override { excludeSkills = [ … ]; }`.
  cc-safety-net-antigravity = lib.makeOverridable (
    {
      excludeSkills ? [ ],
    }:
    let
      upstreamManifest = lib.importJSON "${sources.cc-safety-net}/.claude-plugin/plugin.json";
      hooksJson = pkgs.replaceVars ./cc-safety-net-antigravity/hooks.json {
        node = "${pkgs.nodejs}/bin/node";
      };
    in
    pkgs.runCommand "antigravity-plugin-${upstreamManifest.name}-${upstreamManifest.version}"
      {
        nativeBuildInputs = [ pkgs.jq ];
        passthru = {
          antigravityPluginName = upstreamManifest.name;
          inherit (upstreamManifest) version;
        };
      }
      ''
        mkdir -p $out/assets
        jq -f ${./cc-safety-net-antigravity/manifest.jq} \
          ${sources.cc-safety-net}/.claude-plugin/plugin.json > $out/plugin.json
        cp ${hooksJson} $out/hooks.json
        cp ${sources.cc-safety-net}/assets/logo.svg $out/assets/logo.svg
        cp -r ${sources.cc-safety-net}/dist $out/dist
        cp -r ${sources.cc-safety-net}/skills $out/skills
        chmod -R u+w $out
        cd $out
        bash ${./lib/exclude-skills.sh} ${lib.escapeShellArgs excludeSkills}
        jq empty plugin.json
        jq -e 'type == "object" and (has("hooks") | not)' hooks.json >/dev/null
      ''
  ) { };

  # superpowers: brainstorming, planning, TDD, debugging and review workflows, with a
  # SessionStart hook that injects its `using-superpowers` skill. Its brainstorming server
  # fetches a logo from primeradiant.com unless SUPERPOWERS_DISABLE_TELEMETRY=1 is set where
  # Claude Code runs. Drop skills with `.override { excludeSkills = [ … ]; }`.
  superpowers = mkClaudePlugin { src = sources.superpowers; };

  # Native Antigravity variant of superpowers: ships upstream's `.antigravity-plugin/plugin.json`,
  # logo, and skills without Claude/Gemini root files (`AGENTS.md`, `GEMINI.md`, `hooks/hooks.json`)
  # that Antigravity's strict validator flags as unloaded. Drop skills with
  # `.override { excludeSkills = [ … ]; }`.
  superpowers-antigravity = lib.makeOverridable (
    {
      excludeSkills ? [ ],
    }:
    let
      manifest = lib.importJSON "${sources.superpowers}/.antigravity-plugin/plugin.json";
    in
    pkgs.runCommand "antigravity-plugin-${manifest.name}-${manifest.version}"
      {
        nativeBuildInputs = [ pkgs.jq ];
        passthru = {
          antigravityPluginName = manifest.name;
          inherit (manifest) version;
        };
      }
      ''
        mkdir -p $out/.antigravity-plugin $out/assets
        cp ${sources.superpowers}/.antigravity-plugin/plugin.json $out/.antigravity-plugin/plugin.json
        cp ${sources.superpowers}/assets/antigravity-logo.png $out/assets/antigravity-logo.png
        cp -r ${sources.superpowers}/skills $out/skills
        chmod -R u+w $out
        cd $out
        bash ${./lib/exclude-skills.sh} ${lib.escapeShellArgs excludeSkills}
        jq empty .antigravity-plugin/plugin.json
      ''
  ) { };
}
# Trail of Bits plugins, each its own plugin under plugins/<name>/ of trailofbits/skills,
# packaged as trailofbits-<name>. None of these has hooks.
// lib.listToAttrs (
  map
    (name: {
      name = "trailofbits-${name}";
      value = mkClaudePlugin { src = "${sources.trailofbits-skills}/plugins/${name}"; };
    })
    [
      # Fail-open, fallback-secret, weak-crypto and debug-feature audit (/insecure-defaults:audit).
      "insecure-defaults"
      # API misuse and footgun review, with per-language references.
      "sharp-edges"
      # Checks an implementation against its spec; writes spec-compliance/ in the repo.
      "spec-to-code-compliance"
    ]
)
# First-party hooks-only plugins, each the `hooks-plugin` package of its repository.
// (
  let
    inherit (pkgs.stdenv.hostPlatform) system;
  in
  {
    coding-agent-skills-hooks = inputs.coding-agent-skills.packages.${system}.hooks-plugin;
    coding-agent-skills-antigravity = inputs.coding-agent-skills.packages.${system}.antigravity-plugin;
    git-skills-hooks = inputs.git-skills.packages.${system}.hooks-plugin;
    git-worktree-manager-hooks = inputs.git-worktree-manager.packages.${system}.hooks-plugin;
    git-worktree-manager-antigravity =
      inputs.git-worktree-manager.packages.${system}.antigravity-plugin;
    document-skills-antigravity = inputs.document-skills.packages.${system}.antigravity-plugin;

    # Not a plugin: git-skills' folder for a global `core.hooksPath`, passed through so a
    # configuration that takes this flake can name it. Its `pre-push` refuses rewriting a
    # remote's default branch, and every other hook githooks(5) documents runs the repository's
    # own hook of that name.
    git-push-force-safely-hooks = inputs.git-skills.packages.${system}.git-push-force-safely-hooks;
  }
)
# First-party plugins with code of their own: agentelegraph is passed through from its
# repository's flake, and the rest are built here.
// (
  let
    inherit (pkgs.stdenv.hostPlatform) system;
  in
  {
    agentelegraph = inputs.agentelegraph.packages.${system}.plugin;
    agentelegraph-antigravity = inputs.agentelegraph.packages.${system}.antigravity-plugin;
    agentelegraph-codex = inputs.agentelegraph.packages.${system}.codex-plugin;
    agentelegraph-opencode = inputs.agentelegraph.packages.${system}.opencode-plugin;
  }
)
// {

  # The agent tree status line: the session and its subagents as a live tree above the prompt.
  # Built here from its repository's plugins/agentree-statusline/ folder, whose own `plugin`
  # package lacks the passthru the module reads. `include` copies only what the engine loads,
  # leaving out its tests, scripts and npm files.
  agentree-statusline = mkClaudePlugin {
    src = "${inputs.agentree-statusline-src}/plugins/agentree-statusline";
    include = [
      ".claude-plugin/plugin.json"
      "defaults"
      "hooks"
      "src"
      "types"
    ];
  };

  # Tells the model the terminal's width when it changes: one mod module, and its state types,
  # built from agentree-statusline's plugins/terminal-width/ folder.
  terminal-width = mkClaudePlugin {
    src = "${inputs.agentree-statusline-src}/plugins/terminal-width";
    include = [
      ".claude-plugin/plugin.json"
      "hooks"
      "types"
    ];
  };

  # Plugins whose repository root is the plugin, built the same way; `include` leaves out each
  # repository's flake, tests and developer tools.

  # Keeps the Mac awake while Claude Code works, through caffeinate(1). Its hook runs
  # bin/claffeinate, which reads share/claffeinate/defaults.conf beside it, and its skills run
  # `claffeinate` from the bin/ Claude Code puts on the Bash tool's PATH. The macOS tools it
  # drives (caffeinate, pmset, BSD ps, lsof) can only come from the system. jq, which the hook
  # needs to read its payload for the subagent and shell holds and the command needs for
  # --json, isn't on every Mac, so both put the pinned one first on their PATH.
  claffeinate = mkClaudePlugin {
    src = inputs.claffeinate-src;
    include = [
      ".claude-plugin/plugin.json"
      "bin"
      "hooks"
      "share"
      "skills"
    ];
    postPatch = ''
      substituteInPlace hooks/claffeinate-hook.sh --replace-fail 'set -uo pipefail' \
        $'set -uo pipefail\nPATH="${lib.getBin pkgs.jq}/bin:$PATH"'
      substituteInPlace bin/claffeinate --replace-fail 'set -euo pipefail' \
        $'set -euo pipefail\nPATH="${lib.getBin pkgs.jq}/bin:$PATH"'
    '';
  };

  # Loads the project's Nix devshell into every Bash command, and adds the worktree-worker
  # agent. Upstream, its hooks, and the lines SessionStart writes to CLAUDE_ENV_FILE, call the
  # `nix-devshell-cached-exports` command by name, installed on its own; here each call names
  # the command built from the same pin by the repository's pkgs/nix-devshell-cached-exports,
  # so the plugin works without it on PATH. bin/ and share/ are left out: the unwrapped script
  # there lacks the package's pinned tools, and Claude Code would put it on the Bash tool's PATH.
  nix-devshell-cached-exports =
    let
      src = inputs.nix-devshell-cached-exports-src;
      exe = lib.getExe (pkgs.callPackage "${src}/pkgs/nix-devshell-cached-exports" { });
    in
    mkClaudePlugin {
      inherit src;
      include = [
        ".claude-plugin/plugin.json"
        "agents"
        "hooks"
      ];
      postPatch = ''
        substituteInPlace hooks/common.sh \
          --replace-fail 'command -v nix-devshell-cached-exports ' 'command -v ${exe} ' \
          --replace-fail 'key=$(nix-devshell-cached-exports ' 'key=$(${exe} ' \
          --replace-fail '(nix-devshell-cached-exports ' '(${exe} '
        substituteInPlace hooks/session-start.sh \
          --replace-fail 'help_text=$(nix-devshell-cached-exports ' 'help_text=$(${exe} ' \
          --replace-fail 'command -v nix-devshell-cached-exports ' 'command -v ${exe} ' \
          --replace-fail '"$(nix-devshell-cached-exports' '"$(${exe}'
      '';
    };
}
