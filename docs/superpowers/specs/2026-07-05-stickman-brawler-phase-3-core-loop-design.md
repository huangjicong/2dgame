# Stickman Brawler Phase 3 Core Loop Design

## Goal

Turn the current playable brawler demo into a more complete one-run game loop by adding a menu, pause flow, healing pickups, and a rage special attack.

## Scope

This phase implements the C slice the user approved:

- Main menu before a run starts.
- Pause and resume during a run.
- Health bottle pickups as a small exploration/comeback reward.
- Rage meter and a powerful player special attack.

Input remapping, highest-score storage, completion-time storage, full item systems, skill trees, and permanent progression stay out of this slice.

## Player Flow

The scene no longer auto-starts combat on load. It opens in a menu state with title copy and a start prompt. Pressing Enter starts the run and hides the menu.

During gameplay, pressing Escape toggles pause. Pause freezes combat updates and enemy AI, shows a pause panel, and allows Escape to resume. Restart with R remains available from result states.

Victory and defeat still show the existing result panel, but the game should reset cleanly into a new run when restarted.

## Health Bottles

Health bottles are lightweight pickups created by `main.gd`, not a separate inventory system. Each wave may define pickup positions. A bottle has a visible simple sprite/shape, restores a fixed amount of health when the player is close enough, disappears after collection, and cannot heal above `player.max_health`.

The pickups are placed slightly off the direct combat line so the larger exploration space has a meaningful reward.

## Rage And Special Attack

Rage is a player resource owned by `main.gd` and shown in the HUD. Player hits generate rage based on damage dealt. Rage is capped at `PLAYER_MAX_RAGE`.

When rage is full, pressing U triggers a special attack if the game is playing. The special attack consumes all rage, damages and knocks back all living enemies within a wider radius, spawns hit feedback on every affected enemy, and produces a stronger screen shake. This stays simple and readable: no new animation tree, no long cinematic, and no separate skill system.

## UI

The HUD gains two compact bars: stamina and rage. Stamina mirrors the existing fighter stamina, and rage mirrors the new run-level rage value.

The main menu and pause panel use existing Godot UI nodes inside the current `Main.tscn` CanvasLayer. They should not cover the whole codebase with a new UI framework.

## Testing

Static tests cover the new public hooks and required scene nodes:

- Menu state and start/pause functions.
- Health bottle constants, spawning, collection, and healing clamp.
- Rage constants, HUD bar, rage gain, full-rage special trigger, and AoE enemy damage.

Runtime verification uses the existing static test suite plus a Godot headless scene launch.
