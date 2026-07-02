extends Node2D

@onready var body: ColorRect = %Body
@onready var value_label: Label = %ValueLabel

var value := 1
var lane := 1
var speed := 0.35
var progress := 0.0
var resolved := false

func setup(item_value: int, item_lane: int, item_speed: float) -> void:
	value = item_value
	lane = item_lane
	speed = item_speed
	progress = 0.0
	resolved = false
	value_label.text = str(value)
	_update_color(3)

func advance(delta: float, lane_points: Array[Vector2]) -> bool:
	if resolved:
		return false
	progress = minf(1.15, progress + speed * delta)
	var start := lane_points[lane]
	var end := Vector2(576.0 + float(lane - 1) * 230.0, 522.0)
	position = start.lerp(end, progress)
	var visual_scale := lerpf(0.35, 1.35, progress)
	scale = Vector2.ONE * visual_scale
	z_index = int(progress * 100.0)
	return progress >= 0.92

func is_ready_to_resolve() -> bool:
	return progress >= 0.92 and not resolved

func mark_resolved() -> void:
	resolved = true

func refresh_for_player(player_value: int) -> void:
	_update_color(player_value)

func _update_color(player_value: int) -> void:
	if value <= player_value:
		body.color = Color("#68d391")
		value_label.add_theme_color_override("font_color", Color("#123524"))
	else:
		body.color = Color("#ff6b6b")
		value_label.add_theme_color_override("font_color", Color.WHITE)
