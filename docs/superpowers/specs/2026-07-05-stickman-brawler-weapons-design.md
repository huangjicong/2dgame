# Stickman Brawler Weapons Design

## Goal

Add simple temporary weapons to the stickman brawler so the player can vary attack feel during a run without turning the game into an equipment system.

## Scope

This slice adds three weapon types:

- Staff: longer reach, stronger knockback, medium damage, medium durability.
- Dagger: faster light/heavy attacks, slightly shorter reach, lower knockback, high durability.
- Hammer: slower attacks, high damage, high knockback, high knockdown chance, low durability.

Weapons are temporary pickups. The player can carry one weapon at a time. Picking up a new weapon replaces the current one. Each landed attack consumes durability. When durability reaches zero, the player returns to unarmed attacks.

## Pickup Flow

Each wave may define `weapon_pickups` with a weapon type and position. `main.gd` spawns visible weapon pickups near exploration space. The player collects a weapon by moving close to it; no extra interact key is required because combat controls are already busy.

Weapons are represented by simple Godot shapes attached to pickup nodes and to the player as a held visual. No new external art dependency is introduced in this slice.

## Combat Behavior

`StickmanFighter` owns the equipped weapon state and uses it when starting light, heavy, or air attacks. Weapon stats modify damage, range, attack duration, knockback, knockdown chance, and max targets.

Weapon durability decreases only when the attack actually lands on a target. Multi-target attacks spend one durability per target hit, making powerful weapons expire faster in crowds.

Facing behavior remains the same as unarmed attacks: attacks face the current input direction, and startup can still turn before the first hit.

## UI And Feedback

The HUD shows the current weapon name and durability. When the player picks up or breaks a weapon, feedback text reports the change.

The held weapon visual flips with the player because it is parented to the fighter. It should be readable enough to tell staff, dagger, and hammer apart.

## Testing

Static tests cover:

- Weapon stat constants and equipped weapon fields in `fighter.gd`.
- Weapon-aware light/heavy/air attack start logic.
- Durability loss on landed hits and automatic unequip at zero.
- Weapon pickup spawning, collection, and HUD display in `main.gd`.

Runtime verification uses the full static suite plus a Godot headless scene launch.
