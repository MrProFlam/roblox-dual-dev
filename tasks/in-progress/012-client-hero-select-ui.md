# [CLIENT] Hero Select screen

Owner: CLIENT
Priority: high

## Goal
First-join hero selection UI with four cards and confirm.

## Acceptance criteria
- [ ] `src/Gui/HeroSelectGui.luau` builds a ScreenGui with four cards from `src/Shared/heroes.luau`.
- [ ] Each card shows name, archetype, power preview (slot names/descriptions), and hero colors/symbol.
- [ ] Locked/disabled state driven by saved progress in `GameState` (a hero already chosen disables the cards).
- [ ] Confirm button fires `SelectHero` with the hero id only; client does not persist anything locally.
- [ ] Screen hides on `PhaseChanged(Prep)`.

## Notes
Depends on 011. Use only built-in UI elements.
Claimed-by: PC2
Claimed-at: 2026-11-30T12:50:36Z
