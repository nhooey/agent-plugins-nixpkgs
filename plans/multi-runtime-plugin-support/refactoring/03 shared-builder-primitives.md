---
state: implemented
needs:
  - extract-agent-plugins-nix
touches:
  - repo:nhooey/agent-plugins-nix/lib/default.nix
  - repo:nhooey/agent-plugins-nix/lib/internal.nix
observed-commit: b3655bd
---

# Factor shared builder primitives in `agent-plugins-nix`

## Observed state

`lib/default.nix` implements `include` (`lib.fileset.toSource`), `excludeSkills`, `lib/hook-mode.sh` substitution, and symlink-free `cp -RL` collection copying inline inside `mkClaudePlugin` and `mkMarketplace`.
Duplicating those blocks across Antigravity, Codex, and OpenCode builders would scatter subtle invariants (such as unknown-skill errors, duplicate-name checks, and symlink rejection).

## Desired state

- `lib/internal.nix` in `agent-plugins-nix` provides pure, reusable helpers:
  - `filterSource { src, include, caller }` for `lib.fileset.toSource` path filtering with clear error messages when `include != null` and `src` is not a path.
  - `removeExcludedSkills excludeSkills` shell snippet failing on missing `skills/<name>` directories.
  - `installHookModeHelper { pkgs, pluginName }` shell snippet substituting pinned `jq` into `lib/hook-mode.sh` and failing if the target exists.
  - `validateJsonFiles { pkgs, files }` shell snippet verifying optional JSON manifests with `jq empty`.
  - `assertUniqueNames { attr, plugins, caller }` failing evaluation with a deduplicated list of conflicting plugin names.
  - `copySymlinkFree { plugins, nameAttr }` shell snippet running `cp -RL` and failing if any symlink remains in `$out`.
- `mkClaudePlugin` and `mkMarketplace` delegate to `lib/internal.nix` with identical derivations and all Claude Code tests passing unchanged.

## Transition

- Extract the shared helpers into `lib/internal.nix` in `agent-plugins-nix`.
- Refactor `mkClaudePlugin` and `mkMarketplace` in `lib/default.nix` to call `lib/internal.nix`.
- Run `nix flake check` in `agent-plugins-nix` to confirm zero behavioral regressions.
