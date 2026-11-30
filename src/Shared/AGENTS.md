# Shared contract — integrator-owned (frozen)

Files in this folder are frozen for both `/pc1` and `/pc2` runs. If an agent needs a change here, it must create a `tasks/todo/[INTEGRATOR] ...` file and stop. The integrator edits these files, commits, and pushes; then the blocked task can continue.

| File | Purpose |
| --- | --- |
| `remotes.luau` | Canonical RemoteEvent / RemoteFunction names |
| `types.luau` | PlayerData, GameState, AbilityIntent, UpgradeRequest, feedback types |
| `enums.luau` | Phase, AbilitySlot, UpgradeCategory, EnemyKind, AnnouncementKind |
| `config.luau` | All balance knobs + wave/cost helper functions |
| `heroes.luau` | The four original hero definitions, powers, colors |
| `animations.luau` | R15 Action animation specs and asset ID slots (0 = tween fallback) |

Movement animations (walk/run/jump/idle/fall/climb) are Roblox R15 defaults and are intentionally not listed in `animations.luau`.
