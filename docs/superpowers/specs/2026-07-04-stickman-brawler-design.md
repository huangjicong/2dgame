# Stickman Brawler Design

## Goal

Build a new side-scrolling stickman beat'em up in the existing Godot 4 game collection. The game should feel like a compact arcade stage: move left to right, fight enemy waves, clear gated combat zones, and defeat a tougher final enemy.

The implementation will live under `games/stickman_brawler` and should follow the repository's lightweight pattern: one main scene, a small set of scripts, local assets, and static tests that verify the expected scene/script structure.

## Asset Direction

Use the OpenGameArt asset "Animated Stick Figure Character 2D Free CC0" as the visual basis for the player and enemies:

- Source: https://opengameart.org/content/animated-stick-figure-character-2d-free-cc0
- License: CC0, as stated on the asset page.
- Relevant animation coverage: idle, walk, run, jump, damage, death, air attack, and attack combo.

The first implementation should import the actual downloaded sprite frames or sheets into `games/stickman_brawler/assets`. If the asset package layout requires manual slicing, keep the import simple and explicit, and document the source in an asset note. Player and enemy characters may share the same base art with color modulation, scale, or small visual differences.

## Gameplay

The game uses a 2D side-view stage. The player starts at the left side of the level and advances through several combat zones. Each zone locks forward movement until its enemy wave is defeated. After the final standard wave, an elite enemy appears with more health and slightly stronger attacks.

Controls:

- `A` / `D`: move left and right.
- `W` or `Space`: jump.
- `J`: light attack and combo continuation.
- `K`: heavy attack on the ground, air attack while airborne.
- `R`: restart after defeat or victory.

Player combat:

- The player has health, facing direction, velocity, grounded/airborne state, attack state, hit stun, and invulnerability after taking damage.
- Light attacks chain into a short combo when `J` is pressed within the combo window.
- Heavy attack has more reach or damage but longer recovery.
- Air attack works while airborne and uses the available air attack animation.

Enemy combat:

- Enemies idle until active, approach the player, attack in range, take damage, and die.
- Standard enemies use moderate health and simple approach/attack behavior.
- The elite enemy has higher health, longer reach or faster attack cadence, and appears as the final encounter.

Win/loss:

- The player wins after defeating the elite enemy.
- The player loses when health reaches zero.
- A result panel shows victory or defeat and offers restart.

## Scene And Script Structure

Proposed files:

- `games/stickman_brawler/scenes/Main.tscn`: playable stage, camera, HUD, player, enemy container, result panel.
- `games/stickman_brawler/scripts/main.gd`: stage flow, wave spawning, zone locks, HUD updates, win/loss handling.
- `games/stickman_brawler/scripts/fighter.gd`: shared player/enemy movement, health, hit boxes, hurt boxes, animation state helpers.
- `games/stickman_brawler/scripts/enemy_ai.gd`: enemy decision logic.
- `games/stickman_brawler/assets/ASSET_SOURCE.md`: source URL and CC0 license note for imported stickman art.

This structure keeps the game self-contained and follows the existing project convention of grouping each mini-game under `games/<name>`.

## Animation Model

Use `AnimatedSprite2D` or `AnimationPlayer` depending on the imported asset format. The animation state names should be normalized around gameplay concepts:

- `idle`
- `run`
- `jump`
- `attack_light`
- `attack_heavy`
- `attack_air`
- `hurt`
- `death`

If the asset uses different names, map them in script constants rather than spreading asset-specific names through combat logic. Missing or awkward animations may temporarily reuse the closest available asset animation, but the state machine should still expose the normalized names above.

## Combat And Collisions

Use simple 2D collision shapes rather than physics-heavy simulation:

- A body collision shape keeps fighters grounded and blocked by stage bounds.
- Attack hit boxes are enabled only during active attack frames.
- Hurt boxes receive damage, knockback, hit stun, and combo feedback.
- Zone boundaries prevent the player from skipping active waves.

The goal is responsive arcade behavior, not physically exact fighting-game collision.

## Data Flow

`main.gd` owns the stage state, wave definitions, active zone, and result state. It spawns enemies and listens for enemy death events. `fighter.gd` owns character state and emits events such as damaged, died, attack_started, and attack_finished. `enemy_ai.gd` reads the player position and its fighter state, then requests movement or attacks from the fighter.

HUD updates flow from gameplay state to labels and bars:

- Player health bar reflects current health.
- Progress label shows current wave or final enemy.
- Combo or KO label gives short feedback after hits and defeats.

## Error Handling And Fallbacks

The game should degrade gracefully if a specific imported animation is missing:

- Log a warning in the editor/runtime output.
- Fall back to `idle`, `run`, or a nearby attack animation.
- Keep gameplay functional even if a cosmetic animation is absent.

Asset paths should be centralized so missing imports are easy to diagnose.

## Testing

Add static tests to `tests/test_static_project.py` that verify:

- The stickman brawler scene references its main script.
- Required scripts exist.
- The main script includes the stage state, wave spawning, restart, and win/loss functions.
- Fighter and enemy AI scripts expose the core APIs used by the scene.
- The asset source note records the OpenGameArt URL and CC0 license.

If a Godot executable is available locally, optionally run a headless scene load check. Static tests are the required verification baseline because the repository already uses that pattern.

## Out Of Scope For First Version

- Multiple full levels.
- Save data or unlock progression.
- Networked or local co-op play.
- Complex fighting-game inputs such as quarter circles, blocks, parries, or grabs.
- A polished asset pipeline beyond importing and documenting the selected CC0 source.
