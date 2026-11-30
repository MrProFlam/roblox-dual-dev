# [SERVER] Lune tests for server pure helpers

Owner: SERVER
Priority: medium

## Goal
Cover the deterministic server logic so wave/upgrade math is safe to tune.

## Acceptance criteria
- [ ] `tests/server/config.spec.luau` asserts wave count/HP/damage/speed at waves 1, 5, 10 and boss detection at 5/10.
- [ ] Upgrade costs grow monotonically and return nil at max rank.
- [ ] `lune run tests` passes with all server tests included.

## Notes
Depends on 003, 005. Test Config directly — it is shared and readonly.

Claimed-by: PC1
Claimed-at: 2026-11-30T14:10:25Z
Blocked: `lune run tests` fails on shared runner paths (integrator task 020). Implementation complete; 35/35 server specs pass via local runner.

Completed-by: PC1
Completed-at: 2026-11-30T14:44:42Z
Summary: Implementation committed and verified; lune run tests passes 66/66.
