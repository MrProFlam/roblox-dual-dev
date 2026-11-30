# [SERVER] Upgrade request validation and purchase

Owner: SERVER
Priority: high

## Goal
Handle `RequestUpgrade` with strict server-side validation and cost deduction.

## Acceptance criteria
- [ ] Only categories `Base`/`Powers` and keys present in `Config.Upgrade` are accepted.
- [ ] Cost comes only from `Config.UpgradeCost(category, key, rank)`; never from client data.
- [ ] Reject if player lacks cash, rank is maxed, or slot is not unlocked (Powers).
- [ ] On success: deduct cash, increment rank in `PlayerData`, save, fire `CashChanged` and `StateUpdated`.
- [ ] `tests/server/upgrade-handler.spec.luau` covers max rank, insufficient cash, and unknown key.

## Notes
Depends on 001. Do not trust any number in `UpgradeRequest` other than `category` and `key`.

Claimed-by: PC1
Claimed-at: 2026-11-30T13:30:30Z
Blocked: `lune run tests` fails on shared runner paths (integrator task 020). Implementation complete; 20/20 server specs pass via local runner.

Completed-by: PC1
Completed-at: 2026-11-30T14:44:42Z
Summary: Implementation committed and verified; lune run tests passes 66/66.
