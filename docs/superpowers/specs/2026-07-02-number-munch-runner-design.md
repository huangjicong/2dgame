# Number Munch Runner Design

## Goal

Build the second game in the 2D Godot collection: a kid-friendly pseudo-3D three-lane runner named `Number Munch Runner`, also called `数字吃吃吃`.

## Core Idea

The player runs forward on three lanes. Number blocks approach from far away. The player can eat numbers smaller than or equal to their current number. Eating a valid number increases the player's number, letting them eat bigger numbers later. Numbers larger than the player are dangerous and should be avoided.

## Player

The player starts in the center lane with value `3` and `3` hearts. The player moves left or right by pressing arrow keys or `A`/`D`.

The player cannot leave the three lanes. Movement is snappy but animated so it feels like lane switching, not free movement.

## Obstacles And Food

Each approaching item is a large number block on one of three lanes:

- If item value is less than or equal to player value, it is edible.
- If item value is greater than player value, it is dangerous.
- Edible items use warm friendly colors.
- Dangerous items use stronger warning colors.

When the player eats a number, the player value increases by the item value. For example, player `3` eats `2`, becoming `5`.

When the player hits a dangerous number, the player loses one heart. The dangerous item disappears. If hearts reach zero, the run ends.

## Runner Feel

The game uses a 2D pseudo-3D presentation:

- Three lanes converge toward the top center of the screen.
- Items spawn near the horizon and move down toward the player.
- Items grow larger as they approach, creating the feeling of forward motion.
- The player stays near the bottom of the screen.

The first version should not use 3D nodes. It should use Godot 2D nodes, scaling, and lane interpolation.

## Difficulty

Difficulty increases over time:

- Spawn interval gets shorter.
- Item speed increases gently.
- Larger numbers appear more often as the player value increases.

The game should stay readable and forgiving for children. Avoid sudden dense patterns where every lane is dangerous.

## Game States

The game has three states:

- Start: title, short prompt, play button.
- Playing: lanes, player, approaching numbers, score, value, hearts.
- Results: final score, biggest number reached, retry button.

For easy testing, `project.godot` can point directly to this game's main scene while it is being developed.

## Scoring

Score rewards eating numbers and surviving:

- Eating a number adds `item value * 10`.
- Player value tracks growth.
- Best value tracks the highest player number reached.
- Surviving longer increases challenge naturally through more spawns.

## Controls

- Left arrow or `A`: move one lane left.
- Right arrow or `D`: move one lane right.
- Play and retry buttons are clickable.

## File Structure

Create the game under:

- `games/number_munch_runner/scenes/Main.tscn`
- `games/number_munch_runner/scenes/NumberItem.tscn`
- `games/number_munch_runner/scripts/main.gd`
- `games/number_munch_runner/scripts/number_item.gd`

Keep game-specific files inside this folder. Shared code is not needed for version 1.

## Verification

Verify with:

- Static tests that confirm the second game exists and `project.godot` points to it.
- `godot --headless --path . --quit-after 1` for script parsing.
- Manual launch with `godot --path .`.

## Non-Goals For Version 1

- 3D engine implementation
- Character skins
- Shop or currency systems
- Online scores
- Procedural levels with authored patterns
- Mobile swipe controls

