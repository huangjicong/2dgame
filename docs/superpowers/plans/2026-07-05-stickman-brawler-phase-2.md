# Stickman Brawler Phase 2 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add satisfying combat feedback, launched knockdowns, themed later waves, and a clearer final boss.

**Architecture:** Keep phase 2 changes inside the existing `main.gd`, `fighter.gd`, `enemy_ai.gd`, and static test file. Dynamic feedback nodes are created by `main.gd`; launched state is owned by `StickmanFighter`; wave theme and boss tuning remain data-driven in `WAVES`.

**Tech Stack:** Godot 4.7 GDScript, Python unittest static contracts, existing OpenGameArt assets.

## Global Constraints

- Do not change the phase 1 player control foundation.
- Keep player regular hit behavior responsive with no normal hit-stun lock.
- Keep BGM low volume and preserve hit/attack SFX.
- Do not implement phase 3 menus, saves, items, or input remapping.
- Use TDD: write/update static tests first, see failure, then implement.

---

### Task 1: Screen Shake, Hit Sparks, Damage Float Text

**Files:**
- Modify: `tests/test_static_project.py`
- Modify: `games/stickman_brawler/scripts/main.gd`

**Interfaces:**
- Produces: `shake_timer`, `shake_strength`, `apply_screen_shake(strength: float, duration: float)`, `update_screen_shake(delta: float)`, `spawn_hit_spark(world_position: Vector2)`, `spawn_damage_number(amount: int, world_position: Vector2)`.

### Task 2: Launched Knockdown And Wall Bounce

**Files:**
- Modify: `tests/test_static_project.py`
- Modify: `games/stickman_brawler/scripts/fighter.gd`

**Interfaces:**
- Produces: `launched`, `launch_velocity`, `LAUNCH_GRAVITY_SCALE`, `WALL_BOUNCE_DAMPING`, `enter_launch(knockback: Vector2)`, `update_launch(delta: float)`, `apply_wall_bounce()`.

### Task 3: Later Wave Streets Of Fight Themes

**Files:**
- Modify: `tests/test_static_project.py`
- Modify: `games/stickman_brawler/scripts/main.gd`
- Modify: `games/stickman_brawler/assets/ASSET_SOURCE.md`

**Interfaces:**
- Produces: wave `stage_theme`, `setup_stage_art(stage_theme: String = "cartoon_city")`, `add_streets_of_fight_stage()`, `apply_wave_stage_theme(wave: Dictionary)`.

### Task 4: Final Wave Boss Upgrade

**Files:**
- Modify: `tests/test_static_project.py`
- Modify: `games/stickman_brawler/scripts/main.gd`
- Modify: `games/stickman_brawler/scripts/enemy_ai.gd`

**Interfaces:**
- Produces: wave `boss`, `spawn_enemy(spawn_position: Vector2, elite_enemy: bool, boss_enemy: bool = false)`, `ai.setup(enemy, player, elite_enemy, boss_enemy)`, `is_boss`, `BOSS_ATTACK_RANGE`, `BOSS_COOLDOWN`.

### Final Verification

- Run: `python3 -m unittest tests.test_static_project -v`
- Run: `godot --headless --path . games/stickman_brawler/scenes/Main.tscn --quit-after 1`
- Start playable game: `godot --path . games/stickman_brawler/scenes/Main.tscn`
