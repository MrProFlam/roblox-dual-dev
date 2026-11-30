# [SERVER] TycoonService: droppers, conveyors, seller, cash payout

Owner: SERVER
Priority: high

## Goal
Build and run the personal base machinery loop entirely on the server.

## Acceptance criteria
- [ ] `src/Server/services/TycoonService.luau` creates a plot per player with dropper area, conveyor line, and seller at `Config.Tycoon.SellerPosition`.
- [ ] Droppers spawn part crates on `BaseDropInterval` adjusted by `dropperRate`; conveyors move them at `BaseConveyorSpeed` adjusted by `conveyorSpeed`.
- [ ] Seller removes crates and credits cash using `BaseCrateValue` × `crateValue` multiplier; fires `CashChanged`.
- [ ] Extra droppers and base tier from upgrades visibly change the plot on the server (part count / materials).
- [ ] All crate values and timers are server-computed; client sends no cash values.

## Notes
Depends on 001, 005. Keep the pure payout formula testable.

Claimed-by: PC1
Claimed-at: 2026-11-30T13:20:30Z
Blocked: `lune run tests` fails on shared runner paths (integrator task 020). Implementation complete; 16/16 server specs pass via local runner.

Completed-by: PC1
Completed-at: 2026-11-30T14:44:42Z
Summary: Implementation committed and verified; lune run tests passes 66/66.
