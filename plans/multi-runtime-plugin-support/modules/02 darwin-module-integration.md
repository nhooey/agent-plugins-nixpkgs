---
state: implemented
needs:
  - home-manager-module
touches:
  - repo:nhooey/agent-plugins-nix/modules/darwin.nix
  - repo:nhooey/agent-plugins-nix/tests/darwin-module.nix
  - repo:nhooey/agent-plugins-nix/tests/lib/darwin-activation.nix
observed-commit: b3655bd
---

# Optional nix-darwin multi-runtime integration

## Observed state

`modules/darwin.nix` manages Claude Code plugins under `services.agent-plugins.*`, writing `/Library/Application Support/ClaudeCode/managed-settings.d/<dropInName>` in `system.activationScripts.postActivation.text`.
It has no Antigravity, Codex, or OpenCode options.

## Desired state

- All Claude Code `services.agent-plugins.*` options and activation behavior remain unchanged when `antigravity.enable`, `codex.enable`, and `opencode.enable` are `false` (their defaults).
- `services.agent-plugins.{antigravity,codex,opencode}` in `modules/darwin.nix` mirror the `homeManagerModules.default` options plus `user` (target macOS username) and `homeDirectory` (defaulting to `"/Users/${user}"`).
- Each enabled runtime installs its config or plugin links owned by `user` under `homeDirectory` during `postActivation`, working independently of `services.agent-plugins.enable` (Claude Code).
- Duplicate plugin names or enabling a per-user runtime with an empty `user` fails a module assertion.
- `tests/darwin-module.nix` verifies per-runtime activation, combined Claude Code + multi-runtime activation, disabled no-ops, and assertion failures.

## Transition

- Add the optional `antigravity`, `codex`, and `opencode` submodules, assertions, and activation snippets to `modules/darwin.nix` in `agent-plugins-nix`.
- Extend `tests/lib/darwin-activation.nix` and `tests/darwin-module.nix` to cover all three runtimes.
- Run `nix build --no-link .#checks.<system>.darwin-module`.
