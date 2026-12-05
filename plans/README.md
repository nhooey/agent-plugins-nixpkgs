# Plans

Version-controlled declarative plan graphs for `agent-plugins-nixpkgs`.

## Active plans

| Plan                                                                   | Owns                                                                                                                          |
| ---------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| [Multi-runtime plugin support](multi-runtime-plugin-support/_0-overview.md) | Extracting `agent-plugins-nix`, shared builder primitives, and Antigravity, Codex, and OpenCode packaging plus module wiring. |

## Commands

```bash
plans status                # totals and domain rollups
plans ready                 # unblocked transitions grouped into parallel waves
plans check --stale         # validate schema, links, lifecycle, and observed commits
plans graph --format mermaid # export DAG with directory subgraphs
```
