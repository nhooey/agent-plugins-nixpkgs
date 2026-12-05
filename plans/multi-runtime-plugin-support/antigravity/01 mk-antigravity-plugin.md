---
state: implemented
needs:
  - shared-builder-primitives
touches:
  - repo:nhooey/agent-plugins-nix/lib/default.nix
  - repo:nhooey/agent-plugins-nix/tests/mk-antigravity-plugin.nix
  - repo:nhooey/agent-plugins-nix/tests/fixtures/antigravity-plugin
observed-commit: b3655bd
---

# `lib.mkAntigravityPlugin` builder

## Observed state

Only `lib.mkClaudePlugin` exists, targeting `.claude-plugin/plugin.json` and always injecting `lib/hook-mode.sh`.
No builder supports Antigravity's native root `plugin.json`, `mcp_config.json`, root `hooks.json`, `rules/`, and `skills/` layout.

## Desired state

- `lib.mkAntigravityPlugin pkgs { src, name ? null, version ? null, include ? null, excludeSkills ? [ ], hookModeHelper ? false, postPatch ? "" }` builds an overridable derivation (`antigravity-plugin-<name>-<version>`).
- Manifest `plugin.json` is read from the root of `src` (in place when `src` is a path); `name` defaults to `manifest.name` and fails evaluation when neither `manifest.name` nor `name` is set, while `version` defaults to `manifest.version or "0"`.
- `include`, `excludeSkills`, JSON validation (`plugin.json`, `hooks.json`, `mcp_config.json`), and opt-in `hookModeHelper` delegate to `lib/internal.nix`.
- Build validation rejects a plugin containing `hooks/hooks.json` without a root `hooks.json`, preventing silent hook misfires under native Antigravity discovery.
- The derivation exposes `passthru = { antigravityPluginName = resolvedName; version = resolvedVersion; }`.
- `tests/mk-antigravity-plugin.nix` verifies full layout, `include`, `excludeSkills`, unknown-skill build failure, `hooks/hooks.json`-without-root failure, opt-in `hookModeHelper`, and `postPatch`.

## Transition

- Add `mkAntigravityPlugin` to `lib/default.nix` in `agent-plugins-nix`.
- Add fixture `tests/fixtures/antigravity-plugin/` with `plugin.json`, `mcp_config.json`, `hooks.json`, `rules/AGENTS.md`, `skills/`, and an excluded dev file.
- Add `tests/mk-antigravity-plugin.nix` and register it in `tests/default.nix`.
- Run `nix build --no-link .#checks.<system>.mk-antigravity-plugin`.
