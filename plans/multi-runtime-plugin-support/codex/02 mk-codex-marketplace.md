---
state: implemented
needs:
  - mk-codex-plugin
touches:
  - repo:nhooey/agent-plugins-nix/lib/default.nix
  - repo:nhooey/agent-plugins-nix/tests/codex-marketplace.nix
observed-commit: b3655bd
---

# `lib.mkCodexMarketplace` collection builder

## Observed state

`lib.mkMarketplace` generates Claude Code's `.claude-plugin/marketplace.json` schema, which differs from Codex's `marketplace.json` (`interface.displayName`, `source = { source = "local"; path = ...; }`, `policy`, `category`).
No builder produces a Codex local marketplace directory.

## Desired state

- `lib.mkCodexMarketplace pkgs { name ? "nix-pinned", displayName ? name, plugins, defaultInstallationPolicy ? "AVAILABLE", defaultAuthenticationPolicy ? "ON_INSTALL", defaultCategory ? "Productivity" }` builds a store directory (`codex-plugin-marketplace-<name>`) containing `marketplace.json` and `plugins/<codexPluginName>/` subdirectories.
- Duplicate `codexPluginName` values fail evaluation via `lib/internal.nix`, and plugins are copied symlink-free with executable bits preserved.
- `marketplace.json` lists each plugin with `name`, `source = { source = "local"; path = "./plugins/<codexPluginName>"; }`, `policy = { installation = ...; authentication = ...; }`, and `category`.
- `tests/codex-marketplace.nix` verifies `marketplace.json` schema, plugin directory layout, absence of symlinks, and duplicate-name rejection.

## Transition

- Add `mkCodexMarketplace` to `lib/default.nix` in `agent-plugins-nix`.
- Add `tests/codex-marketplace.nix` and register it in `tests/default.nix`.
- Run `nix build --no-link .#checks.<system>.codex-marketplace`.
