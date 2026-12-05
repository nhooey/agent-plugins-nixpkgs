---
state: implemented
needs:
  - shared-builder-primitives
touches:
  - repo:nhooey/agent-plugins-nix/lib/default.nix
  - repo:nhooey/agent-plugins-nix/tests/mk-codex-plugin.nix
  - repo:nhooey/agent-plugins-nix/tests/fixtures/codex-plugin
observed-commit: b3655bd
---

# `lib.mkCodexPlugin` builder

## Observed state

No builder packages OpenAI Codex CLI plugins (`plugin.json` or `.codex-plugin/plugin.json`, `.mcp.json`, and `skills/`).

## Desired state

- `lib.mkCodexPlugin pkgs { src, name ? null, version ? null, include ? null, excludeSkills ? [ ], hookModeHelper ? false, postPatch ? "" }` builds an overridable derivation (`codex-plugin-<name>-<version>`).
- Manifest is read from root `plugin.json` (falling back to `.codex-plugin/plugin.json` when root `plugin.json` is absent); `name` defaults to `manifest.name` and fails evaluation when unset, while `version` defaults to `manifest.version or "0"`.
- `include`, `excludeSkills`, JSON validation (`plugin.json`, `.codex-plugin/plugin.json`, `.mcp.json`), and opt-in `hookModeHelper` delegate to `lib/internal.nix`.
- When `manifest.skills` or `manifest.mcpServers` declares a relative path (`./...`), the build verifies that the referenced target exists inside `$out`.
- The derivation exposes `passthru = { codexPluginName = resolvedName; version = resolvedVersion; }`.
- `tests/mk-codex-plugin.nix` verifies root and legacy `.codex-plugin/plugin.json` layouts, `.mcp.json` validation, missing referenced path failure, `include`, `excludeSkills`, and `postPatch`.

## Transition

- Add `mkCodexPlugin` to `lib/default.nix` in `agent-plugins-nix`.
- Add fixture `tests/fixtures/codex-plugin/` with `plugin.json`, `.mcp.json`, `skills/`, and an excluded dev file.
- Add `tests/mk-codex-plugin.nix` and register it in `tests/default.nix`.
- Run `nix build --no-link .#checks.<system>.mk-codex-plugin`.
