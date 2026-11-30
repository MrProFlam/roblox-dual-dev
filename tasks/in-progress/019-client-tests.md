# [CLIENT] Lune tests for pure client helpers

Owner: CLIENT
Priority: medium

## Goal
Cover formatting and cooldown math without requiring Roblox services.

## Acceptance criteria
- [ ] `tests/client/format.spec.luau` tests countdown formatting (300 → "5:00", 65 → "1:05", 0 → "0:00").
- [ ] `tests/client/cooldown.spec.luau` tests ready/not-ready transitions and overlay fractions.
- [ ] `lune run tests` passes with client tests included.

## Notes
Depends on 013, 015. Keep helpers free of `game` references so Lune can run them.
Claimed-by: PC2
Claimed-at: 2026-11-30T14:02:50Z
