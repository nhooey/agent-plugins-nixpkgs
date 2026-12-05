---
state: proposed
needs:
  - refactoring-goal
  - antigravity-goal
  - codex-goal
  - opencode-goal
  - modules-goal
touches:
  - repo:nhooey/agent-plugins-nix/README.md
  - repo:nhooey/agent-plugins-nix/AGENTS.md
  - README.md
  - AGENTS.md
  - flake.nix
observed-commit: b3655bd
---

# Documentation and full check verification

## Observed state

`README.md`, `AGENTS.md`, and `flake.nix`'s description describe `agent-plugins-nixpkgs` as a Claude Code-only combined library and package flake.

## Desired state

- `agent-plugins-nix/README.md` and `agent-plugins-nix/AGENTS.md` document the library builders, flake-parts modules, `homeManagerModules.default`, `darwinModules.default`, and fixture checks across Claude Code, Antigravity, Codex, and OpenCode.
- `agent-plugins-nixpkgs/README.md`, `AGENTS.md`, and `flake.nix`'s description reflect its role as the multi-runtime package aggregator backed by `agent-plugins-nix` (matching `agent-skills-nixpkgs` and `agent-skills-nix`).
- `nix flake check` (including `formatting` and `markdown-sentence-per-line`) passes in both `agent-plugins-nix` and `agent-plugins-nixpkgs`.

## Transition

- Write `README.md` and `AGENTS.md` in `agent-plugins-nix`, and update `README.md`, `AGENTS.md`, and `flake.nix` description in `agent-plugins-nixpkgs`.
- Run `nix flake check` in both repositories and confirm every check passes.
