# [CLIENT] Upgrade menu (Base / Powers tabs)

Owner: CLIENT
Priority: high

## Goal
Menu opened with U, with two tabs and purchase buttons.

## Acceptance criteria
- [x] `src/Gui/UpgradeGui.luau` has Base and Powers tabs.
- [x] Base tab lists dropperRate, conveyorSpeed, crateValue, extraDropper, baseTier with current rank, next-rank cost from `Config.UpgradeCost`, and affordability state.
- [x] Powers tab lists Slot1/Slot2/Ultimate with rank, damage/cooldown preview, cost, and locked state from `unlockedSlots`.
- [x] Purchase button fires `RequestUpgrade` with only `{ category, key }`.
- [x] Menu visibility toggles with U and closes on phase change to Wave.

## Notes
Depends on 011, 013. Never send cost or rank from the client.
Claimed-by: PC2
Claimed-at: 2026-11-30T13:10:48Z
Completed-by: PC2
Summary: Added UpgradeGui (Base/Powers tabs, costs from Config, locked states, U toggle, Wave close) with pure row helpers and 3 new tests.
