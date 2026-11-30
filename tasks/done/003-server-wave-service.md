# [SERVER] WaveService: prep timer, waves, difficulty, announcements

Owner: SERVER
Priority: high

## Goal
Server-owned wave manager implementing the 5-minute prep / wave loop.

## Acceptance criteria
- [ ] `src/Server/services/WaveService.luau` runs a 300s prep countdown (Config.PrepSeconds), then starts the wave.
- [ ] Wave N uses `Config.WaveCount/WaveHP/WaveDamage/WaveSpeed` and boss scaling every 5th wave.
- [ ] "Cleared" detection when all enemies from the current wave die; emits `waveCleared` announcement and a new prep window.
- [ ] A new wave spawns on schedule even if the previous one was not cleared — waves stack and the UI is told via `Announcement`.
- [ ] Power slots unlock after waves 1, 2, 3 per `Config.PowerUnlockWave` and fire `PowerUnlocked`.
- [ ] `tests/server/wave-service.spec.luau` tests the pure difficulty formulas and boss detection.

## Notes
Use `RunService.Heartbeat` or a tick-based accumulator, no `wait()` loops with hard-coded timing. Depends on 001, 008.

Claimed-by: PC1
Claimed-at: 2026-11-30T13:10:30Z
Blocked: `lune run tests` fails on shared runner paths (integrator task 020). Implementation complete; 12/12 server specs pass via local runner.

Completed-by: PC1
Completed-at: 2026-11-30T14:44:42Z
Summary: Implementation committed and verified; lune run tests passes 66/66.
