# [SERVER] AbilityService framework and per-hero power execution

Owner: SERVER
Priority: high

## Goal
A single framework module plus one module per hero power, all server-validated.

## Acceptance criteria
- [ ] `src/Server/services/AbilityService.luau` dispatches `UseAbility` intents to a power module based on `GameState.hero` and slot.
- [ ] Slots are gated by `unlockedSlots` and `Config.PowerUnlockWave`; ultimate requires slot 3.
- [ ] Each power module (Flight, SpeedBoost, Dash, Fireball, FlameBarrier, Grapple, ReconDrone, GroundSlam, MeteorDive, TimeBlitz, InfernoStorm, OrbitalStrike) has its own cooldown, range, and damage from `src/Shared/heroes.luau` and `Config`.
- [ ] Projectiles/areas use server-side raycasts or overlap checks; the client never supplies damage.
- [ ] Status effects (burn DoT, speed buff, dash invulnerability) are applied server-side and ticked centrally.
- [ ] `AbilityActivated` is fired with hero + slot + origin for client VFX/animation.

## Notes
Depends on 001, 006, 008. Keep a registry table so adding a power is one line.

Claimed-by: PC1
Claimed-at: 2026-11-30T13:50:30Z
Blocked: `lune run tests` fails on shared runner paths (integrator task 020). Implementation complete; 26/26 server specs pass via local runner.

Completed-by: PC1
Completed-at: 2026-11-30T14:44:42Z
Summary: Implementation committed and verified; lune run tests passes 66/66.
