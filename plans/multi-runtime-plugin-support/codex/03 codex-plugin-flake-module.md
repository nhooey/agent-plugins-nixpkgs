---
state: implemented
needs:
  - mk-codex-plugin
touches:
  - repo:nhooey/agent-plugins-nix/modules/codex-plugin.nix
  - repo:nhooey/agent-plugins-nix/flake.nix
  - repo:nhooey/agent-plugins-nix/tests/codex-plugin-flake-module.nix
observed-commit: b3655bd
---

# `flakeModules.codexPlugin` flake-parts module

## Observed state

No flake-parts module exists for repositories shipping an OpenAI Codex CLI plugin.

## Desired state

- `modules/codex-plugin.nix` is exported as `flakeModules.codexPlugin`.
- `perSystem.agent-plugins.codexPlugin` exposes `enable`, `src`, `name`, `version`, `include` (default `[ "plugin.json" ".codex-plugin/plugin.json" ".mcp.json" "skills" ]`), `excludeSkills`, `hookModeHelper`, `postPatch`, and `packageName` (default `"codex-plugin"`).
- When enabled, it builds `packages.${cfg.packageName}` via `lib.mkCodexPlugin` and, when numtide `devshell` is imported, adds `codex-plugin-build` writing `result-codex-plugin`.
- It coexists with `flakeModules.claudePlugin`, `flakeModules.antigravityPlugin`, and `flakeModules.openCodePlugin` in the same consumer flake without collisions.
- `tests/codex-plugin-flake-module.nix` verifies default `include`, `postPatch`, disabled no-op, conditional `devshells` command, and multi-runtime coexistence.

## Transition

- Create `modules/codex-plugin.nix` and export `flakeModules.codexPlugin` in `agent-plugins-nix/flake.nix`.
- Add `tests/codex-plugin-flake-module.nix` and register it in `tests/default.nix`.
- Run `nix build --no-link .#checks.<system>.codex-plugin-flake-module`.
