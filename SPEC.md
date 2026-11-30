# Superhero Tycoon — game spec (integrator-owned, frozen)

A solo-player, PvE, **R15-only** Superhero Tycoon prototype built from scratch in Luau + Rojo. The goal is a playable prototype: polish the core loop and combat feel over content volume.

## Critical constraints

- Roblox, **R15 humanoid rigs only** (no R6).
- Server-authoritative: damage, cash, purchases, wave state, unlocks, and respawns are validated on the server. The client only sends intents and renders state.
- Heroes are Marvel/DC-**inspired in archetype only** — original names, colors, and symbols. No copyrighted names, logos, or assets.
- No paid assets. Built-in parts, materials, ParticleEmitters, and sounds only. Placeholder geometry is fine if it reads clearly.
- Real runnable Luau, not pseudo-code. Small, focused modules with Luau types where helpful.

## Core loop

1. Player spawns in a hero-selection area in a superhero city map and picks **one of four heroes**. Choice persists via DataStore.
2. On selection the character gets that hero's cosmetic style and the single starting ability: **Punch**. No other powers at first.
3. A **5-minute prep timer** starts. During prep the player builds the base tycoon (droppers → conveyors → seller) for cash, and spends cash on Base upgrades and Power rank upgrades.
4. When prep ends, **Wave 1** spawns. Enemies march toward the player's base and attack. The player fights with Punch and unlocked powers.
5. After a wave is cleared, a new 5-minute prep window begins. A new wave spawns every 5 minutes **regardless** — uncleared waves still count and the next wave stacks on top. The UI must communicate this clearly.
6. **Wave unlocks:** clear Wave 1 → Power Slot 1, Wave 2 → Slot 2, Wave 3 → Ultimate slot. Cash is still required to buy rank upgrades for each power.
7. Difficulty escalates every wave (count, HP, damage, speed, new types). **Every 5th wave is a boss wave.**

## The four heroes (original names)

| Hero | Archetype | Slot 1 | Slot 2 | Ultimate | Colors |
| --- | --- | --- | --- | --- | --- |
| **AEGIS PRIME** | Flying Brick | Flight (hold to ascend, sprint in air) | Ground Slam (AoE shockwave) | Meteor Dive | steel blue / gold |
| **VELOCITY** | Speedster | Speed Boost (faster + trail VFX) | Dash (burst, brief invulnerability) | Time Blitz (rapid AoE hits) | electric cyan / white |
| **INFERNO** | Elemental | Fireball (projectile) | Flame Barrier (DoT zone) | Inferno Storm (lingering fire field) | ember orange / crimson |
| **TECHSTRIKER** | Gadget/Tech | Grapple Hook (pull to point/enemy) | Recon Drone (auto-attacks nearby) | Orbital Strike | neon green / violet |

All heroes also have **Super-Strength / Rapid / Ignite / Energy** variants of the universal Punch via their power ranks; the base Punch (melee hitbox, cooldown, damage, knockback) is shared. Each hero has distinct cosmetic outfit parts and VFX colors defined in `src/Shared/heroes.luau`.

## Tycoon system

- Each player gets a personal base plot with a dropper area, conveyor line, and seller.
- Droppers spawn collectible crates on a timer; conveyors move them toward the seller; the seller converts crates into cash.
- Upgrade menu opens with **U**. Two tabs:
  - **Base:** dropper rate, conveyor speed, crate value multiplier, extra droppers, cosmetic base tier.
  - **Powers:** per-power rank upgrades with damage/cooldown stats and next-rank preview.
- Visual base tiers: the plot visibly upgrades (walls, lights, platforms) as tiers increase.

## Combat system

- **Punch:** R15 melee hitbox in front of the character; cooldown, damage, knockback; hit confirmation via sound + VFX + floating damage number.
- **Powers:** one module per ability with its own cooldown, range, damage, VFX, and animation. Projectiles use server-side hit detection or validated raycasts.
- **Health:** enemies have health bars; player has health and respawns at base after a short timer.
- **Status effects:** burn DoT, speed buff, brief invulnerability during dash.
- **Enemy AI:** chase the player/base, attack in range, avoid falling off the map.
- **Feedback:** damage numbers, hit flash, screen shake on big hits, cooldown indicators.

## Enemies & waves

Enemy types (part-built models with clear silhouettes):

| Type | Behavior |
| --- | --- |
| Thug | fast melee |
| Brute | slow, high-HP tank |
| Drone | ranged projectile |
| Boss | large, high HP, special attack (every 5th wave) |

Difficulty formula (tune in `src/Shared/config.luau`):

```text
count  = 5 + wave * 2
hp     = 30 * 1.25^(wave - 1)
damage = 8 + wave * 2
speed  = 14 + wave * 0.3          (studs/second)
boss   = 5x HP, 2x damage, every 5th wave
```

Wave manager (server): prep timer, spawn schedule, wave counter, "cleared" detection, announcements, and stacking of uncleared waves.

## Animations — R15 critical requirement

Use an **Animator inside the Humanoid** for ALL character animations.

- Custom Action-priority animations required for: Punch (all heroes), each hero's unique powers, Ground Slam, Dash, Flight pose, Fireball cast, Grapple throw, Drone deploy, Ultimates, enemy attacks.
- For each custom animation, provide a spec: rig = R15, keyframes with timestamps, body parts involved (e.g. RightUpperArm, RightLowerArm, torso twist, root motion), looped?, priority = Action, blend-in/out times.
- Example Punch spec: windup at 0.0s (arm pulled back, torso rotated), strike at 0.18s (arm fully extended forward), impact hold 0.22s, recover by 0.5s. Action priority, 0.1s blend in/out.
- **WALK, RUN, JUMP, IDLE, FALL, CLIMB must use standard Roblox R15 defaults** — do not customize. Custom Action animations must layer over them.
- Central config `src/Shared/animations.luau` holds Animation asset IDs and procedural keyframe specs. If an asset ID is unavailable (0), load nothing and fall back to tweens so the prototype is still playable. Document how to upload each Animation in Studio's Animation Editor and where to paste the ID.

## UI / UX

- **Hero Select** on first join: 4 cards with name, archetype, power preview, confirm button; locked/unlocked state from saved progress.
- **HUD:** health bar, cash counter, wave number, countdown to next wave, hero level, skill bar (keys 1–4) with cooldown overlays.
- **Upgrade Menu (U):** Base/Powers tabs, purchase buttons, cost and stat previews, affordability states.
- **Announcements:** wave incoming, wave cleared, power unlocked, boss warning.
- Responsive ScreenGuis built from standard Roblox UI elements.

## Data persistence

DataStore saves: chosen hero, cash, hero level, purchased upgrades, unlocked power slots, highest wave reached. Use `pcall`, defaults on failure, and throttled saves. Provide a developer reset via chat command `/resetdata` (gated by a test flag).

## Module map / ownership

| Area | Owner | Modules |
| --- | --- | --- |
| `src/Server/**`, `tests/server/**` | PC1 (`/pc1`) | `init.server`, `services/DataService`, `services/WaveService`, `services/TycoonService`, `services/CombatService`, `services/AbilityService`, `entities/Enemy`, `entities/Tycoon` |
| `src/Client/**`, `src/Gui/**`, `tests/client/**` | PC2 (`/pc2`) | `init.client`, `controllers/HeroSelectController`, `controllers/HUDController`, `controllers/UpgradeController`, `controllers/AbilityController`, `controllers/VFXController`, `controllers/AnimationController`, GUI builders |
| `src/Shared/**`, `src/Remotes/**` | Integrator (frozen) | `config`, `types`, `remotes`, `heroes`, `animations`, `enums`, `Remotes/init` |

## Acceptance criteria

- Tester joins, picks any of 4 heroes, and immediately uses a custom-animated Punch.
- They build droppers/conveyors/seller and earn cash; upgrades visibly apply.
- A 5-minute prep countdown runs, then Wave 1 spawns and enemies chase/attack; combat deals damage with animations, VFX, and hit feedback.
- Clearing waves unlocks power slots; buying power ranks with cash makes powers stronger.
- Waves escalate; a boss appears every 5th wave.
- Standard Roblox animations are used for movement; custom Action animations layer correctly.
- Progress persists across rejoins.
- Code is organized, documented, and runs without errors in Studio.

## Testing

Rojo: `rojo serve` then connect Studio. Toolchain in `%LOCALAPPDATA%\RobloxTools\bin`: `selene src`, `lune run tests`, `stylua src tests`.

## Known prototype limitations

- Placeholder geometry and no authored audio beyond built-in sounds.
- Animation IDs default to `0` — procedural tween fallback until assets are uploaded.
- Single-player scope; no matchmaking or multiplayer base interaction.
