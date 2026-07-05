# Stickman Brawler Weapons Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add staff, dagger, and hammer weapon pickups with temporary durability and weapon-specific attack feel.

**Architecture:** `StickmanFighter` owns equipped weapon state, attack stat modifiers, held visual, and durability spending on landed hits. `main.gd` owns weapon pickup placement, pickup visuals, collection, clearing pickups between runs, and HUD text.

**Tech Stack:** Godot 4.7 GDScript, existing Python static unittest suite, existing Godot headless scene launch verification.

## Global Constraints

- Do not add a backpack, equipment menu, saved weapon state, or external weapon art dependency.
- Player carries one weapon at a time; picking up a new one replaces the old one.
- Durability decreases only when an attack lands.
- Weapons must preserve existing attack facing and startup turn behavior.

---

### Task 1: Fighter Weapon Stats And Durability

**Files:**
- Modify: `games/stickman_brawler/scripts/fighter.gd`
- Test: `tests/test_static_project.py`

**Interfaces:**
- Produces: `const WEAPON_STATS := { ... }`
- Produces: `var equipped_weapon := ""`
- Produces: `var weapon_durability := 0`
- Produces: `func equip_weapon(weapon_type: String) -> void`
- Produces: `func clear_weapon() -> void`
- Produces: `func get_weapon_attack_stat(stat_name: String, fallback: Variant) -> Variant`
- Produces: `func spend_weapon_durability() -> void`

- [ ] **Step 1: Write the failing test**

Add `test_stickman_fighter_has_weapon_stats_and_durability` to `tests/test_static_project.py`.

- [ ] **Step 2: Run test to verify it fails**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_fighter_has_weapon_stats_and_durability -v`

Expected: FAIL because weapon state is missing.

- [ ] **Step 3: Implement fighter weapon state**

Add weapon stats for staff, dagger, and hammer. Change `request_light_attack()`, `request_heavy_attack()`, and air heavy behavior to use weapon stats. Call `spend_weapon_durability()` after a successful target hit in `apply_attack_to()`.

- [ ] **Step 4: Run test to verify it passes**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_fighter_has_weapon_stats_and_durability -v`

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add games/stickman_brawler/scripts/fighter.gd tests/test_static_project.py
git commit -m "feat: add stickman weapon attack stats"
```

### Task 2: Weapon Pickups And HUD

**Files:**
- Modify: `games/stickman_brawler/scenes/Main.tscn`
- Modify: `games/stickman_brawler/scripts/main.gd`
- Test: `tests/test_static_project.py`

**Interfaces:**
- Consumes: `player.equip_weapon(weapon_type)`
- Produces: `%WeaponLabel`
- Produces: `var active_weapon_pickups: Array[Node2D] = []`
- Produces: `func spawn_wave_weapon_pickups(wave: Dictionary) -> void`
- Produces: `func spawn_weapon_pickup(weapon_type: String, world_position: Vector2) -> Node2D`
- Produces: `func update_weapon_pickups() -> void`
- Produces: `func collect_weapon_pickup(pickup: Node2D) -> void`

- [ ] **Step 1: Write the failing test**

Add `test_stickman_brawler_has_weapon_pickups_and_hud` to `tests/test_static_project.py`.

- [ ] **Step 2: Run test to verify it fails**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_has_weapon_pickups_and_hud -v`

Expected: FAIL because pickup spawning and HUD text are missing.

- [ ] **Step 3: Implement weapon pickups and HUD**

Add `WeaponLabel` to the HUD. Add `weapon_pickups` to wave dictionaries. Spawn, collect, and clear weapon pickups in parallel with health pickups. Update HUD with weapon name and durability.

- [ ] **Step 4: Run test to verify it passes**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_has_weapon_pickups_and_hud -v`

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add games/stickman_brawler/scenes/Main.tscn games/stickman_brawler/scripts/main.gd tests/test_static_project.py
git commit -m "feat: add stickman weapon pickups"
```

### Task 3: Final Verification And Launch

**Files:**
- Verify: whole project

- [ ] **Step 1: Run full static tests**

Run: `python3 -m unittest tests.test_static_project -v`

Expected: all tests pass.

- [ ] **Step 2: Run Godot headless launch**

Run: `godot --headless --path . games/stickman_brawler/scenes/Main.tscn --quit-after 1`

Expected: exit code 0.

- [ ] **Step 3: Clean generated files**

Run:

```bash
find games/stickman_brawler/assets/fighter -name '*.import' -delete
find games/stickman_brawler/assets/stage -name '*.import' -delete
rm -f games/stickman_brawler/assets/stickman_placeholder.svg.import games/stickman_brawler/scripts/enemy_ai.gd.uid games/stickman_brawler/scripts/fighter.gd.uid games/stickman_brawler/scripts/main.gd.uid
git status --short
```

Expected: only intentional non-task untracked files remain.

- [ ] **Step 4: Launch playable game**

Run:

```bash
pkill -f 'godot --path \. games/stickman_brawler/scenes/Main.tscn' || true
godot --path . games/stickman_brawler/scenes/Main.tscn
```

Expected: Godot opens the stickman brawler scene.
