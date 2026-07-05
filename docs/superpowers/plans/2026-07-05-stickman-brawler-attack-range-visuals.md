# Stickman Brawler Attack Range Visuals Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Show player attack reach briefly on attack start and swing held weapons during weapon attacks.

**Architecture:** `StickmanFighter` emits attack metadata and animates the held weapon visual. `main.gd` draws temporary range preview nodes for normal player attacks and the special attack.

**Tech Stack:** Godot 4.7 GDScript, existing Python static unittest suite, Godot headless launch verification.

## Global Constraints

- Do not change hit detection, damage, enemy AI, or weapon balance.
- Attack previews are short-lived and non-interactive.
- Weapon swing is visual only and follows current facing behavior.

---

### Task 1: Attack Range Preview

**Files:**
- Modify: `games/stickman_brawler/scripts/fighter.gd`
- Modify: `games/stickman_brawler/scripts/main.gd`
- Test: `tests/test_static_project.py`

**Interfaces:**
- Produces: `signal attack_started(attack_name: String, range_value: float, attack_origin_value: Vector2, facing_value: float)`
- Produces: `func spawn_attack_range_preview(attack_name: String, range_value: float, attack_origin_value: Vector2, facing_value: float) -> void`
- Produces: `func spawn_special_range_preview() -> void`

- [ ] **Step 1: Write the failing test**

Add `test_stickman_brawler_shows_attack_range_preview` to `tests/test_static_project.py`.

- [ ] **Step 2: Run test to verify it fails**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_shows_attack_range_preview -v`

Expected: FAIL because preview functions and attack metadata are missing.

- [ ] **Step 3: Implement preview**

Update the attack signal, connection, and handler. In `main.gd`, draw a `Polygon2D` named `AttackRangePreview` and a `Line2D` outline, fade it with a tween, and draw `SpecialRangePreview` when the special attack fires.

- [ ] **Step 4: Run test to verify it passes**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_shows_attack_range_preview -v`

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add games/stickman_brawler/scripts/fighter.gd games/stickman_brawler/scripts/main.gd tests/test_static_project.py
git commit -m "feat: show stickman attack ranges"
```

### Task 2: Held Weapon Swing

**Files:**
- Modify: `games/stickman_brawler/scripts/fighter.gd`
- Test: `tests/test_static_project.py`

**Interfaces:**
- Produces: `func update_weapon_swing() -> void`
- Produces: `weapon_visual.rotation = lerpf(-0.85, 0.7, swing_progress)`
- Produces: `weapon_visual.rotation = 0.0`

- [ ] **Step 1: Write the failing test**

Add `test_stickman_weapon_visual_swings_during_attacks` to `tests/test_static_project.py`.

- [ ] **Step 2: Run test to verify it fails**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_weapon_visual_swings_during_attacks -v`

Expected: FAIL because weapon swing logic is missing.

- [ ] **Step 3: Implement swing**

Call `update_weapon_swing()` from `_physics_process()` after timers update and from `update_visible_pose()`. Reset to neutral when not attacking.

- [ ] **Step 4: Run test to verify it passes**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_weapon_visual_swings_during_attacks -v`

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add games/stickman_brawler/scripts/fighter.gd tests/test_static_project.py
git commit -m "feat: swing stickman held weapons"
```

### Task 3: Final Verification And Launch

- [ ] Run: `python3 -m unittest tests.test_static_project -v`
- [ ] Run: `godot --headless --path . games/stickman_brawler/scenes/Main.tscn --quit-after 1`
- [ ] Clean generated `.import` and `.uid` files under `games/stickman_brawler`.
- [ ] Launch: `godot --path . games/stickman_brawler/scenes/Main.tscn`
