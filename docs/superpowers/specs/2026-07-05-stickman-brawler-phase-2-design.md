# Stickman Brawler Phase 2 Design

## Goal

Make hits feel exciting and make later waves look and play more distinct without changing the phase 1 control foundation.

## Scope

This phase implements the "make it satisfying" slice:

- Add camera screen shake on hit, heavier shake on knockdown/launched hits.
- Add small hit sparks at the contact point.
- Add damage float text above damaged enemies.
- Replace basic knockdown feel with launched knockback: enemies can be popped upward, travel through the air, then recover after landing if still alive.
- Add simple wall bounce near stage bounds for launched enemies.
- Use existing Streets of Fight OpenGameArt assets for later wave backgrounds.
- Expand the existing elite enemy into a clearer boss for the final wave.

## Out Of Scope

Menus, pause, input remapping, items, healing pickups, save data, rage/special resources, and full level selection remain phase 3 work. This phase also avoids a full physics rewrite; launch and wall bounce are lightweight additions to the existing fighter script.

## Gameplay Design

### Feedback

When the player damages an enemy, the game spawns a short-lived damage label and a compact spark effect near the enemy. The camera shakes briefly. Knockdown/launched hits use stronger shake. Feedback is created dynamically in `main.gd` so no extra scene files are required.

### Launched Knockdown

The existing knockdown probability remains the trigger. When it succeeds, the target receives a launch velocity with upward motion. While launched, the fighter is not controllable. When it lands, it enters the existing knockdown recovery flow and can stand up if health is still above zero.

Wall bounce is simple: if a launched enemy crosses the stage left/right bounds, clamp position and reverse part of horizontal velocity.

### Stage Variety

Wave data gains a `stage_theme` field. Wave 1 keeps the current cartoon city. Wave 2 and Wave 3 use Streets of Fight assets already documented in the project. The playable ground readability layer remains in all themes.

### Boss

The final wave elite becomes a boss: more health, slower but stronger heavy attacks, larger scale, distinct UI text, and boss-style feedback. It still uses the existing fighter and AI classes so this stays focused.

## Testing

Use static project tests to lock feature contracts and run Godot headless launch after implementation. Add tests before code for screen shake/damage text, launched knockdown/wall bounce, stage theme selection, and boss wave tuning.
