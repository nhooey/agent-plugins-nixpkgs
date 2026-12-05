---
state: implemented
needs:
  - home-manager-module
  - darwin-module-integration
---

# Home Manager and nix-darwin module wiring

Declarative installation of Nix-built Antigravity, Codex, and OpenCode plugins via Home Manager, with optional per-user nix-darwin integration alongside Claude Code managed settings.

## Subsystem contract

- `homeManagerModules.default` exposes `services.agent-plugins.{antigravity,codex,opencode}` managing per-user files via `home.file` (and optional `home.sessionVariables.AGENT_HOOK_MODES`).
- `darwinModules.default` preserves all Claude Code `services.agent-plugins.*` behavior unchanged and adds optional per-user `services.agent-plugins.{antigravity,codex,opencode}` activation for macOS hosts without Home Manager.

## Why it splits into leaves

1. `home-manager-module` defines the canonical `services.agent-plugins.{antigravity,codex,opencode}` option schemas, generated files, assertions, and standalone `evalModules` harness.
2. `darwin-module-integration` reuses those generated artifacts inside `modules/darwin.nix` for optional macOS activation without breaking Claude Code managed settings.

## Non-Goals

- Writing `~/.gemini/config/config.json` (Antigravity interactive toggles) or `~/.codex/config.toml`.
- Managing Claude Code managed settings in `homeManagerModules.default` (requires root-owned `/Library/Application Support/ClaudeCode/managed-settings.d/`).

## Desired state

- `homeManagerModules.default` and `darwinModules.default` both wire Antigravity, Codex, and OpenCode declaratively.
- Both modules are tested via standalone `nixpkgs.lib.evalModules` checks without pulling `home-manager` or `nix-darwin` into `flake.lock`.

### Check

- `nix build --no-link .#checks.<system>.home-manager-module .#checks.<system>.darwin-module` succeeds.
