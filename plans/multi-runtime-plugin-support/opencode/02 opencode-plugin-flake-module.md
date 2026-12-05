---
state: implemented
needs:
  - mk-opencode-plugin
touches:
  - repo:nhooey/agent-plugins-nix/modules/opencode-plugin.nix
  - repo:nhooey/agent-plugins-nix/flake.nix
  - repo:nhooey/agent-plugins-nix/tests/opencode-plugin-flake-module.nix
observed-commit: b3655bd
---

# `flakeModules.openCodePlugin` flake-parts module

## Observed state

No flake-parts module exists for repositories shipping an OpenCode plugin.

## Desired state

- `modules/opencode-plugin.nix` is exported as `flakeModules.openCodePlugin`.
- `perSystem.agent-plugins.openCodePlugin` exposes `enable`, `src`, `name`, `version`, `entry`, `include` (default `[ "package.json" "index.ts" "index.js" "dist" "src" ]`), `postPatch`, and `packageName` (default `"opencode-plugin"`).
- When enabled, it builds `packages.${cfg.packageName}` via `lib.mkOpenCodePlugin` and, when numtide `devshell` is imported, adds `opencode-plugin-build` writing `result-opencode-plugin`.
- It coexists with `flakeModules.claudePlugin`, `flakeModules.antigravityPlugin`, and `flakeModules.codexPlugin` in the same consumer flake without collisions.
- `tests/opencode-plugin-flake-module.nix` verifies default `include`, `postPatch`, disabled no-op, conditional `devshells` command, and multi-runtime coexistence.

## Transition

- Create `modules/opencode-plugin.nix` and export `flakeModules.openCodePlugin` in `agent-plugins-nix/flake.nix`.
- Add `tests/opencode-plugin-flake-module.nix` and register it in `tests/default.nix`.
- Run `nix build --no-link .#checks.<system>.opencode-plugin-flake-module`.
