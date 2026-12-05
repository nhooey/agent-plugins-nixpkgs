---
state: proposed
needs:
  - refactoring-goal
  - antigravity-goal
  - codex-goal
  - opencode-goal
  - modules-goal
  - docs-and-checks
---

# Multi-runtime plugin support

`agent-plugins-nixpkgs` combines two distinct responsibilities today: it acts as both the Nix plugin builder library and module framework (for Claude Code) and the package aggregator pinning third-party and first-party plugin repositories.
Adding Antigravity, OpenAI Codex, and OpenCode support on top of that combined layout would deepen the circular flake dependency that first-party plugin repositories already work around with `follows = ""` and `flake = false`.
This plan establishes the ideal split — extracting `agent-plugins-nix` as the zero-package-pin library and module flake mirroring `agent-skills-nix` — and builds first-class Nix packaging, flake-parts modules, and Home Manager / nix-darwin wiring for Antigravity, Codex, and OpenCode alongside Claude Code.

## Architecture and domain split

The work divides into six orthogonal areas:

- **Refactoring (`refactoring/`)**: Extract `agent-plugins-nix`, migrate first-party consumers off circular `agent-plugins-nixpkgs` inputs, and factor shared builder primitives in `lib/`.
- **Antigravity (`antigravity/`)**: `lib.mkAntigravityPlugin`, `lib.mkAntigravityPluginDir`, and `flakeModules.antigravityPlugin` for native `plugin.json`, `mcp_config.json`, root `hooks.json`, `rules/`, and `skills/` bundles.
- **Codex (`codex/`)**: `lib.mkCodexPlugin`, `lib.mkCodexMarketplace`, and `flakeModules.codexPlugin` for `plugin.json`, `.mcp.json`, `skills/`, and `marketplace.json` bundles.
- **OpenCode (`opencode/`)**: `lib.mkOpenCodePlugin` and `flakeModules.openCodePlugin` for pre-bundled JS/TS plugin modules loaded from `~/.config/opencode/plugins/`.
- **Modules (`modules/`)**: `homeManagerModules.default` managing per-user Antigravity, Codex, and OpenCode config, plus optional per-user wiring in `darwinModules.default` alongside Claude Code managed settings.
- **Documentation (`docs/`)**: Cross-repo docs (`README.md`, `AGENTS.md`) and full `nix flake check` verification.

See [_1-decisions.md](_1-decisions.md) for the alternatives considered behind extracting `agent-plugins-nix`, per-runtime registration mechanisms, module ownership, and the opt-in hook-mode helper.

## Non-Goals

- **Upstream plugin packages in `pkgs/`**: Packaging specific third-party or first-party Antigravity, Codex, or OpenCode plugins belongs in follow-up changes in `agent-plugins-nixpkgs` after the builders and modules land.
- **Cross-runtime plugin translation**: Converting Claude Code plugins (`.claude-plugin/plugin.json`, `hooks/hooks.json`) into Antigravity, Codex, or OpenCode plugins automatically is out of scope; each builder targets its runtime's native contract.
- **Managing interactive user state files**: Antigravity's `~/.gemini/config/config.json` (enable/disable toggles) and OpenCode's `~/.config/opencode/opencode.json` (when not explicitly requested) remain user-owned so interactive CLI/UI changes are never clobbered.
- **Workspace-scoped plugin configs**: Project-level `.agents/plugins.json`, `.agents/plugins/marketplace.json`, and `.opencode/plugins/` are checked into individual repositories rather than written by global user or system modules.

## Rabbit Holes

- **Universal lowest-common-denominator plugin format**: The four runtimes differ fundamentally in manifest schema, hook execution, and runtime model (shell/MCP bundles vs JS/TS modules); forcing one generic `mkPlugin` schema would leak runtime-specific edge cases everywhere.
- **Rewriting `mcp_config.json`, `.mcp.json`, or `hooks.json` payloads automatically**: Parsing and rewriting arbitrary commands inside builders creates brittle schema coupling; package-specific store-path substitutions stay in `postPatch`.
- **Pulling `home-manager` or `nix-darwin` into `flake.lock` for tests**: Standalone `nixpkgs.lib.evalModules` checks with minimal option stubs keep `flake.lock` fast and small.
- **Bundling npm dependencies on the fly at OpenCode startup**: Relying on Bun to fetch npm packages at runtime breaks offline reproducibility; `mkOpenCodePlugin` packages self-contained JS/TS artifacts built at Nix build time.

## Desired state

- `nhooey/agent-plugins-nix` owns all plugin builders (`lib.*`), consumer flake-parts modules (`flakeModules.*`), `homeManagerModules.default`, and `darwinModules.default`, with zero plugin package pins in its `flake.lock`.
- `agent-plugins-nixpkgs` consumes `agent-plugins-nix` as a pure package aggregator (mirroring `agent-skills-nixpkgs` consuming `agent-skills-nix`) and re-exports library and module outputs for backwards compatibility.
- Claude Code, Antigravity, Codex, and OpenCode each have native Nix builders, flake-parts modules, fixture-based checks, and declarative module wiring.
- All checks pass in both `agent-plugins-nix` and `agent-plugins-nixpkgs`.

### Check

- `nix flake check` passes in `agent-plugins-nix` and `agent-plugins-nixpkgs` across all runtime builders, flake modules, Home Manager and nix-darwin modules, and formatting checks.
