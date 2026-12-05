---
state: implemented
needs:
  - mk-codex-plugin
  - mk-codex-marketplace
  - codex-plugin-flake-module
---

# Codex plugin packaging

Nix builders and a flake-parts consumer module for OpenAI Codex CLI plugins (`plugin.json` or `.codex-plugin/plugin.json`, `.mcp.json`, `skills/`, and `marketplace.json`).

## Subsystem contract

- `lib.mkCodexPlugin` builds a single overridable plugin derivation with `passthru.codexPluginName` and `passthru.version`.
- `lib.mkCodexMarketplace` assembles a store collection and Codex `marketplace.json` manifest (referencing each plugin via `source.source = "local"` and relative `./plugins/<name>` paths).
- `flakeModules.codexPlugin` exposes `perSystem.agent-plugins.codexPlugin` for plugin repositories.

## Why it splits into leaves

1. `mk-codex-plugin` handles Codex manifest discovery (`plugin.json` with `.codex-plugin/plugin.json` fallback), `.mcp.json` validation, and `skills/` handling.
2. `mk-codex-marketplace` builds the local marketplace directory and `marketplace.json` schema consumed by `~/.agents/plugins/marketplace.json`.
3. `codex-plugin-flake-module` wraps `mkCodexPlugin` for external flake-parts consumers.

## Non-Goals

- Packaging specific third-party or first-party Codex plugins in `agent-plugins-nixpkgs/pkgs/`.
- Managing OpenAI authentication state or `~/.codex/config.toml` model settings.

## Desired state

- `lib.mkCodexPlugin`, `lib.mkCodexMarketplace`, and `flakeModules.codexPlugin` are exported from `agent-plugins-nix` (and re-exported from `agent-plugins-nixpkgs`).
- Each primitive is verified by a dedicated fixture-based check.

### Check

- `nix build --no-link .#checks.<system>.mk-codex-plugin .#checks.<system>.codex-marketplace .#checks.<system>.codex-plugin-flake-module` succeeds.
