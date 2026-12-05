---
state: proposed
needs:
  - extract-agent-plugins-nix
touches:
  - flake.nix
  - flake.lock
  - repo:nhooey/coding-agent-kanban-turns
  - repo:nhooey/git-skills
  - repo:nhooey/coding-agent-skills
observed-commit: b3655bd
---

# Migrate first-party plugin consumers to `agent-plugins-nix`

## Observed state

`coding-agent-kanban-turns` imports `agent-plugins-nixpkgs` for `flakeModules.claudePlugin`, requiring `agent-plugins-nixpkgs.follows = ""` in `agent-plugins-nixpkgs/flake.nix` to avoid a recursive lock copy.
`git-skills` takes `agent-plugins-nixpkgs` with `flake = false` to read `lib.mkClaudePlugin` without a circular flake dependency.

## Desired state

- `coding-agent-kanban-turns`, `git-skills`, and `coding-agent-skills` take `agent-plugins-nix` as their flake input for `lib.mkClaudePlugin` and `flakeModules.claudePlugin`.
- `agent-plugins-nixpkgs/flake.nix` has zero `agent-plugins-nixpkgs.follows = ""` workarounds and forwards `agent-plugins-nix.follows = "agent-plugins-nix"` to first-party plugin inputs.
- All first-party plugin checks pass in `agent-plugins-nixpkgs`.

## Transition

- Switch `coding-agent-kanban-turns`, `git-skills`, and `coding-agent-skills` from `agent-plugins-nixpkgs` to `agent-plugins-nix`.
- Update `agent-plugins-nixpkgs/flake.nix` to follow `agent-plugins-nix` on those inputs and bump `flake.lock`.
- Run `nix flake check` in `agent-plugins-nixpkgs`.
