# Stickman Brawler Phase 3 Core Loop Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a compact complete-run loop with menu, pause, healing pickups, rage meter, and a player special attack.

**Architecture:** Keep the existing `Main.tscn` plus `main.gd` structure. `main.gd` owns game state, menu/pause visibility, pickup nodes, rage, special attack resolution, and HUD updates; `StickmanFighter` remains responsible for movement, health, stamina, and ordinary attacks.

**Tech Stack:** Godot 4.7 GDScript, existing static Python unittest suite, existing headless Godot launch verification.

## Global Constraints

- Do not add input remapping, saved high scores, completion-time storage, skill trees, or permanent progression in this slice.
- Do not replace the current fighter/AI architecture.
- Use simple dynamic pickup visuals instead of adding a new asset dependency.
- Keep restart with R available from result states.

---

### Task 1: Menu And Pause Flow

**Files:**
- Modify: `games/stickman_brawler/scenes/Main.tscn`
- Modify: `games/stickman_brawler/scripts/main.gd`
- Test: `tests/test_static_project.py`

**Interfaces:**
- Produces: `enum GameState { MENU, READY, PLAYING, PAUSED, WAVE_CLEAR, VICTORY, DEFEAT }`
- Produces: `func show_main_menu() -> void`
- Produces: `func toggle_pause() -> void`
- Produces: `func set_paused(value: bool) -> void`
- Produces: `%MenuPanel`, `%PausePanel`

- [ ] **Step 1: Write the failing test**

Add `test_stickman_brawler_has_menu_and_pause_flow` to `tests/test_static_project.py`:

```python
    def test_stickman_brawler_has_menu_and_pause_flow(self) -> None:
        scene = read("games/stickman_brawler/scenes/Main.tscn")
        script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            '[node name="MenuPanel" type="PanelContainer" parent="UI"]',
            '[node name="PausePanel" type="PanelContainer" parent="UI"]',
            'text = "STICKMAN BRAWLER"',
            'text = "PAUSED"',
        ]:
            self.assertIn(text, scene)
        for text in [
            "enum GameState { MENU, READY, PLAYING, PAUSED, WAVE_CLEAR, VICTORY, DEFEAT }",
            "@onready var menu_panel: Control = %MenuPanel",
            "@onready var pause_panel: Control = %PausePanel",
            "func show_main_menu() -> void:",
            "state = GameState.MENU",
            "menu_panel.visible = true",
            "pause_panel.visible = false",
            "func toggle_pause() -> void:",
            "set_paused(state != GameState.PAUSED)",
            "func set_paused(value: bool) -> void:",
            "state = GameState.PAUSED if value else GameState.PLAYING",
            "get_tree().paused = value",
            "if event.keycode == KEY_ENTER and state == GameState.MENU:",
            "start_game()",
            "if event.keycode == KEY_ESCAPE and (state == GameState.PLAYING or state == GameState.PAUSED):",
            "toggle_pause()",
        ]:
            self.assertIn(text, script)
```

- [ ] **Step 2: Run test to verify it fails**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_has_menu_and_pause_flow -v`

Expected: FAIL because the menu and pause nodes and functions are missing.

- [ ] **Step 3: Implement menu and pause**

Update `Main.tscn` with `MenuPanel` and `PausePanel` under `UI`. Update `main.gd` so `_ready()` calls `show_main_menu()` instead of `start_game()`. `_process()` should skip gameplay work when `state == GameState.PAUSED`. `_unhandled_input()` should start from Enter in menu and toggle pause with Escape during play.

- [ ] **Step 4: Run test to verify it passes**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_has_menu_and_pause_flow -v`

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add games/stickman_brawler/scenes/Main.tscn games/stickman_brawler/scripts/main.gd tests/test_static_project.py
git commit -m "feat: add stickman menu pause loop"
```

### Task 2: Health Bottle Pickups

**Files:**
- Modify: `games/stickman_brawler/scripts/main.gd`
- Test: `tests/test_static_project.py`

**Interfaces:**
- Produces: `const HEALTH_PICKUP_AMOUNT := 32`
- Produces: `const PICKUP_COLLECT_RADIUS := 52.0`
- Produces: `var active_pickups: Array[Node2D] = []`
- Produces: `func spawn_wave_pickups(wave: Dictionary) -> void`
- Produces: `func spawn_health_pickup(world_position: Vector2) -> Node2D`
- Produces: `func update_pickups() -> void`
- Produces: `func collect_health_pickup(pickup: Node2D) -> void`

- [ ] **Step 1: Write the failing test**

Add `test_stickman_brawler_has_health_bottle_pickups` to `tests/test_static_project.py`:

```python
    def test_stickman_brawler_has_health_bottle_pickups(self) -> None:
        script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            "const HEALTH_PICKUP_AMOUNT := 32",
            "const PICKUP_COLLECT_RADIUS := 52.0",
            "var active_pickups: Array[Node2D] = []",
            "\"pickups\": [Vector2(",
            "spawn_wave_pickups(wave)",
            "func spawn_wave_pickups(wave: Dictionary) -> void:",
            "for pickup_position in wave.get(\"pickups\", []):",
            "active_pickups.append(spawn_health_pickup(pickup_position))",
            "func spawn_health_pickup(world_position: Vector2) -> Node2D:",
            "pickup.name = \"HealthBottle\"",
            "func update_pickups() -> void:",
            "if player.global_position.distance_to(pickup.global_position) <= PICKUP_COLLECT_RADIUS:",
            "collect_health_pickup(pickup)",
            "func collect_health_pickup(pickup: Node2D) -> void:",
            "player.health = mini(player.max_health, player.health + HEALTH_PICKUP_AMOUNT)",
            "active_pickups.erase(pickup)",
            "pickup.queue_free()",
        ]:
            self.assertIn(text, script)
```

- [ ] **Step 2: Run test to verify it fails**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_has_health_bottle_pickups -v`

Expected: FAIL because pickups are missing.

- [ ] **Step 3: Implement pickups**

Add pickup positions to the wave dictionaries. Spawn pickups after enemies in `spawn_wave()`. In `_process()`, call `update_pickups()` while playing. Use simple `Node2D` with a small red/white shape and label-free visual.

- [ ] **Step 4: Run test to verify it passes**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_has_health_bottle_pickups -v`

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add games/stickman_brawler/scripts/main.gd tests/test_static_project.py
git commit -m "feat: add stickman health pickups"
```

### Task 3: Rage Meter And Special Attack

**Files:**
- Modify: `games/stickman_brawler/scenes/Main.tscn`
- Modify: `games/stickman_brawler/scripts/main.gd`
- Test: `tests/test_static_project.py`

**Interfaces:**
- Produces: `%StaminaBar`, `%RageBar`
- Produces: `const PLAYER_MAX_RAGE := 100.0`
- Produces: `const RAGE_GAIN_PER_DAMAGE := 1.15`
- Produces: `const SPECIAL_ATTACK_RADIUS := 185.0`
- Produces: `const SPECIAL_ATTACK_DAMAGE := 38`
- Produces: `var player_rage := 0.0`
- Produces: `func gain_rage(amount: int) -> void`
- Produces: `func can_use_special_attack() -> bool`
- Produces: `func try_special_attack() -> void`
- Produces: `func apply_special_attack() -> void`

- [ ] **Step 1: Write the failing test**

Add `test_stickman_brawler_has_rage_meter_and_special_attack` to `tests/test_static_project.py`:

```python
    def test_stickman_brawler_has_rage_meter_and_special_attack(self) -> None:
        scene = read("games/stickman_brawler/scenes/Main.tscn")
        script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            '[node name="StaminaBar" type="ProgressBar" parent="UI/HUD"]',
            '[node name="RageBar" type="ProgressBar" parent="UI/HUD"]',
        ]:
            self.assertIn(text, scene)
        for text in [
            "const PLAYER_MAX_RAGE := 100.0",
            "const RAGE_GAIN_PER_DAMAGE := 1.15",
            "const SPECIAL_ATTACK_RADIUS := 185.0",
            "const SPECIAL_ATTACK_DAMAGE := 38",
            "@onready var stamina_bar: ProgressBar = %StaminaBar",
            "@onready var rage_bar: ProgressBar = %RageBar",
            "var player_rage := 0.0",
            "player_rage = 0.0",
            "func gain_rage(amount: int) -> void:",
            "player_rage = minf(PLAYER_MAX_RAGE, player_rage + float(amount) * RAGE_GAIN_PER_DAMAGE)",
            "func can_use_special_attack() -> bool:",
            "return state == GameState.PLAYING and player_rage >= PLAYER_MAX_RAGE and player.is_alive()",
            "func try_special_attack() -> void:",
            "if not can_use_special_attack():",
            "apply_special_attack()",
            "func apply_special_attack() -> void:",
            "player_rage = 0.0",
            "if enemy.global_position.distance_to(player.global_position) <= SPECIAL_ATTACK_RADIUS:",
            "enemy.receive_hit(SPECIAL_ATTACK_DAMAGE, Vector2(760.0 * signf(enemy.global_position.x - player.global_position.x), -260.0), 0.85)",
            "apply_screen_shake(14.0, 0.22)",
            "if Input.is_key_pressed(KEY_U):",
            "try_special_attack()",
            "stamina_bar.value = player.stamina",
            "rage_bar.value = player_rage",
            "gain_rage(amount)",
        ]:
            self.assertIn(text, script)
```

- [ ] **Step 2: Run test to verify it fails**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_has_rage_meter_and_special_attack -v`

Expected: FAIL because rage and special attack are missing.

- [ ] **Step 3: Implement rage and special**

Add stamina and rage bars to `HUD`. Initialize rage on `start_game()`. Gain rage inside `register_player_hit(amount)`. Let U call `try_special_attack()` from `handle_player_input()`. In the AoE, hit every living enemy inside radius and show existing feedback per affected enemy.

- [ ] **Step 4: Run test to verify it passes**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_has_rage_meter_and_special_attack -v`

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add games/stickman_brawler/scenes/Main.tscn games/stickman_brawler/scripts/main.gd tests/test_static_project.py
git commit -m "feat: add stickman rage special"
```

### Task 4: Final Verification And Launch

**Files:**
- Verify: whole project

**Interfaces:**
- Consumes: tasks 1-3 completed.

- [ ] **Step 1: Run full static tests**

Run: `python3 -m unittest tests.test_static_project -v`

Expected: all tests pass.

- [ ] **Step 2: Run Godot headless scene launch**

Run: `godot --headless --path . games/stickman_brawler/scenes/Main.tscn --quit-after 1`

Expected: exit code 0.

- [ ] **Step 3: Clean Godot generated files**

Run:

```bash
find games/stickman_brawler/assets/fighter -name '*.import' -delete
find games/stickman_brawler/assets/stage -name '*.import' -delete
rm -f games/stickman_brawler/assets/stickman_placeholder.svg.import games/stickman_brawler/scripts/enemy_ai.gd.uid games/stickman_brawler/scripts/fighter.gd.uid games/stickman_brawler/scripts/main.gd.uid
git status --short
```

Expected: no output.

- [ ] **Step 4: Launch the playable game**

Run:

```bash
pkill -f 'godot --path \. games/stickman_brawler/scenes/Main.tscn' || true
godot --path . games/stickman_brawler/scenes/Main.tscn
```

Expected: Godot opens the stickman brawler scene.
