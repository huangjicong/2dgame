# Star Typing Adventure Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a runnable Godot 4 typing practice game for children ages 7-10 where falling stars are collected by typing English letters and words.

**Architecture:** The project uses one main 2D scene that owns game state, spawning, input, scoring, and UI. Falling targets are reusable scene instances with a focused script for movement, matching display, collection, and miss notification. Word selection lives in a small static word bank script so difficulty progression is easy to adjust.

**Tech Stack:** Godot 4, GDScript, built-in 2D nodes and Control UI, no external art dependencies.

## Global Constraints

- The first version accepts lowercase English letters only; uppercase physical input is normalized to lowercase.
- The game has Start, Playing, and Results states.
- Difficulty mixes single letters, 2-4 letter words, and 3-6 letter common words based on score.
- Stars that reach the bottom reduce energy and reset combo.
- Energy reaching zero opens the results panel.
- Version 1 has no online leaderboard, accounts, localization, custom audio production, lesson editor, mobile keyboard support, or combat mechanics.

---

## File Structure

- `project.godot`: Godot 4 project configuration and main scene path.
- `scenes/Main.tscn`: root playable scene with background, play field, HUD, start overlay, and results overlay.
- `scenes/FallingWord.tscn`: reusable target scene for a colorful falling star with text.
- `scripts/main.gd`: main state machine, spawn loop, input, score, combo, accuracy, energy, retry.
- `scripts/falling_word.gd`: target word setup, falling movement, partial-match highlight, collected/missed signals.
- `scripts/word_bank.gd`: difficulty thresholds and random target selection.

---

### Task 1: Godot Project Skeleton

**Files:**
- Create: `project.godot`
- Create: `scenes/Main.tscn`
- Create: `scripts/main.gd`

**Interfaces:**
- Produces: `Main` scene with script methods `_ready()`, `_on_play_pressed()`, `_on_retry_pressed()`, and `set_state(new_state: int)`.
- Produces: project main scene path `res://scenes/Main.tscn`.

- [ ] **Step 1: Create the project file**

```ini
; Engine configuration file.
config_version=5

[application]
config/name="Star Typing Adventure"
run/main_scene="res://scenes/Main.tscn"
config/features=PackedStringArray("4.3")

[display]
window/size/viewport_width=1152
window/size/viewport_height=648
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"

[rendering]
renderer/rendering_method="gl_compatibility"
```

- [ ] **Step 2: Create a minimal main script**

```gdscript
extends Node2D

enum GameState { START, PLAYING, RESULTS }

@onready var start_panel: Control = %StartPanel
@onready var results_panel: Control = %ResultsPanel

var state: GameState = GameState.START

func _ready() -> void:
	set_state(GameState.START)

func set_state(new_state: GameState) -> void:
	state = new_state
	start_panel.visible = state == GameState.START
	results_panel.visible = state == GameState.RESULTS

func _on_play_pressed() -> void:
	set_state(GameState.PLAYING)

func _on_retry_pressed() -> void:
	set_state(GameState.PLAYING)
```

- [ ] **Step 3: Create `scenes/Main.tscn` with HUD and overlays**

Use a `Node2D` root named `Main`, child `CanvasLayer` named `UI`, and unique-name controls for `StartPanel` and `ResultsPanel`. Connect Play and Retry buttons to the script methods.

- [ ] **Step 4: Run a parse check**

Run: `godot --headless --path . --quit-after 1`

Expected: Godot opens the project without GDScript parse errors. If `godot` is not installed, record that verification is unavailable.

- [ ] **Step 5: Commit**

```bash
git add project.godot scenes/Main.tscn scripts/main.gd
git commit -m "feat: add Godot project skeleton"
```

---

### Task 2: Word Bank

**Files:**
- Create: `scripts/word_bank.gd`
- Modify: `scripts/main.gd`

**Interfaces:**
- Produces: `WordBank.pick_target(score: int) -> String`.
- Produces: `WordBank.get_spawn_interval(score: int) -> float`.
- Produces: `WordBank.get_fall_speed(score: int) -> float`.
- Produces: `WordBank.get_max_targets(score: int) -> int`.

- [ ] **Step 1: Create `scripts/word_bank.gd`**

```gdscript
class_name WordBank
extends RefCounted

const LETTERS: Array[String] = ["a", "s", "d", "f", "j", "k", "l", "m", "r", "t", "p", "n"]
const SHORT_WORDS: Array[String] = ["cat", "dog", "sun", "book", "jump", "fish", "tree", "moon", "red", "blue"]
const COMMON_WORDS: Array[String] = ["apple", "happy", "planet", "little", "garden", "yellow", "school", "friend"]

static func pick_target(score: int) -> String:
	var roll := randf()
	if score < 80:
		return LETTERS.pick_random()
	if score < 220:
		return SHORT_WORDS.pick_random() if roll < 0.65 else LETTERS.pick_random()
	if roll < 0.50:
		return SHORT_WORDS.pick_random()
	if roll < 0.85:
		return COMMON_WORDS.pick_random()
	return LETTERS.pick_random()

static func get_spawn_interval(score: int) -> float:
	return maxf(0.85, 1.65 - float(score) / 450.0)

static func get_fall_speed(score: int) -> float:
	return minf(100.0, 56.0 + float(score) / 14.0)

static func get_max_targets(score: int) -> int:
	if score < 120:
		return 3
	if score < 320:
		return 4
	return 5
```

- [ ] **Step 2: Load the word bank from `main.gd`**

Use static calls directly as `WordBank.pick_target(score)`, `WordBank.get_spawn_interval(score)`, `WordBank.get_fall_speed(score)`, and `WordBank.get_max_targets(score)`.

- [ ] **Step 3: Run a parse check**

Run: `godot --headless --path . --quit-after 1`

Expected: no parser errors.

- [ ] **Step 4: Commit**

```bash
git add scripts/word_bank.gd scripts/main.gd
git commit -m "feat: add typing word bank"
```

---

### Task 3: Falling Word Target

**Files:**
- Create: `scenes/FallingWord.tscn`
- Create: `scripts/falling_word.gd`
- Modify: `scripts/main.gd`

**Interfaces:**
- Produces: `signal collected(node: FallingWord)`.
- Produces: `signal missed(node: FallingWord)`.
- Produces: `setup(target_text: String, fall_speed: float, play_bottom: float) -> void`.
- Produces: `matches_prefix(input_text: String) -> bool`.
- Produces: `is_complete_match(input_text: String) -> bool`.
- Produces: `set_match_length(length: int) -> void`.
- Produces: `collect() -> void`.

- [ ] **Step 1: Create `scripts/falling_word.gd`**

```gdscript
class_name FallingWord
extends Area2D

signal collected(node: FallingWord)
signal missed(node: FallingWord)

@onready var label: Label = %WordLabel
@onready var star: Polygon2D = %StarShape

var word: String = ""
var speed: float = 60.0
var bottom_limit: float = 640.0
var resolved := false

func setup(target_text: String, fall_speed: float, play_bottom: float) -> void:
	word = target_text
	speed = fall_speed
	bottom_limit = play_bottom
	label.text = word
	set_match_length(0)

func _process(delta: float) -> void:
	if resolved:
		return
	position.y += speed * delta
	if position.y > bottom_limit:
		resolved = true
		missed.emit(self)
		queue_free()

func matches_prefix(input_text: String) -> bool:
	return input_text.length() > 0 and word.begins_with(input_text)

func is_complete_match(input_text: String) -> bool:
	return input_text == word

func set_match_length(length: int) -> void:
	if length <= 0:
		label.add_theme_color_override("font_color", Color.WHITE)
	elif length >= word.length():
		label.add_theme_color_override("font_color", Color("#19324d"))
	else:
		label.add_theme_color_override("font_color", Color("#ffe66d"))

func collect() -> void:
	if resolved:
		return
	resolved = true
	collected.emit(self)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.35, 1.35), 0.08)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.18)
	tween.tween_callback(queue_free)
```

- [ ] **Step 2: Create `scenes/FallingWord.tscn`**

Use an `Area2D` root named `FallingWord`, a `Polygon2D` child named unique `%StarShape`, and a centered `Label` child named unique `%WordLabel`.

- [ ] **Step 3: Instantiate falling targets from `main.gd`**

Create a packed scene constant for `res://scenes/FallingWord.tscn`, add instances to `%PlayField`, connect `collected` and `missed`, and position each target at a random x coordinate near the top.

- [ ] **Step 4: Run a parse check**

Run: `godot --headless --path . --quit-after 1`

Expected: no parser errors.

- [ ] **Step 5: Commit**

```bash
git add scenes/FallingWord.tscn scripts/falling_word.gd scripts/main.gd
git commit -m "feat: add falling typing targets"
```

---

### Task 4: Gameplay Input, Score, Energy, And Results

**Files:**
- Modify: `scripts/main.gd`
- Modify: `scenes/Main.tscn`

**Interfaces:**
- Consumes: `FallingWord.matches_prefix`, `FallingWord.is_complete_match`, `FallingWord.set_match_length`, `FallingWord.collect`.
- Produces: typed input handling for letters, Backspace, and Enter.
- Produces: score, combo, best combo, energy, accuracy, start, retry, and results updates.

- [ ] **Step 1: Add game variables to `main.gd`**

Add `score`, `combo`, `best_combo`, `energy`, `typed_letters`, `mistakes`, `completed_targets`, `current_input`, `spawn_timer`, and `active_targets`.

- [ ] **Step 2: Add `_unhandled_input(event: InputEvent) -> void`**

Normalize physical letter input to lowercase, append letters during Playing state, handle Backspace and Enter, and call `evaluate_input()`.

- [ ] **Step 3: Add target resolution**

Sort matching targets by descending `position.y`, collect a complete match, award points based on word length, clear current input, and refresh the HUD.

- [ ] **Step 4: Add miss handling**

When a target misses, remove it from `active_targets`, reduce energy by 10, reset combo, update HUD, and switch to Results at zero energy.

- [ ] **Step 5: Add results formatting**

Show score, best combo, and accuracy percentage on the results panel.

- [ ] **Step 6: Run manual gameplay verification**

Run the project from Godot. Start a round, type matching letters and words, let stars miss, and confirm results appear when energy reaches zero.

- [ ] **Step 7: Commit**

```bash
git add scenes/Main.tscn scripts/main.gd
git commit -m "feat: implement typing game loop"
```

---

### Task 5: Polish And Final Verification

**Files:**
- Modify: `scenes/Main.tscn`
- Modify: `scripts/main.gd`
- Modify: `scripts/falling_word.gd`

**Interfaces:**
- Consumes: all previous game behavior.
- Produces: finished first playable prototype with clear child-friendly feedback.

- [ ] **Step 1: Improve visual presentation**

Add a starry background, readable HUD, friendly colors, and stable responsive anchors.

- [ ] **Step 2: Add gentle feedback**

Show short feedback text for correct completions, misses, and wrong input. Use color changes and small scale/position animation without harsh effects.

- [ ] **Step 3: Run parse verification**

Run: `godot --headless --path . --quit-after 1`

Expected: no parser errors. If Godot CLI is unavailable, state that clearly in the final response.

- [ ] **Step 4: Run repository status check**

Run: `git status --short`

Expected: only intentional files are modified or untracked.

- [ ] **Step 5: Commit**

```bash
git add project.godot scenes scripts docs/superpowers/plans/2026-07-02-star-typing-adventure.md
git commit -m "feat: finish star typing prototype"
```

