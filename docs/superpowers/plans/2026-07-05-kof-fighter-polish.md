# KOF Fighter Polish Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Move `kof_fighter` from architecture MVP toward a playable fighting-game feel by improving input reliability, hit credibility, move variety, and visual readability.

**Architecture:** Keep the current tick-driven Godot 4.7 engine. Tighten existing systems instead of adding new subsystems: `InputParser` handles lenient command recognition, `KofFighter` owns movement and buffering, `HitSystem` owns world-space collision and feedback, `CharacterData` owns move content, and `KofPoseAnimator` owns readable procedural poses.

**Tech Stack:** GDScript 4.7, Python `unittest` static contract tests, Godot headless parse verification.

## Global Constraints

- Keep changes inside `games/kof_fighter/`, `tests/test_static_project.py`, and this plan.
- Preserve fixed-tick gameplay semantics.
- Do not add external dependencies.
- Verify with `python3 -m unittest tests.test_static_project -v` and `godot --headless --path . --quit`.

---

### Task 1: Core Feel Fixes

**Files:**
- Modify: `tests/test_static_project.py`
- Modify: `games/kof_fighter/scripts/input_parser.gd`
- Modify: `games/kof_fighter/scripts/player_controller.gd`
- Modify: `games/kof_fighter/scripts/ai_controller.gd`
- Modify: `games/kof_fighter/scripts/fighter.gd`
- Modify: `games/kof_fighter/scripts/hit_system.gd`

**Interfaces:**
- Produces: `InputParser.matches_motion()` accepts lenient directional history.
- Produces: `KofFighter.set_walk_intent(direction: int)` centralizes walk movement.
- Produces: `HitSystem._to_world_rect()` mirrors local boxes correctly for both facings.

- [ ] Write failing tests for lenient motion matching, normalized facing directions, centralized walk movement, and hitbox mirroring.
- [ ] Run the focused static tests and confirm the new assertions fail.
- [ ] Implement the smallest fixes in the listed scripts.
- [ ] Run the focused tests and full static suite.

### Task 2: Fighting-Game Feel Layer

**Files:**
- Modify: `tests/test_static_project.py`
- Modify: `games/kof_fighter/scripts/fighter.gd`
- Modify: `games/kof_fighter/scripts/player_controller.gd`
- Modify: `games/kof_fighter/scripts/hit_system.gd`
- Modify: `games/kof_fighter/scripts/effect_spawner.gd`

**Interfaces:**
- Produces: `KofFighter.buffer_move(move_id: String)` for short input buffering.
- Produces: `KofFighter.attack_lock_ticks` to keep attacks from being overwritten by idle/walk input.
- Produces: stronger hit feedback using existing effect IDs.

- [ ] Write failing tests for input buffering, attack lockout, and feedback hooks.
- [ ] Run focused tests and confirm failure.
- [ ] Implement buffering, lockout, and extra feedback.
- [ ] Run focused tests and full static suite.

### Task 3: Move Content Expansion

**Files:**
- Modify: `tests/test_static_project.py`
- Modify: `games/kof_fighter/scripts/character_data.gd`
- Modify: `games/kof_fighter/scripts/player_controller.gd`
- Modify: `games/kof_fighter/scripts/ai_controller.gd`
- Modify: `games/kof_fighter/scripts/pose_animator.gd`

**Interfaces:**
- Produces: additional normal attacks: `stand_hp`, `crouch_lp`, `crouch_hk`, `jump_hp`, `dash_forward`, `back_dash`.
- Produces: controller mappings for light/heavy and directional attacks using existing Godot UI actions where possible.

- [ ] Write failing tests for expanded move IDs, frame data variety, controller dispatch, and pose support.
- [ ] Run focused tests and confirm failure.
- [ ] Implement the new moves and controller/AI usage.
- [ ] Run focused tests and full static suite.

### Task 4: Visual Readability Upgrades

**Files:**
- Modify: `tests/test_static_project.py`
- Modify: `games/kof_fighter/scenes/Main.tscn`
- Modify: `games/kof_fighter/scripts/pose_animator.gd`
- Modify: `games/kof_fighter/scripts/effect_spawner.gd`

**Interfaces:**
- Produces: clearer stage layers, fighter shadows, richer hit/super effects, and distinct procedural poses.

- [ ] Write failing tests for stage layers, shadow/aura nodes, and named visual pose methods.
- [ ] Run focused tests and confirm failure.
- [ ] Implement visual layers and pose/effect improvements.
- [ ] Run static and Godot headless verification.
- [ ] Evaluate a manual gameplay checklist: approach, attack, jump, crouch, command input, hit, KO, round restart.
