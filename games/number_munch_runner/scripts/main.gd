extends Node2D

enum GameState { START, PLAYING, RESULTS }

const NUMBER_ITEM_SCENE := preload("res://games/number_munch_runner/scenes/NumberItem.tscn")
const LANES: Array[Vector2] = [Vector2(456, 158), Vector2(576, 138), Vector2(696, 158)]
const PLAYER_X: Array[float] = [346.0, 576.0, 806.0]

@onready var lane_layer: Node2D = %LaneLayer
@onready var item_layer: Node2D = %ItemLayer
@onready var player_body: ColorRect = %PlayerBody
@onready var player_value_label: Label = %PlayerValueLabel
@onready var score_label: Label = %ScoreLabel
@onready var value_label: Label = %ValueLabel
@onready var hearts_label: Label = %HeartsLabel
@onready var feedback_label: Label = %FeedbackLabel
@onready var start_panel: Control = %StartPanel
@onready var results_panel: Control = %ResultsPanel
@onready var result_score_label: Label = %ResultScoreLabel
@onready var result_value_label: Label = %ResultValueLabel

var state: GameState = GameState.START
var player_lane := 1
var player_value := 3
var best_value := 3
var hearts := 3
var score := 0
var run_time := 0.0
var spawn_timer := 0.0
var items: Array[Node2D] = []

func _ready() -> void:
	randomize()
	set_state(GameState.START)
	update_hud()

func _draw() -> void:
	var bottom_left := Vector2(238, 650)
	var bottom_mid_left := Vector2(462, 650)
	var bottom_mid_right := Vector2(690, 650)
	var bottom_right := Vector2(914, 650)
	var horizon := Vector2(576, 116)
	draw_colored_polygon(PackedVector2Array([bottom_left, bottom_right, horizon]), Color("#23345f"))
	for point in [bottom_left, bottom_mid_left, bottom_mid_right, bottom_right]:
		draw_line(point, horizon, Color("#83b7ff"), 4.0)
	for i in range(6):
		var t := float(i) / 6.0
		var y := lerpf(190.0, 630.0, t)
		var half_width := lerpf(44.0, 350.0, t)
		draw_line(Vector2(576.0 - half_width, y), Vector2(576.0 + half_width, y), Color(1, 1, 1, 0.12), 2.0)

func _process(delta: float) -> void:
	if state != GameState.PLAYING:
		return
	run_time += delta
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_item()
		spawn_timer = maxf(0.62, 1.25 - run_time * 0.012)
	for item in items.duplicate():
		if item.advance(delta, LANES) and item.is_ready_to_resolve():
			resolve_item(item)
	refresh_item_colors()

func _unhandled_input(event: InputEvent) -> void:
	if state != GameState.PLAYING:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_LEFT or event.keycode == KEY_A:
			move_player(-1)
		elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
			move_player(1)

func set_state(new_state: GameState) -> void:
	state = new_state
	start_panel.visible = state == GameState.START
	results_panel.visible = state == GameState.RESULTS
	feedback_label.visible = state == GameState.PLAYING

func _on_play_pressed() -> void:
	start_round()

func _on_retry_pressed() -> void:
	start_round()

func start_round() -> void:
	for item in items:
		if is_instance_valid(item):
			item.queue_free()
	items.clear()
	player_lane = 1
	player_value = 3
	best_value = 3
	hearts = 3
	score = 0
	run_time = 0.0
	spawn_timer = 0.2
	update_player_position(false)
	set_state(GameState.PLAYING)
	show_feedback("Eat smaller numbers!")
	update_hud()

func move_player(direction: int) -> void:
	player_lane = clampi(player_lane + direction, 0, 2)
	update_player_position(true)

func update_player_position(animated: bool) -> void:
	var target_position := Vector2(PLAYER_X[player_lane] - 54.0, 520.0)
	if animated:
		var tween := create_tween()
		tween.tween_property(player_body, "position", target_position, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		player_body.position = target_position

func spawn_item() -> void:
	var lane := randi_range(0, 2)
	var value := pick_item_value()
	var item: Node2D = NUMBER_ITEM_SCENE.instantiate()
	item_layer.add_child(item)
	item.setup(value, lane, get_item_speed())
	item.refresh_for_player(player_value)
	items.append(item)

func pick_item_value() -> int:
	var high := player_value + randi_range(2, 8)
	if randf() < 0.62:
		return randi_range(1, max(1, player_value))
	return randi_range(player_value + 1, high)

func get_item_speed() -> float:
	return minf(0.82, 0.34 + run_time * 0.008)

func resolve_item(item: Node2D) -> void:
	item.mark_resolved()
	items.erase(item)
	if item.lane != player_lane:
		item.queue_free()
		return
	if item.value <= player_value:
		player_value += item.value
		best_value = max(best_value, player_value)
		score += item.value * 10
		show_feedback("+%d Yum!" % item.value)
		pop_player()
	else:
		hearts -= 1
		show_feedback("Too big!")
		shake_player()
	item.queue_free()
	update_hud()
	if hearts <= 0:
		finish_round()

func finish_round() -> void:
	for item in items:
		if is_instance_valid(item):
			item.queue_free()
	items.clear()
	result_score_label.text = "Score: %d" % score
	result_value_label.text = "Biggest Number: %d" % best_value
	set_state(GameState.RESULTS)

func update_hud() -> void:
	score_label.text = "Score: %d" % score
	value_label.text = "Number: %d" % player_value
	hearts_label.text = "Hearts: " + "♥".repeat(max(0, hearts))
	player_value_label.text = str(player_value)
	refresh_item_colors()

func refresh_item_colors() -> void:
	for item in items:
		if is_instance_valid(item):
			item.refresh_for_player(player_value)

func show_feedback(text: String) -> void:
	feedback_label.text = text
	var tween := create_tween()
	tween.tween_property(feedback_label, "scale", Vector2(1.08, 1.08), 0.07)
	tween.tween_property(feedback_label, "scale", Vector2.ONE, 0.12)

func pop_player() -> void:
	var tween := create_tween()
	tween.tween_property(player_body, "scale", Vector2(1.12, 1.12), 0.08)
	tween.tween_property(player_body, "scale", Vector2.ONE, 0.12)

func shake_player() -> void:
	var start := player_body.position
	var tween := create_tween()
	tween.tween_property(player_body, "position", start + Vector2(12, 0), 0.04)
	tween.tween_property(player_body, "position", start - Vector2(12, 0), 0.04)
	tween.tween_property(player_body, "position", start, 0.04)
