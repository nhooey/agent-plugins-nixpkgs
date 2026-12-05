---
state: implemented
needs:
  - shared-builder-primitives
touches:
  - repo:nhooey/agent-plugins-nix/lib/default.nix
  - repo:nhooey/agent-plugins-nix/tests/mk-opencode-plugin.nix
  - repo:nhooey/agent-plugins-nix/tests/fixtures/opencode-plugin
observed-commit: b3655bd
---

# `lib.mkOpenCodePlugin` builder

## Observed state

No builder packages OpenCode JS/TS plugin files or directories for `~/.config/opencode/plugins/`.

## Desired state

- `lib.mkOpenCodePlugin pkgs { src, name ? null, version ? null, entry ? null, include ? null, postPatch ? "" }` builds an overridable derivation (`opencode-plugin-<name>-<version>`).
- When `src` is a single `.js` or `.ts` file (or `entry` names one inside a directory and single-file output is selected), the output is a single file with `passthru.openCodePluginKind = "file"` and `passthru.openCodePluginExt` (`".js"` or `".ts"`).
- When `src` is a plugin directory containing `package.json`, `name` and `version` default to `package.json`'s `name` (sanitized for directory names) and `version`, `package.json` is validated as JSON, the resolved entry point (`entry` or `package.json`'s `main` / `index.ts` / `index.js`) is verified to exist, and `passthru.openCodePluginKind = "directory"`.
- `include` delegates to `lib/internal.nix` for directory plugins, and `postPatch` runs inside `$out` (e.g., to copy a pre-bundled JS artifact built by `esbuild` or `bun`).
- The derivation exposes `passthru = { openCodePluginName = resolvedName; version = resolvedVersion; openCodePluginKind = ...; }`.
- `tests/mk-opencode-plugin.nix` verifies both single-file `.ts`/`.js` plugins and directory plugins (`package.json` + `index.ts`), missing entry-point failure, `include`, and `postPatch`.

## Transition

- Add `mkOpenCodePlugin` to `lib/default.nix` in `agent-plugins-nix`.
- Add fixtures under `tests/fixtures/opencode-plugin/` for both single-file and directory plugin forms.
- Add `tests/mk-opencode-plugin.nix` and register it in `tests/default.nix`.
- Run `nix build --no-link .#checks.<system>.mk-opencode-plugin`.
