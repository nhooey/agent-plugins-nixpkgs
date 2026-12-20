# agent-plugins-nixpkgs

AI coding agent plugins packaged with Nix, backed by [`agent-plugins-nix`](https://github.com/nhooey/agent-plugins-nix).
[README.md](README.md) describes the packages, the modules and the library.

- `pkgs/` builds the vendored third-party plugins from sources pinned in `npins/sources.json`, builds `agentree-statusline`, `claffeinate`, `terminal-width` and `nix-devshell-cached-exports` from `flake = false` `*-src` flake inputs, and passes the other first-party plugins through from their repositories' flakes.
- `lib`, `flakeModules` (`claudePlugin`, `antigravityPlugin`, `codexPlugin`, `openCodePlugin`), `homeManagerModules.default` and `darwinModules.default` are re-exported from [`agent-plugins-nix`](https://github.com/nhooey/agent-plugins-nix).
- `.agents/skills.yaml` declares the project's AI skills from `agent-skills-nixpkgs`' `skill-packaging` family.
- `dev/flake-module.nix` defines the dev shell, formatter and checks.

## Managed and user plugins

A plugin someone develops goes in `userPlugins`, never `managedPlugins`: a managed `enabledPlugins` entry locks its name, so `claude --plugin-dir` can't load a working copy over it.
The README's [nix-darwin module](README.md#nix-darwin-module) section has the options and an example.

## Build and test

`nix develop` enters the dev shell; `menu` lists its commands.
Use standard flake commands to build, check, format and update inputs:

```bash
nix build --no-link .#cc-safety-net   # or any other package
nix flake check                       # run all checks in tests/ and formatting
nix fmt                               # format Nix and Markdown files through treefmt
nix flake update coding-agent-skills  # bump one flake input (or omit the name to bump all)
npins update cc-safety-net            # bump one vendored third-party pin (or omit the name to bump all)
nix eval --json .#packages.aarch64-darwin --apply builtins.attrNames
```
