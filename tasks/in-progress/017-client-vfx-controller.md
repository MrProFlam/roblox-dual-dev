# [CLIENT] VFX and hit feedback

Owner: CLIENT
Priority: high

## Goal
Visual feedback for combat driven by server events.

## Acceptance criteria
- [ ] `src/Client/controllers/VFXController.luau` spawns floating damage numbers from `HitFeedback` at `position`.
- [ ] Hit flash, screen shake on big hits, ParticleEmitters using hero `VFXColor` for abilities from `AbilityActivated`.
- [ ] Speed trail for Velocity, fire particles for Inferno, tech glints for Techstriker, blue aura for Aegis Prime.
- [ ] Enemy health bars rendered from `EnemySnapshot` BillboardGuis.
- [ ] All effects are cosmetic only; no gameplay values computed here.

## Notes
Depends on 011, 016. Use built-in particles and sounds only.
Claimed-by: PC2
Claimed-at: 2026-11-30T13:41:23Z
