# Number Munch Runner Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a second Godot 4 game, `Number Munch Runner`, where the player switches between three pseudo-3D lanes to eat smaller numbers and avoid larger numbers.

**Architecture:** The game lives entirely under `games/number_munch_runner/`. `Main.tscn` owns state, lane movement, spawning, collisions, score, hearts, and results. `NumberItem.tscn` is a reusable approaching number block whose script maps lane/progress to pseudo-3D screen position and scale.

**Tech Stack:** Godot 4.7, GDScript, 2D `Node2D` and `Control` nodes, no external assets.

## Global Constraints

- Three lanes only.
- Player starts at value `3` with `3` hearts.
- Player eats item values less than or equal to player value.
- Eating increases player value by the item value.
- Hitting a larger item removes one heart.
- Heart count reaching zero opens results.
- Use 2D pseudo-3D, not Godot 3D nodes.

---

## Tasks

### Task 1: Static Tests

**Files:**
- Modify: `tests/test_static_project.py`

**Interfaces:**
- Produces tests for project main scene, game files, controls, and script APIs.

- [ ] Add tests expecting `project.godot` to point at `res://games/number_munch_runner/scenes/Main.tscn`.
- [ ] Add tests for `games/number_munch_runner/scenes/Main.tscn`.
- [ ] Add tests for `games/number_munch_runner/scenes/NumberItem.tscn`.
- [ ] Add tests for `games/number_munch_runner/scripts/main.gd`.
- [ ] Add tests for `games/number_munch_runner/scripts/number_item.gd`.
- [ ] Run `python3 -m unittest discover -s tests -v` and verify the new tests fail before implementation.

### Task 2: Number Item

**Files:**
- Create: `games/number_munch_runner/scenes/NumberItem.tscn`
- Create: `games/number_munch_runner/scripts/number_item.gd`

**Interfaces:**
- Produces `setup(item_value: int, item_lane: int, item_speed: float) -> void`.
- Produces `advance(delta: float, lane_points: Array[Vector2]) -> bool`.
- Produces `is_ready_to_resolve() -> bool`.

- [ ] Implement an approaching number item with lane, value, speed, progress, scale, and color updates.
- [ ] Make edible-looking colors for small values and strong warning colors for larger values.

### Task 3: Main Game

**Files:**
- Create: `games/number_munch_runner/scenes/Main.tscn`
- Create: `games/number_munch_runner/scripts/main.gd`
- Modify: `project.godot`

**Interfaces:**
- Produces Start, Playing, Results states.
- Produces left/right lane switching through arrow keys and `A`/`D`.
- Produces score, value, best value, hearts, spawning, collision resolution, retry.

- [ ] Build the scene with background, three lane lines, player, HUD, start panel, and results panel.
- [ ] Implement player lane switching with clamped lanes `0..2`.
- [ ] Implement spawn loop with gradually increasing speed and number range.
- [ ] Resolve items near the player: eat if value <= player value, otherwise lose a heart.
- [ ] Update `project.godot` main scene to the new game for testing.

### Task 4: Verify And Commit

**Files:**
- All files above.

**Interfaces:**
- Produces a verified, committed second playable game.

- [ ] Run `python3 -m unittest discover -s tests -v`.
- [ ] Run `godot --headless --path . --quit-after 1`.
- [ ] Launch with `godot --path .`.
- [ ] Commit with `feat: add number munch runner game`.

