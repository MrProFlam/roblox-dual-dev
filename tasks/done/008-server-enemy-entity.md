# [SERVER] Enemy entity, part-built models, and AI

Owner: SERVER
Priority: high

## Goal
Enemy classes built from Roblox parts with chase/attack AI and health.

## Acceptance criteria
- [ ] `src/Server/entities/Enemy.luau` supports Thug, Brute, Drone, Boss with distinct part-built silhouettes and `Enums.EnemyKind`.
- [ ] Stats come from wave formulas in Config; boss gets 5x HP and 2x damage.
- [ ] AI: chase the player's base/character, attack in range, avoid falling off the map, die and report to WaveService.
- [ ] Periodic `EnemySnapshot` events give the client positions and health for health bars.
- [ ] Health bar BillboardGui is created server-side or described to the client through the snapshot (client owns rendering).

## Notes
Depends on 003. No external assets — parts only.

Claimed-by: PC1
Claimed-at: 2026-11-30T13:57:50Z
Blocked: `lune run tests` fails on shared runner paths (integrator task 020). Implementation complete; 29/29 server specs pass via local runner.

Completed-by: PC1
Completed-at: 2026-11-30T14:44:42Z
Summary: Implementation committed and verified; lune run tests passes 66/66.
