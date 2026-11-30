# [SERVER] CombatService: Punch hitbox, damage, knockback, feedback

Owner: SERVER
Priority: high

## Goal
Server-authoritative melee combat with clear hit feedback.

## Acceptance criteria
- [ ] `UseAbility` with slot `Punch` is rate-limited by `Config.Punch.Cooldown`.
- [ ] Server computes a hitbox in front of the character using `Config.Punch.Range` and validates targets server-side.
- [ ] Damage is `Config.Punch.Damage` scaled by power ranks; knockback uses `Config.Punch.Knockback`.
- [ ] Fires `HitFeedback` with target, amount, critical, position, kind; fires `AbilityActivated` for VFX.
- [ ] Enemy deaths are reported to WaveService for clear detection.

## Notes
Depends on 001, 007, 008. Implement the hitbox test helper as a pure function where possible.

Claimed-by: PC1
Claimed-at: 2026-11-30T13:40:30Z
Blocked: `lune run tests` fails on shared runner paths (integrator task 020). Implementation complete; 23/23 server specs pass via local runner.

Completed-by: PC1
Completed-at: 2026-11-30T14:44:42Z
Summary: Implementation committed and verified; lune run tests passes 66/66.
