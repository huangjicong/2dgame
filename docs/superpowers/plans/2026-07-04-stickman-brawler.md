# Stickman Brawler Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a playable Godot 4 side-scrolling stickman beat'em up using CC0 stickman animation art as the visual basis.

**Architecture:** Add a self-contained mini-game under `games/stickman_brawler`. `Main.tscn` owns the playable stage and HUD, `main.gd` owns wave flow and result state, `fighter.gd` owns shared combat/movement state, and `enemy_ai.gd` owns enemy decisions.

**Tech Stack:** Godot 4.7 scene/script files, GDScript, `AnimatedSprite2D`, `CharacterBody2D`, Python `unittest` static verification.

## Global Constraints

- The game lives under `games/stickman_brawler`.
- Use the OpenGameArt asset "Animated Stick Figure Character 2D Free CC0" as the visual basis.
- Record the source URL `https://opengameart.org/content/animated-stick-figure-character-2d-free-cc0`.
- Record the license as `CC0`.
- Keep the first version to one compact arcade stage with enemy waves and one elite enemy.
- Controls are `A` / `D` movement, `W` or `Space` jump, `J` light attack, `K` heavy or air attack, and `R` restart.
- Required verification baseline is static tests in `tests/test_static_project.py`.
- Do not modify unrelated existing games.

---

## File Structure

- Create `games/stickman_brawler/assets/ASSET_SOURCE.md`: documents the OpenGameArt source and license.
- Create `games/stickman_brawler/assets/stickman_placeholder.svg`: a local vector fallback used by generated `SpriteFrames` so the scene loads even if downloaded raster frames are not present.
- Create `games/stickman_brawler/scripts/fighter.gd`: reusable fighter body, health, movement, attack, hit reaction, and normalized animation API.
- Create `games/stickman_brawler/scripts/enemy_ai.gd`: enemy state decisions using the fighter API.
- Create `games/stickman_brawler/scripts/main.gd`: stage setup, player input, enemy waves, zone locks, HUD, victory/defeat, and restart.
- Create `games/stickman_brawler/scenes/Main.tscn`: scene tree with stage, player, enemy container, HUD, and result panel.
- Modify `tests/test_static_project.py`: add static tests for the new game structure and core script APIs.

---

### Task 1: Asset Note And Static Test

**Files:**
- Create: `games/stickman_brawler/assets/ASSET_SOURCE.md`
- Create: `games/stickman_brawler/assets/stickman_placeholder.svg`
- Modify: `tests/test_static_project.py`

**Interfaces:**
- Consumes: none.
- Produces: `games/stickman_brawler/assets/ASSET_SOURCE.md` containing the source URL and `CC0`; `stickman_placeholder.svg` for scene texture references.

- [ ] **Step 1: Add the failing static test**

Append this test method to `StaticProjectTests` in `tests/test_static_project.py`:

```python
    def test_stickman_brawler_asset_source_is_documented(self) -> None:
        asset_note = read("games/stickman_brawler/assets/ASSET_SOURCE.md")

        self.assertIn("Animated Stick Figure Character 2D Free CC0", asset_note)
        self.assertIn("https://opengameart.org/content/animated-stick-figure-character-2d-free-cc0", asset_note)
        self.assertIn("CC0", asset_note)
        self.assertTrue((ROOT / "games/stickman_brawler/assets/stickman_placeholder.svg").exists())
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_asset_source_is_documented -v`

Expected: `ERROR` or `FAIL` because `games/stickman_brawler/assets/ASSET_SOURCE.md` does not exist.

- [ ] **Step 3: Create the asset source note**

Create `games/stickman_brawler/assets/ASSET_SOURCE.md`:

```markdown
# Stickman Brawler Asset Source

Primary character art source:

- Name: Animated Stick Figure Character 2D Free CC0
- URL: https://opengameart.org/content/animated-stick-figure-character-2d-free-cc0
- License: CC0, as stated on the OpenGameArt asset page.

The game uses this CC0 stickman animation pack as the visual basis for the player and enemies. Local fallback art may be used so the Godot scene can load before all downloaded raster frames are sliced and imported.
```

- [ ] **Step 4: Create the fallback SVG**

Create `games/stickman_brawler/assets/stickman_placeholder.svg`:

```svg
<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96">
  <rect width="96" height="96" fill="none"/>
  <circle cx="48" cy="18" r="9" fill="none" stroke="#111111" stroke-width="5"/>
  <path d="M48 28 L48 56 M28 38 L68 38 M48 56 L32 82 M48 56 L64 82" fill="none" stroke="#111111" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
```

- [ ] **Step 5: Run the test to verify it passes**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_asset_source_is_documented -v`

Expected: `OK`.

- [ ] **Step 6: Commit**

```bash
git add tests/test_static_project.py games/stickman_brawler/assets/ASSET_SOURCE.md games/stickman_brawler/assets/stickman_placeholder.svg
git commit -m "test: document stickman brawler asset source"
```

---

### Task 2: Fighter API And Static Test

**Files:**
- Create: `games/stickman_brawler/scripts/fighter.gd`
- Modify: `tests/test_static_project.py`

**Interfaces:**
- Consumes: `stickman_placeholder.svg` indirectly through the scene in Task 4.
- Produces: `class_name StickmanFighter`; signals `damaged(amount: int)`, `died(fighter: StickmanFighter)`, `attack_started(attack_name: String)`, `attack_finished(attack_name: String)`; methods `setup_fighter(is_player_controlled: bool, max_health_value: int, move_speed_value: float, damage_multiplier_value: float)`, `request_move(direction: float)`, `request_jump()`, `request_light_attack()`, `request_heavy_attack()`, `receive_hit(amount: int, knockback: Vector2)`, `is_alive() -> bool`, `can_accept_input() -> bool`, `set_facing_from_target(target_x: float)`.

- [ ] **Step 1: Add the failing fighter API test**

Append this test method to `StaticProjectTests`:

```python
    def test_stickman_fighter_exposes_combat_api(self) -> None:
        script = read("games/stickman_brawler/scripts/fighter.gd")

        for text in [
            "class_name StickmanFighter",
            "signal damaged(amount: int)",
            "signal died(fighter: StickmanFighter)",
            "signal attack_started(attack_name: String)",
            "signal attack_finished(attack_name: String)",
            "const ANIMATIONS",
            "func setup_fighter(is_player_controlled: bool, max_health_value: int, move_speed_value: float, damage_multiplier_value: float) -> void",
            "func request_move(direction: float) -> void",
            "func request_jump() -> void",
            "func request_light_attack() -> void",
            "func request_heavy_attack() -> void",
            "func receive_hit(amount: int, knockback: Vector2) -> void",
            "func is_alive() -> bool",
            "func can_accept_input() -> bool",
            "func set_facing_from_target(target_x: float) -> void",
            "func apply_attack_to(target: StickmanFighter) -> void"
        ]:
            self.assertIn(text, script)
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_fighter_exposes_combat_api -v`

Expected: `ERROR` because `fighter.gd` does not exist.

- [ ] **Step 3: Implement `fighter.gd`**

Create `games/stickman_brawler/scripts/fighter.gd` with a `CharacterBody2D`-based fighter. Include exact normalized animation names in `const ANIMATIONS`, exported `AnimatedSprite2D` and hitbox node references, health fields, movement constants, attack timers, and all methods listed in Step 1. Attack requests set `current_attack_name`, `attack_damage`, `attack_range`, `attack_timer`, `attack_active_timer`, and emit start/finish signals. `receive_hit()` subtracts health, applies knockback and invulnerability, plays `hurt` or `death`, emits `damaged`, and emits `died` once.

- [ ] **Step 4: Run the fighter API test**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_fighter_exposes_combat_api -v`

Expected: `OK`.

- [ ] **Step 5: Commit**

```bash
git add tests/test_static_project.py games/stickman_brawler/scripts/fighter.gd
git commit -m "feat: add stickman fighter combat api"
```

---

### Task 3: Enemy AI API And Static Test

**Files:**
- Create: `games/stickman_brawler/scripts/enemy_ai.gd`
- Modify: `tests/test_static_project.py`

**Interfaces:**
- Consumes: `StickmanFighter` methods `request_move`, `request_light_attack`, `request_heavy_attack`, `set_facing_from_target`, `is_alive`, and `can_accept_input`.
- Produces: `class_name StickmanEnemyAI`; methods `setup(controlled_fighter: StickmanFighter, player_fighter: StickmanFighter, elite_enemy: bool)`, `set_active(value: bool)`, `update_ai(delta: float)`.

- [ ] **Step 1: Add the failing enemy AI API test**

Append this test method:

```python
    def test_stickman_enemy_ai_exposes_decision_api(self) -> None:
        script = read("games/stickman_brawler/scripts/enemy_ai.gd")

        for text in [
            "class_name StickmanEnemyAI",
            "enum AIState { IDLE, CHASE, ATTACK, STUNNED, DEAD }",
            "func setup(controlled_fighter: StickmanFighter, player_fighter: StickmanFighter, elite_enemy: bool) -> void",
            "func set_active(value: bool) -> void",
            "func update_ai(delta: float) -> void",
            "fighter.request_move(direction)",
            "fighter.request_light_attack()",
            "fighter.request_heavy_attack()",
            "fighter.set_facing_from_target(player.global_position.x)"
        ]:
            self.assertIn(text, script)
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_enemy_ai_exposes_decision_api -v`

Expected: `ERROR` because `enemy_ai.gd` does not exist.

- [ ] **Step 3: Implement `enemy_ai.gd`**

Create `games/stickman_brawler/scripts/enemy_ai.gd`. It should extend `Node`, keep `fighter`, `player`, `is_elite`, `active`, `attack_cooldown`, and `state`. `update_ai(delta)` should no-op unless active and both fighters are alive, face the player, chase if outside range, stop and attack when inside range, and prefer heavy attacks for elite enemies when their cooldown allows it.

- [ ] **Step 4: Run the enemy AI API test**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_enemy_ai_exposes_decision_api -v`

Expected: `OK`.

- [ ] **Step 5: Commit**

```bash
git add tests/test_static_project.py games/stickman_brawler/scripts/enemy_ai.gd
git commit -m "feat: add stickman enemy ai"
```

---

### Task 4: Main Scene Flow And Static Test

**Files:**
- Create: `games/stickman_brawler/scripts/main.gd`
- Create: `games/stickman_brawler/scenes/Main.tscn`
- Modify: `tests/test_static_project.py`

**Interfaces:**
- Consumes: `StickmanFighter` and `StickmanEnemyAI` APIs from Tasks 2 and 3.
- Produces: playable stage functions `start_game()`, `spawn_wave()`, `spawn_enemy(spawn_position: Vector2, elite_enemy: bool) -> StickmanFighter`, `update_zone_lock()`, `finish_game(victory: bool)`, and `restart_game()`.

- [ ] **Step 1: Add the failing scene/main test**

Append this test method:

```python
    def test_stickman_brawler_scene_and_main_flow_exist(self) -> None:
        scene = read("games/stickman_brawler/scenes/Main.tscn")
        script = read("games/stickman_brawler/scripts/main.gd")

        self.assertIn("res://games/stickman_brawler/scripts/main.gd", scene)
        self.assertIn("Player", scene)
        self.assertIn("EnemyContainer", scene)
        self.assertIn("HealthBar", scene)
        self.assertIn("ProgressLabel", scene)
        self.assertIn("ResultPanel", scene)

        for text in [
            "enum GameState { READY, PLAYING, WAVE_CLEAR, VICTORY, DEFEAT }",
            "const WAVES",
            "func start_game() -> void",
            "func spawn_wave() -> void",
            "func spawn_enemy(spawn_position: Vector2, elite_enemy: bool) -> StickmanFighter",
            "func update_zone_lock() -> void",
            "func finish_game(victory: bool) -> void",
            "func restart_game() -> void",
            "func handle_player_input() -> void",
            "func _on_enemy_died(fighter: StickmanFighter) -> void"
        ]:
            self.assertIn(text, script)
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_scene_and_main_flow_exist -v`

Expected: `ERROR` because `Main.tscn` and `main.gd` do not exist.

- [ ] **Step 3: Implement `main.gd`**

Create `games/stickman_brawler/scripts/main.gd`. It should extend `Node2D`, define `GameState`, `WAVES`, onready references for player, enemy container, camera, health bar, labels, and panels, then implement the functions listed in Step 1. `_process(delta)` should call `handle_player_input()`, update enemy AI nodes, test player/enemy attacks with `apply_attack_to`, update camera and HUD, and enforce zone locks.

- [ ] **Step 4: Implement `Main.tscn`**

Create `games/stickman_brawler/scenes/Main.tscn` with a `Node2D` root using `main.gd`. Include a floor, background, `Camera2D`, `CanvasLayer` HUD, `Player` as `CharacterBody2D` using `fighter.gd`, `EnemyContainer`, and `ResultPanel`. Use `AnimatedSprite2D` with generated `SpriteFrames` that reference `stickman_placeholder.svg` so all normalized animation names exist.

- [ ] **Step 5: Run the scene/main test**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_scene_and_main_flow_exist -v`

Expected: `OK`.

- [ ] **Step 6: Commit**

```bash
git add tests/test_static_project.py games/stickman_brawler/scripts/main.gd games/stickman_brawler/scenes/Main.tscn
git commit -m "feat: add stickman brawler stage"
```

---

### Task 5: Full Static Verification And Optional Godot Load

**Files:**
- Modify only if verification exposes a real defect in files from Tasks 1-4.

**Interfaces:**
- Consumes: all new game files.
- Produces: passing verification.

- [ ] **Step 1: Run all static tests**

Run: `python3 -m unittest tests.test_static_project -v`

Expected: `OK`.

- [ ] **Step 2: Check for a Godot executable**

Run: `command -v godot || command -v godot4 || true`

Expected: prints a Godot executable path or prints nothing. If nothing prints, record that headless scene verification was not available.

- [ ] **Step 3: If Godot exists, run a headless scene import/load check**

Run one of these, using the executable found in Step 2:

```bash
godot --headless --path . --quit
godot4 --headless --path . --quit
```

Expected: process exits `0`. If it fails because unrelated existing project files are dirty or broken, record the failure and do not revert unrelated changes.

- [ ] **Step 4: Commit verification fixes if any were needed**

```bash
git add tests/test_static_project.py games/stickman_brawler
git commit -m "fix: verify stickman brawler scene"
```

Skip this commit if Step 1 and optional Step 3 passed without file changes.
