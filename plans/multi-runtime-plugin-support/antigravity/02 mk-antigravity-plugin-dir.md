---
state: implemented
needs:
  - mk-antigravity-plugin
touches:
  - repo:nhooey/agent-plugins-nix/lib/default.nix
  - repo:nhooey/agent-plugins-nix/tests/antigravity-plugin-dir.nix
observed-commit: b3655bd
---

# `lib.mkAntigravityPluginDir` collection builder

## Observed state

Only `lib.mkMarketplace` exists for Claude Code marketplaces.
No builder assembles a flat one-level directory of Antigravity plugins for registration in `~/.gemini/config/plugins.json`.

## Desired state

- `lib.mkAntigravityPluginDir pkgs { name ? "nix-pinned", plugins }` builds a store directory (`antigravity-plugins-<name>`) containing one `<antigravityPluginName>/` subdirectory per plugin.
- Duplicate `antigravityPluginName` values fail evaluation via `lib/internal.nix`, and plugins are copied symlink-free with executable bits preserved.
- Each subdirectory contains root `plugin.json` and optional `mcp_config.json`, `hooks.json`, `rules/`, and `skills/`, matching Antigravity's one-level `plugins.json` scan.
- `tests/antigravity-plugin-dir.nix` verifies empty and multi-plugin collections, preserved executable bits, absence of symlinks, and duplicate-name rejection.

## Transition

- Add `mkAntigravityPluginDir` to `lib/default.nix` in `agent-plugins-nix`.
- Add `tests/antigravity-plugin-dir.nix` and register it in `tests/default.nix`.
- Run `nix build --no-link .#checks.<system>.antigravity-plugin-dir`.
