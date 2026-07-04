# Mini Football Design

## Goal

Build a playable top-down 1v1 football game inside the existing Godot 2D game collection.

## Scope

The first version is a single-player match: the user controls one footballer against one AI opponent. The match starts from a ready screen, runs for 90 seconds, and ends when either side reaches 3 goals or the timer expires.

## Gameplay

- Player movement uses `WASD`.
- Pressing `Space` shoots when the player is close to the ball.
- Pressing `R` restarts from any state.
- The ball slows with friction, stays inside the field bounds, and can be shot into either goal.
- The AI chases the ball, dribbles toward the player's goal when close, and shoots when lined up or close enough.
- After a goal, the score updates, play pauses briefly, then players and ball reset to kickoff positions.

## Presentation

The scene uses a top-down pitch with touchlines, a halfway line, a center circle, penalty boxes, two visible goal mouths, a ball, and two color-coded players. The HUD shows score, time, and short status text. A result panel appears at the end with win/loss/draw copy and a restart action.

## Architecture

Create `games/mini_football/scenes/Main.tscn` and `games/mini_football/scripts/main.gd`. Keep the first version in one focused script because the game loop is compact and has no reusable domain logic yet. Use named scene nodes for the pitch visuals, actors, HUD, and result panel.

## Testing

Add static tests that verify the scene references its script, includes required visual/HUD nodes, and exposes the expected gameplay methods, constants, AI hooks, input handling, scoring, and ball physics hooks.
