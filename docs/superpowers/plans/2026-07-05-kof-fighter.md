# KOF'97-style 1v1 fighting game — implementation plan

> **For agentic workers:** This plan was executed TDD against
> `tests/test_static_project.py`. Each stage shipped a commit; the design
> patterns are distilled from `zzhouhe/kof97react` (M68K reverse-engineering of
> KOF'97's P1-ROM).

**Goal:** Build a KOF'97-style 1v1 fighter inside the 2D Game Collection that
reproduces kof97react's engine design (pooled entities, data-driven Mov
bytecode, tick-based timing with hitstop, type-tagged hitboxes, effect factory
table) and adds the missing content layer (motion inputs, power gauge, AI,
round/match flow).

**Architecture:** Godot 4.7, `_physics_process` tick-driven, Resources for move
data. See the sibling spec for the full design rationale.

**Tech Stack:** GDScript 4.7, static contract tests in Python (unittest), Godot
headless for parse verification.

## Global Constraints

- Lives at `games/kof_fighter/`; do not modify other games.
- All gameplay advances in fixed ticks (KOF SpanTime/FreezeDelay semantics).
- MVP uses procedural stick-figure rendering; `set_sprite_pack()` seam reserved
  for a later OpenGameArt CC0 sprite swap.
- Verification baseline: `python3 -m unittest tests.test_static_project -v` and
  `godot --headless --path . --quit`.

## File Structure

Created (all under `games/kof_fighter/`):
- `scripts/hit_box.gd`, `frame_data.gd`, `move_data.gd` — data types
- `scripts/move_interpreter.gd` — tick engine
- `scripts/character_data.gd` — hero move table
- `scripts/fighter.gd` — KofFighter entity
- `scripts/pose_animator.gd` — procedural skeleton
- `scripts/hit_system.gd`, `effect_spawner.gd` — combat + FX
- `scripts/input_parser.gd`, `player_controller.gd` — player I/O
- `scripts/power_gauge.gd` — meter
- `scripts/ai_controller.gd` — opponent
- `scripts/main.gd`, `scenes/Main.tscn` — match director
- `assets/ASSET_SOURCE.md`

Modified:
- `tests/test_static_project.py` — added `test_kof_fighter_*`; updated the two
  `main_scene` assertions to point at kof_fighter.
- `project.godot` — `run/main_scene` now `res://games/kof_fighter/scenes/Main.tscn`.

## Stages (each shipped as its own commit)

### Task A: Data-driven frame data engine
**Status:** done (8a87026). HitBox / FrameData / MoveData resources, MoveInterpreter
tick advance (hitstop -> span -> next frame -> loop/end), CharacterData hero table.

### Task B: Fighter entity + procedural pose + physics
**Status:** done (4eb53b3). KofFighter holds a MoveInterpreter, tick-driven
physics, health/power/facing state; KofPoseAnimator draws the skeleton; Main.tscn
places two fighters and a HUD.

### Task C: Collision / hit / hitstop / combo
**Status:** done (2629a11). HitSystem AABB-resolves attack-vs-body boxes each
tick, applies hitstop on both sides (KOF FreezeDelay), spawns sparks via the
EffectSpawner factory table, tracks combo count.

### Task D: Motion input parsing
**Status:** done (3965435). InputParser keeps a rolling numpad-notation history
and runs tail-subsequence matching against motion definitions (qcf/dp/hcb-f);
PlayerController polls Input and dispatches specials/normals/locomotion.

### Task E: Power gauge + super + MAX
**Status:** done (401e0ff). PowerGauge Resource (gauge -> stock -> MAX);
KofFighter delegates gain/spend to it and toggles the aura; HUD bars + stock
labels synced each tick.

### Task F: AI opponent + round/match flow
**Status:** done (4163efa). AiController state machine; KofMatch RoundState
best-of-3 with intro/fight/KO/time-over/round-over/match-over; main_scene repointed.

## Verification

- `python3 -m unittest tests.test_static_project` -> 98 tests, all green.
- `godot --headless --path . --quit` -> no SCRIPT ERRORs.
- Manual: launching the project runs the fighter (Round Start -> FIGHT -> play).
