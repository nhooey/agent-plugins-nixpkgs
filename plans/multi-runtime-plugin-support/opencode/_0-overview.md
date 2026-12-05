---
state: implemented
needs:
  - mk-opencode-plugin
  - opencode-plugin-flake-module
---

# OpenCode plugin packaging

Nix builder and flake-parts consumer module for OpenCode JS/TS plugins auto-loaded from `~/.config/opencode/plugins/`.

## Subsystem contract

- `lib.mkOpenCodePlugin` packages a single-file (`.js` / `.ts`) or directory-based (`package.json` + entry point) OpenCode plugin derivation with `passthru.openCodePluginName`, `passthru.openCodePluginKind` (`"file"` or `"directory"`), and `passthru.version`.
- `flakeModules.openCodePlugin` exposes `perSystem.agent-plugins.openCodePlugin` for plugin repositories.

## Why it splits into leaves

1. `mk-opencode-plugin` establishes the single-file and directory plugin derivation contract, entry-point verification, and build-time `postPatch` hook for pre-bundled JS/TS assets.
2. `opencode-plugin-flake-module` wraps `mkOpenCodePlugin` for external flake-parts consumers.

## Non-Goals

- Runtime npm installation via Bun at OpenCode startup (Nix packages self-contained plugins).
- Packaging specific third-party or first-party OpenCode plugins in `agent-plugins-nixpkgs/pkgs/`.

## Desired state

- `lib.mkOpenCodePlugin` and `flakeModules.openCodePlugin` are exported from `agent-plugins-nix` (and re-exported from `agent-plugins-nixpkgs`).
- Both are verified by dedicated fixture-based checks.

### Check

- `nix build --no-link .#checks.<system>.mk-opencode-plugin .#checks.<system>.opencode-plugin-flake-module` succeeds.
