# [CLIENT] R15 Action animation controller with fallback

Owner: CLIENT
Priority: high

## Goal
Play custom Action-priority animations over the standard Roblox R15 defaults.

## Acceptance criteria
- [x] `src/Client/controllers/AnimationController.luau` gets the Humanoid's `Animator` and loads animations from `src/Shared/animations.luau`.
- [x] When `AnimSpec.Id == 0`, skip loading and use a tween/particle fallback; never error or block play.
- [x] Custom animations use `Enum.AnimationPriority.Action`; walk/run/jump/idle/fall/climb remain Roblox defaults.
- [x] Plays the correct animation on `AbilityActivated` and `HitFeedback` events, keyed by hero + slot.
- [x] Documents in code how to upload an Animation in Studio's Animation Editor and paste its ID into `animations.luau`.

## Notes
Depends on 011. Do not edit `src/Shared/animations.luau`.
Claimed-by: PC2
Claimed-at: 2026-11-30T13:30:56Z
Completed-by: PC2
Summary: Added AnimationController (Animator loading, Action priority, zero-ID tween/particle fallback, hero+slot event mapping) with upload docs and 4 tests.
