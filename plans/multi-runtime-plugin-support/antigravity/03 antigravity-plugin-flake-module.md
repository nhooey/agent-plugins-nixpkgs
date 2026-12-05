---
state: implemented
needs:
  - mk-antigravity-plugin
touches:
  - repo:nhooey/agent-plugins-nix/modules/antigravity-plugin.nix
  - repo:nhooey/agent-plugins-nix/flake.nix
  - repo:nhooey/agent-plugins-nix/tests/antigravity-plugin-flake-module.nix
observed-commit: b3655bd
---

# `flakeModules.antigravityPlugin` flake-parts module

## Observed state

Only `flakeModules.claudePlugin` exists for plugin repositories.
No flake-parts module builds an Antigravity plugin package.

## Desired state

- `modules/antigravity-plugin.nix` is exported as `flakeModules.antigravityPlugin`.
- `perSystem.agent-plugins.antigravityPlugin` exposes `enable`, `src`, `name`, `version`, `include` (default `[ "plugin.json" "hooks.json" "mcp_config.json" "rules" "skills" "hooks" "scripts" "bin" ]`), `excludeSkills`, `hookModeHelper`, `postPatch`, and `packageName` (default `"antigravity-plugin"`).
- When enabled, it builds `packages.${cfg.packageName}` via `lib.mkAntigravityPlugin` and, when numtide `devshell` is imported, adds `antigravity-plugin-build` writing `result-antigravity-plugin`.
- It coexists with `flakeModules.claudePlugin` in the same consumer flake without collisions.
- `tests/antigravity-plugin-flake-module.nix` verifies default `include`, `postPatch`, disabled no-op, conditional `devshells` command, and coexistence with `flakeModules.claudePlugin`.

## Transition

- Create `modules/antigravity-plugin.nix` and export `flakeModules.antigravityPlugin` in `agent-plugins-nix/flake.nix`.
- Add `tests/antigravity-plugin-flake-module.nix` and register it in `tests/default.nix`.
- Run `nix build --no-link .#checks.<system>.antigravity-plugin-flake-module`.
