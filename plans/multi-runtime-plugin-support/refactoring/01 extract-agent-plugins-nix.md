---
state: implemented
touches:
  - repo:nhooey/agent-plugins-nix
  - flake.nix
  - lib/default.nix
  - modules/claude-plugin.nix
  - modules/darwin.nix
observed-commit: b3655bd
---

# Extract `agent-plugins-nix` library and module flake

## Observed state

`agent-plugins-nixpkgs` holds `lib/` (`mkClaudePlugin`, `mkMarketplace`, `mkSafetyNetHome`, `hook-mode.sh`), `modules/claude-plugin.nix`, and `modules/darwin.nix` in the same flake as all vendored and first-party plugin package pins (`pkgs/`, `flake.lock`).
No `agent-plugins-nix` repository exists, unlike the `agent-skills-nix` / `agent-skills-nixpkgs` pair.

## Desired state

- `nhooey/agent-plugins-nix` is a standalone flake whose inputs are strictly infrastructure (`nixpkgs`, `flake-parts`, `devshell`, `treefmt-nix`, `document-skills`).
- `agent-plugins-nix` exports `lib`, `flakeModules.claudePlugin`, `darwinModules.default`, `formatter`, `devShells.default`, and `checks` covering library builders, `claude-plugin-flake-module`, `hook-mode`, `marketplace`, `safety-net-home`, and `darwin-module` (using fixtures rather than upstream plugin packages).
- `agent-plugins-nixpkgs` takes `agent-plugins-nix` as a flake input, delegates `lib`, `flakeModules`, and `darwinModules` to it (preserving full backwards compatibility for downstream callers), and keeps `pkgs/`, `safetyNetRulebooks`, and package-level checks (`vendored-plugins`, `first-party-plugins`, `cc-safety-net-hook`, `safety-net-rulebooks`).

## Transition

- Create `nhooey/agent-plugins-nix` with `lib/`, `modules/`, fixture-based `tests/`, `devshell.nix`, and `skills-devshell/`.
- Verify `nix flake check` passes in `agent-plugins-nix`.
- Update `agent-plugins-nixpkgs/flake.nix` to add `inputs.agent-plugins-nix` and re-export `lib`, `flakeModules`, and `darwinModules` from `inputs.agent-plugins-nix`, removing the duplicated `lib/` and `modules/` definitions.
- Run `nix flake check` in `agent-plugins-nixpkgs` and confirm all existing checks pass unchanged.
