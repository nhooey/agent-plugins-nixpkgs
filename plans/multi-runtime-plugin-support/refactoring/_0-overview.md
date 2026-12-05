---
state: proposed
needs:
  - extract-agent-plugins-nix
  - migrate-first-party-consumers
  - shared-builder-primitives
---

# Refactoring to the ideal repository split

Extract the plugin builder library, flake-parts modules, and Home Manager / nix-darwin modules into `nhooey/agent-plugins-nix` (mirroring `agent-skills-nix` and `agent-skills-nixpkgs`), eliminate circular flake dependencies in first-party consumers, and factor shared builder primitives in `lib/`.

## Subsystem contract

- `agent-plugins-nix` carries zero third-party or first-party plugin package inputs in `flake.lock`.
- `agent-plugins-nixpkgs` imports `agent-plugins-nix` for all builders and modules, re-exporting them so downstream system configs keep working without immediate breakage.
- Shared `lib/` primitives (path filtering, skill exclusion, JSON validation, symlink-free copying, opt-in `hook-mode.sh` injection) are isolated and tested before adding Antigravity, Codex, and OpenCode builders.

## Why it splits into leaves

1. `extract-agent-plugins-nix` creates the standalone library and module flake with its own checks.
2. `migrate-first-party-consumers` removes the circular `agent-plugins-nixpkgs` inputs from `agent-plugins-nixpkgs` itself and first-party plugin repos.
3. `shared-builder-primitives` factors the common mechanics out of `mkClaudePlugin` and `mkMarketplace` so the three additional runtime builders reuse one tested core.

## Non-Goals

- Breaking changes to `services.agent-plugins.*` Claude Code options in `darwinModules.default`.
- Adding Antigravity, Codex, or OpenCode builders in this domain (owned by `antigravity/`, `codex/`, and `opencode/`).

## Desired state

- `nhooey/agent-plugins-nix` exists, passes `nix flake check`, and has no plugin package inputs in `flake.lock`.
- `agent-plugins-nixpkgs` and first-party plugin repos depend on `agent-plugins-nix` without `follows = ""` or `flake = false` workarounds.
- `lib/` in `agent-plugins-nix` exposes clean internal helpers ready for multi-runtime builders.

### Check

- `nix flake check` passes in `agent-plugins-nix` and `agent-plugins-nixpkgs`, and `flake.lock` in `agent-plugins-nix` contains no plugin source inputs.
