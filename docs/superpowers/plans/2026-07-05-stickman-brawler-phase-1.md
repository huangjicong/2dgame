# Stickman Brawler Phase 1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the stickman brawler more fun through low-volume BGM, attack turning, combos, dash/roll stamina, and less chaotic enemy pressure.

**Architecture:** Keep the existing `StickmanFighter`/`StickmanEnemyAI`/`main.gd` split. Fighter owns movement, combat state, stamina, dash, and attack-facing behavior; main owns audio, combo scoring, and shared enemy attack slots; enemy AI owns per-enemy movement choices.

**Tech Stack:** Godot 4.7 GDScript, static Python unittest contracts in `tests/test_static_project.py`, existing OpenGameArt OGG/WAV assets.

## Global Constraints

- Keep regular player damage responsive: no normal hit-stun control lock on player damage.
- BGM must be low volume and disabled in headless mode.
- Preserve existing punch and attack-start sound effects.
- Do not implement stage 2 or 3 features in this phase.
- Use TDD: add or update static tests first, watch them fail, then implement.

---

### Task 1: BGM And Attack Turning

**Files:**
- Modify: `tests/test_static_project.py`
- Modify: `games/stickman_brawler/scenes/Main.tscn`
- Modify: `games/stickman_brawler/scripts/main.gd`
- Modify: `games/stickman_brawler/scripts/fighter.gd`
- Modify: `games/stickman_brawler/assets/ASSET_SOURCE.md`

**Interfaces:**
- Produces: `setup_music()`, `play_music_if_available()`, `should_play_audio()`, `request_attack_turn(direction: float)`, `attack_can_turn()`.

- [ ] **Step 1: Write failing static tests**
  - Add `test_stickman_brawler_plays_low_volume_bgm`.
  - Add `test_stickman_player_attack_startup_can_turn`.

- [ ] **Step 2: Run tests to verify failure**
  - Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_plays_low_volume_bgm tests.test_static_project.StaticProjectTests.test_stickman_player_attack_startup_can_turn -v`
  - Expected: FAIL because `MusicPlayer`, BGM setup, and attack turning hooks are missing.

- [ ] **Step 3: Implement minimal code**
  - Add `MusicPlayer` node back to `Main.tscn`.
  - Add `BATTLE_MUSIC_PATH := "res://games/stickman_brawler/assets/music/swinging_sweet.ogg"` to `main.gd`.
  - Add low-volume loop loading in `setup_music()` and start it through `play_music_if_available()`.
  - Add `request_attack_turn(direction: float)` to `fighter.gd`; allow turning only before active hit frames have landed.
  - Call `player.request_attack_turn(direction)` from `handle_player_input()`.

- [ ] **Step 4: Verify**
  - Run targeted tests, then full `python3 -m unittest tests.test_static_project -v`.

- [ ] **Step 5: Commit**
  - Commit message: `feat: restore low volume music and attack turning`

### Task 2: Combo Timer And Damage Multiplier

**Files:**
- Modify: `tests/test_static_project.py`
- Modify: `games/stickman_brawler/scripts/main.gd`
- Modify: `games/stickman_brawler/scripts/fighter.gd`

**Interfaces:**
- Produces: `combo_timer`, `COMBO_WINDOW`, `MAX_COMBO_DAMAGE_MULTIPLIER`, `register_player_hit(amount: int)`, `get_combo_damage_multiplier()`.
- Consumes: `StickmanFighter.damage_multiplier`.

- [ ] **Step 1: Write failing static tests**
  - Add `test_stickman_brawler_has_combo_timer_and_damage_multiplier`.

- [ ] **Step 2: Run test to verify failure**
  - Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_brawler_has_combo_timer_and_damage_multiplier -v`
  - Expected: FAIL because combo timer and multiplier hooks are missing.

- [ ] **Step 3: Implement minimal code**
  - In `main.gd`, track combo timer and update `player.damage_multiplier`.
  - Increment combo only on `_on_enemy_damaged`.
  - Clamp multiplier at a cap.
  - Reset combo and multiplier when timer expires or game restarts.

- [ ] **Step 4: Verify**
  - Run targeted test, then full static suite.

- [ ] **Step 5: Commit**
  - Commit message: `feat: add stickman combo scaling`

### Task 3: Dash/Roll With Stamina And I-Frames

**Files:**
- Modify: `tests/test_static_project.py`
- Modify: `games/stickman_brawler/scripts/fighter.gd`
- Modify: `games/stickman_brawler/scripts/main.gd`

**Interfaces:**
- Produces: `request_dash()`, `dash_timer`, `stamina`, `DASH_INVULNERABLE_DURATION`, `DASH_STAMINA_COST`, `STAMINA_REGEN_RATE`.
- Consumes: existing `invulnerable_timer`, `velocity`, and player input handling.

- [ ] **Step 1: Write failing static tests**
  - Add `test_stickman_player_has_dash_roll_stamina_and_iframes`.

- [ ] **Step 2: Run test to verify failure**
  - Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_player_has_dash_roll_stamina_and_iframes -v`
  - Expected: FAIL because dash, stamina, and key handling are missing.

- [ ] **Step 3: Implement minimal code**
  - Add player-only stamina and dash timers to `fighter.gd`.
  - Dash moves in held direction or current facing.
  - Dash grants invulnerability via `invulnerable_timer`.
  - Add `L` and Shift handling in `main.gd`.

- [ ] **Step 4: Verify**
  - Run targeted test, full static suite, and Godot headless scene launch.

- [ ] **Step 5: Commit**
  - Commit message: `feat: add stickman dash stamina`

### Task 4: Enemy Jump, Backstep, And Turn-Taking

**Files:**
- Modify: `tests/test_static_project.py`
- Modify: `games/stickman_brawler/scripts/enemy_ai.gd`
- Modify: `games/stickman_brawler/scripts/main.gd`

**Interfaces:**
- Produces: `attack_slot_enemy`, `update_enemy_attack_slot()`, `ai.set_attack_slot(value: bool)`, `request_backstep()`.
- Consumes: existing enemy `update_ai(delta)` loop and `request_jump()`.

- [ ] **Step 1: Write failing static tests**
  - Add `test_stickman_enemy_ai_has_jump_backstep_and_turn_taking`.

- [ ] **Step 2: Run test to verify failure**
  - Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_stickman_enemy_ai_has_jump_backstep_and_turn_taking -v`
  - Expected: FAIL because attack slots and AI reposition hooks are missing.

- [ ] **Step 3: Implement minimal code**
  - Main picks one eligible living enemy as the current attack slot.
  - Enemy AI attacks only when it has the slot.
  - Non-slot enemies near the player backstep or idle instead of attacking.
  - Enemies occasionally jump while chasing if close and grounded.

- [ ] **Step 4: Verify**
  - Run targeted test, full static suite, and Godot headless launch.

- [ ] **Step 5: Commit**
  - Commit message: `feat: improve stickman enemy pressure`

### Final Verification

- [ ] Run: `python3 -m unittest tests.test_static_project -v`
- [ ] Run: `godot --headless --path . games/stickman_brawler/scenes/Main.tscn --quit-after 1`
- [ ] Start playable game: `godot --path . games/stickman_brawler/scenes/Main.tscn`
