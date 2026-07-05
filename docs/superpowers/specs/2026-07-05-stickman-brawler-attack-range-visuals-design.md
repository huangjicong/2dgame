# Stickman Brawler Attack Range Visuals Design

## Goal

Make attack reach readable by briefly showing the real hit area when the player attacks, and make equipped weapons visibly swing during weapon attacks.

## Scope

This slice adds two presentation features:

- A short-lived attack range overlay for light, heavy, air, and special attacks.
- A swing motion for the held weapon visual while a weapon attack is active.

It does not change attack damage, enemy AI, hit detection rules, or weapon balance.

## Attack Range Overlay

`StickmanFighter` already owns attack range, facing, attack origin, duration, and active timing. It will emit those values when an attack starts. `main.gd` listens to the player attack signal and draws a temporary translucent shape at the actual hit center. The overlay fades quickly and is removed automatically.

Normal attacks use a rounded rectangular/arc-like polygon in the facing direction. The width reflects `attack_range`, so staff and hammer attacks visibly differ from fists and dagger. The special attack uses a centered circular ring because its damage is radial.

## Weapon Swing

The held weapon visual remains attached to the player. During attack startup and active frames, `StickmanFighter` updates the weapon visual rotation based on `attack_timer` and `current_attack_name`. The swing is directional because the weapon is parented to the fighter and the fighter scale already flips with facing.

When there is no weapon or no active attack, the held visual returns to a neutral angle.

## Testing

Static tests cover:

- Fighter emits attack range metadata with `attack_started`.
- Main spawns and fades `AttackRangePreview` for player attacks.
- Special attack spawns a larger `SpecialRangePreview`.
- Held weapon visual rotation is updated during attacks and reset when idle.

Runtime verification uses the full static test suite and a Godot headless scene launch.
