# Multi-runtime plugin support decisions

Design choices, ideal-vs-compromise trade-offs, and alternatives considered across `agent-plugins-nix`, `agent-plugins-nixpkgs`, and the four supported runtimes.

## Repository split: extract `agent-plugins-nix` vs keep everything in `agent-plugins-nixpkgs`

**Decision (Ideal)**: Extract `lib/`, `modules/`, and their unit/module tests into a dedicated `nhooey/agent-plugins-nix` repository with zero plugin package inputs in `flake.lock`, and have `agent-plugins-nixpkgs` consume it (re-exporting `lib`, `flakeModules`, `darwinModules`, and `homeManagerModules` for backwards compatibility).

**Alternatives considered**:

- **Keep builders and modules inside `agent-plugins-nixpkgs`**: Avoids creating a repository and migrating consumers upfront, but preserves the circular flake dependency whenever a first-party plugin repository (`coding-agent-kanban-turns`, `git-skills`, or future Antigravity/Codex/OpenCode plugin repos) imports `lib.mk*Plugin` or `flakeModules.*Plugin`.
  Every consumer would continue needing `follows = ""` or `flake = false` workarounds, and `agent-plugins-nixpkgs` would stay asymmetrical with `agent-skills-nix` + `agent-skills-nixpkgs`.
  Because the interface spreads to every plugin repository that adopts it, deferring the split gets costlier with every runtime added.

## Runtime builders: separate per-runtime builders over shared internal primitives vs one unified `mkPlugin`

**Decision**: Share internal helpers (`fileset` filtering, `excludeSkills`, JSON validation, symlink-free copying, opt-in `hook-mode.sh` injection) in `lib/`, and expose explicit runtime builders (`mkClaudePlugin`, `mkAntigravityPlugin`, `mkCodexPlugin`, `mkOpenCodePlugin`).

**Alternatives considered**:

- **Single `mkPlugin { runtime = "..."; ... }` function**: Hides runtime-specific arguments and manifest validation behind runtime-conditional branches, making option discovery and error messages worse for consumers.

## Antigravity registration: `plugins.json` vs symlinks in `~/.gemini/config/plugins/`

**Decision**: Build a store collection directory (`lib.mkAntigravityPluginDir`) and register it in `~/.gemini/config/plugins.json` via `entries`.

**Alternatives considered**:

- **Symlink each plugin directly into `~/.gemini/config/plugins/<name>`**: Leaves `plugins.json` untouched, but mixes Nix-managed entries into the directory where users keep local development plugins and `agy plugin install` writes state.
  Using `plugins.json` with `inherits` and `extraEntries` keeps `~/.gemini/config/plugins/` clean for local work.

## Codex registration: `~/.agents/plugins/marketplace.json` vs direct `~/.codex/plugins/` symlinks

**Decision**: Build a store collection and marketplace manifest (`lib.mkCodexMarketplace`) and wire `~/.agents/plugins/marketplace.json` (plus optional `~/.codex/plugins/<name>` links for pre-installed plugins).

**Alternatives considered**:

- **Only symlink into `~/.codex/plugins/` without `marketplace.json`**: Bypasses Codex's marketplace discovery and `codex plugin list` / `codex plugin install <name>@<marketplace>` workflow.
- **Only write `marketplace.json` with no pre-install option**: Forces manual `codex plugin install` after every rebuild when the user wants plugins active declaratively.

## OpenCode registration: `~/.config/opencode/plugins/` symlinks vs `opencode.json`

**Decision**: Symlink pre-bundled Nix-built plugins into `~/.config/opencode/plugins/<name>.js` (or `<name>/`) via `home.file`, with optional `opencode.json` entry generation only when explicitly opted in.

**Alternatives considered**:

- **Write `~/.config/opencode/opencode.json` unconditionally**: Clobbers user-managed OpenCode settings (models, providers, permissions) because OpenCode keeps all configuration in one JSON/JSONC file rather than a dedicated `plugins.json`.
  Using `~/.config/opencode/plugins/` auto-discovery leaves `opencode.json` completely user-owned while keeping plugins pinned in the Nix store.

## Module ownership and option namespace

**Decision**: Provide `homeManagerModules.default` as the primary per-user wiring for Antigravity, Codex, and OpenCode under `services.agent-plugins.{antigravity,codex,opencode}`, and add matching optional per-user submodules to `darwinModules.default` alongside Claude Code's root-owned managed settings.

**Alternatives considered**:

- **`programs.agent-plugins.*` in Home Manager**: Splits option paths between nix-darwin (`services.agent-plugins`) and Home Manager (`programs.agent-plugins`).
- **nix-darwin only**: Excludes NixOS and Linux Home Manager users even though Antigravity, Codex, and OpenCode all store global plugin config under `$HOME`.

## Hook-mode helper: opt-in for non-Claude runtimes

**Decision**: Keep `lib/hook-mode.sh` injection opt-in (`hookModeHelper ? false`) in `mkAntigravityPlugin` and `mkCodexPlugin`, and omit it in `mkOpenCodePlugin` (which runs JS/TS modules rather than shell hooks).

**Alternatives considered**:

- **Always inject `lib/hook-mode.sh` like `mkClaudePlugin`**: Mutates MCP-only, skill-only, or non-bash plugins with an unused shell script.
