---
state: implemented
needs:
  - mk-antigravity-plugin-dir
  - mk-codex-marketplace
  - mk-opencode-plugin
touches:
  - repo:nhooey/agent-plugins-nix/modules/home-manager.nix
  - repo:nhooey/agent-plugins-nix/flake.nix
  - repo:nhooey/agent-plugins-nix/tests/home-manager-module.nix
  - repo:nhooey/agent-plugins-nix/tests/lib/home-manager-eval.nix
observed-commit: b3655bd
---

# `homeManagerModules.default` for Antigravity, Codex, and OpenCode

## Observed state

No `homeManagerModules` output exists.
Antigravity (`~/.gemini/config/plugins.json`), Codex (`~/.agents/plugins/marketplace.json` and `~/.codex/plugins/`), and OpenCode (`~/.config/opencode/plugins/`) all store global plugin configuration per user under `$HOME`.

## Desired state

- `modules/home-manager.nix` is exported as `homeManagerModules.default` from `agent-plugins-nix` (and re-exported from `agent-plugins-nixpkgs`).
- `services.agent-plugins.antigravity` provides `enable`, `plugins`, `collectionName` (default `"nix-pinned"`), `configDir` (default `".gemini/config"`), `extraEntries`, `inherits`, and `hookModes`, writing `${configDir}/plugins.json` via `home.file` (leaving `~/.gemini/config/plugins/` free for local plugins).
- `services.agent-plugins.codex` provides `enable`, `plugins`, `marketplaceName` (default `"nix-pinned"`), `marketplaceDisplayName`, `marketplacePath` (default `".agents/plugins/marketplace.json"`), `installPlugins` (boolean, default `false`, symlinking each plugin into `.codex/plugins/<name>` when `true`), and `hookModes`, writing `${marketplacePath}` pointing at `lib.mkCodexMarketplace`.
- `services.agent-plugins.opencode` provides `enable`, `plugins`, `pluginsDir` (default `".config/opencode/plugins"`), and `extraConfigPlugins` (optional list, leaving `opencode.json` untouched when empty), symlinking each plugin into `${pluginsDir}/<name>.<ext>` (for `"file"` plugins) or `${pluginsDir}/<name>` (for `"directory"` plugins).
- When any enabled runtime sets non-empty `hookModes`, `home.sessionVariables.AGENT_HOOK_MODES` points to a merged store `hook-modes.json` (failing an assertion if two runtimes assign conflicting modes to the same hook name).
- Duplicate plugin names within any runtime fail a module assertion naming each duplicate once.
- Disabled runtimes write no `home.file` entries and set no session variables.
- `tests/lib/home-manager-eval.nix` and `tests/home-manager-module.nix` verify all three runtimes, assertions, merged `hookModes`, and disabled no-ops without adding `home-manager` as a flake input.

## Transition

- Create `modules/home-manager.nix` and export `homeManagerModules.default` in `agent-plugins-nix/flake.nix` (and re-export in `agent-plugins-nixpkgs/flake.nix`).
- Create `tests/lib/home-manager-eval.nix` and `tests/home-manager-module.nix`, and register `home-manager-module` in `tests/default.nix`.
- Run `nix build --no-link .#checks.<system>.home-manager-module`.
