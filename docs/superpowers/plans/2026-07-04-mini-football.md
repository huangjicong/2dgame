# Mini Football Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a playable top-down 1v1 football game in the Godot 2D collection.

**Architecture:** Add one new game folder with a single `Main.tscn` and one focused `main.gd` script. The script owns match state, player input, AI movement, ball physics, scoring, HUD updates, and restart flow.

**Tech Stack:** Godot 4.7 scene files and GDScript, Python `unittest` static project tests.

## Global Constraints

- Keep the game under `games/mini_football/`.
- Use `WASD` for player movement, `Space` for shooting, and `R` for restart.
- Match duration is 90 seconds.
- First side to 3 goals wins immediately.
- Do not introduce new dependencies.

---

### Task 1: Static Coverage

**Files:**
- Modify: `tests/test_static_project.py`

**Interfaces:**
- Consumes: Existing `read(path: str) -> str` test helper.
- Produces: Three tests for the new scene and script contract.

- [x] **Step 1: Write the failing tests**

```python
def test_mini_football_scene_and_script_exist(self) -> None:
    scene = read("games/mini_football/scenes/Main.tscn")
    self.assertIn("res://games/mini_football/scripts/main.gd", scene)
    self.assertIn("Pitch", scene)
    self.assertIn("PlayerBody", scene)
    self.assertIn("OpponentBody", scene)
    self.assertIn("Ball", scene)

def test_mini_football_main_script_contains_match_loop(self) -> None:
    script = read("games/mini_football/scripts/main.gd")
    self.assertIn("enum MatchState { READY, PLAYING, GOAL_PAUSE, FINISHED }", script)
    self.assertIn("func start_match() -> void", script)
    self.assertIn("func update_player(delta: float) -> void", script)
    self.assertIn("func update_opponent(delta: float) -> void", script)
    self.assertIn("func update_ball(delta: float) -> void", script)

def test_mini_football_ai_and_ball_physics_hooks_exist(self) -> None:
    script = read("games/mini_football/scripts/main.gd")
    self.assertIn("const BALL_FRICTION := 0.985", script)
    self.assertIn("var ball_velocity := Vector2.ZERO", script)
    self.assertIn("opponent_body.position = opponent_body.position.move_toward(target, OPPONENT_SPEED * delta)", script)
```

- [x] **Step 2: Run test to verify it fails**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_mini_football_scene_and_script_exist tests.test_static_project.StaticProjectTests.test_mini_football_main_script_contains_match_loop tests.test_static_project.StaticProjectTests.test_mini_football_ai_and_ball_physics_hooks_exist`

Expected: errors because `games/mini_football/scenes/Main.tscn` and `games/mini_football/scripts/main.gd` do not exist.

### Task 2: Scene and Gameplay Script

**Files:**
- Create: `games/mini_football/scenes/Main.tscn`
- Create: `games/mini_football/scripts/main.gd`

**Interfaces:**
- Consumes: Godot `Node2D`, `ColorRect`, `Label`, `PanelContainer`, `Button`, and `Line2D` nodes.
- Produces: `start_match()`, `reset_after_goal(scoring_side: int)`, `finish_match()`, `update_match(delta: float)`, `update_player(delta: float)`, `update_opponent(delta: float)`, `update_ball(delta: float)`, `shoot_ball(direction: Vector2, power: float)`, `check_goal() -> int`, and `update_hud()`.

- [ ] **Step 1: Create the scene**

Create a top-down pitch scene with named nodes `Pitch`, `CenterLine`, `PlayerBody`, `OpponentBody`, `Ball`, `LeftGoalMouth`, `RightGoalMouth`, `ScoreLabel`, `TimerLabel`, `StatusLabel`, and `ResultPanel`.

- [ ] **Step 2: Create the script**

Implement the match state machine, player input, AI chase and shoot behavior, ball friction, scoring, goal reset, match finish, HUD refresh, and restart button handler.

- [ ] **Step 3: Run focused tests**

Run: `python3 -m unittest tests.test_static_project.StaticProjectTests.test_mini_football_scene_and_script_exist tests.test_static_project.StaticProjectTests.test_mini_football_main_script_contains_match_loop tests.test_static_project.StaticProjectTests.test_mini_football_ai_and_ball_physics_hooks_exist`

Expected: `OK`.

### Task 3: Project Verification

**Files:**
- Verify: `tests/test_static_project.py`
- Verify: `games/mini_football/scenes/Main.tscn`
- Verify: `games/mini_football/scripts/main.gd`

**Interfaces:**
- Consumes: All existing static tests.
- Produces: A fully passing project test suite.

- [ ] **Step 1: Run all tests**

Run: `python3 -m unittest tests.test_static_project`

Expected: all tests pass.

- [ ] **Step 2: Optionally smoke-check Godot import**

Run: `godot --headless --path . --quit`

Expected: project opens and quits without scene parse errors.

## Self-Review

- Spec coverage: The plan covers scene creation, playable loop, AI opponent, HUD, scoring, timer, restart, and tests.
- Placeholder scan: No `TBD`, `TODO`, or unspecified implementation placeholders remain.
- Type consistency: Function names and constants match the static tests and design.
