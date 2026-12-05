---
state: implemented
needs:
  - mk-antigravity-plugin
  - mk-antigravity-plugin-dir
  - antigravity-plugin-flake-module
---

# Antigravity plugin packaging

Nix builders and a flake-parts consumer module for native Antigravity plugins (`plugin.json`, `mcp_config.json`, root `hooks.json`, `rules/`, and `skills/`).

## Subsystem contract

- `lib.mkAntigravityPlugin` builds a single overridable plugin derivation with `passthru.antigravityPluginName` and `passthru.version`.
- `lib.mkAntigravityPluginDir` combines plugin derivations into a flat one-level store directory scanned by Antigravity's `plugins.json`.
- `flakeModules.antigravityPlugin` exposes `perSystem.agent-plugins.antigravityPlugin` for plugin repositories.

## Why it splits into leaves

1. `mk-antigravity-plugin` establishes the native Antigravity derivation contract, root `hooks.json` invariant, and opt-in `hookModeHelper`.
2. `mk-antigravity-plugin-dir` builds the one-level collection directory consumed by `plugins.json`.
3. `antigravity-plugin-flake-module` wraps `mkAntigravityPlugin` for external flake-parts consumers.

## Non-Goals

- Packaging specific third-party or first-party Antigravity plugins in `agent-plugins-nixpkgs/pkgs/`.
- Translating Claude Code or Gemini CLI extensions into Antigravity format.

## Desired state

- `lib.mkAntigravityPlugin`, `lib.mkAntigravityPluginDir`, and `flakeModules.antigravityPlugin` are exported from `agent-plugins-nix` (and re-exported from `agent-plugins-nixpkgs`).
- Each primitive is verified by a dedicated fixture-based check.

### Check

- `nix build --no-link .#checks.<system>.mk-antigravity-plugin .#checks.<system>.antigravity-plugin-dir .#checks.<system>.antigravity-plugin-flake-module` succeeds.
