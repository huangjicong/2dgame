# Stickman Brawler Phase 1 Design

## Goal

Make the stickman brawler feel good to play before adding more content: responsive movement, readable combat, useful defensive options, and less chaotic enemy pressure.

## Scope

This phase implements the "make it fun" slice only:

- Enable low-volume BGM while keeping hit and attack effects clear.
- Keep the recent player damage behavior: the player can be knocked back and briefly invulnerable, but regular hits do not lock controls with hit stun.
- Let attacks face the latest held movement direction during startup, so attacking left or right feels intentional.
- Add a real combo window. Consecutive player hits before the timer expires raise combo count and apply a small capped damage multiplier.
- Add dash/roll for the player with stamina cost and short invulnerability frames.
- Improve enemy AI with jump, backstep, and turn-taking so multiple enemies do not all attack at the same time.

## Out Of Scope

Stage 2 and 3 work stays out of this phase: screen shake, hit particles, damage float text, launched knockback arcs, wall bounces, Streets of Fight levels, boss expansion, menus, input remapping, items, saves, stamina UI art polish, and rage/special systems.

## Gameplay Design

### Audio

The game should play the already-downloaded `swinging_sweet.ogg` as low-volume BGM, looped and only outside headless mode. BGM must sit below punch and swing sounds. Existing hit and attack sound effects remain.

### Player Combat

The player remains responsive when damaged. Regular received hits set health, knockback, and invulnerability, but do not apply `HIT_STUN_DURATION`. Knockdown still uses its recovery state.

When the player presses or holds left/right during attack startup, the attack can turn toward that direction before its active hit window. This must not let an already-active hitbox flip repeatedly after it starts landing.

### Combo System

Combos are based on player hits, not button presses. Each enemy damage event within `COMBO_WINDOW` increments combo count. Damage multiplier starts at `1.0`, grows with combo count, and is capped so it feels rewarding without destroying balance. Combo expires after no hit lands for the window duration.

### Dash/Roll

Dash is a player-only defensive movement on `L` or Shift. It consumes stamina, moves quickly in the facing or held direction, and grants brief invulnerability frames. Stamina regenerates when not dashing. Dash cannot start while attacking, knocked down, dead, or without enough stamina.

### Enemy AI

Enemies should not all attack simultaneously. A simple shared attack slot in `main.gd` chooses which nearby enemy is allowed to attack. Non-slot enemies may chase, backstep, or reposition. Enemies can jump if they are close but vertically/positionally stuck, and can backstep when crowded near the player.

## Testing

Use static project tests for Godot script contracts and a headless Godot scene launch for syntax/resource validation. Each gameplay behavior gets a failing static test before implementation, then the full test suite runs after changes.
