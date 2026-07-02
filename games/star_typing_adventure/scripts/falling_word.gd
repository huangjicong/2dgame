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
	resolved = false
	label.text = word
	set_match_length(0)
	star.color = _color_for_word(word)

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
		label.add_theme_color_override("font_outline_color", Color("#23304d"))
	elif length >= word.length():
		label.add_theme_color_override("font_color", Color("#19324d"))
		label.add_theme_color_override("font_outline_color", Color.WHITE)
	else:
		label.add_theme_color_override("font_color", Color("#ffe66d"))
		label.add_theme_color_override("font_outline_color", Color("#23304d"))

func collect() -> void:
	if resolved:
		return
	resolved = true
	collected.emit(self)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.35, 1.35), 0.08)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.18)
	tween.tween_callback(queue_free)

func _color_for_word(target: String) -> Color:
	var colors: Array[Color] = [
		Color("#ffcf56"),
		Color("#66d9ff"),
		Color("#ff7aa2"),
		Color("#83e377"),
		Color("#caa8ff")
	]
	return colors[target.length() % colors.size()]
