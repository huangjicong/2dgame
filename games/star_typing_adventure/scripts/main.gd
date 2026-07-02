extends Node2D

enum GameState { START, PLAYING, RESULTS }
enum PracticeMode { LETTERS, MIXED }

const FALLING_WORD_SCENE := preload("res://games/star_typing_adventure/scenes/FallingWord.tscn")
const WordBank := preload("res://games/star_typing_adventure/scripts/word_bank.gd")
const PLAY_WIDTH := 1152.0
const PLAY_BOTTOM := 620.0

@onready var play_field: Node2D = %PlayField
@onready var start_panel: Control = %StartPanel
@onready var results_panel: Control = %ResultsPanel
@onready var score_label: Label = %ScoreLabel
@onready var combo_label: Label = %ComboLabel
@onready var energy_bar: ProgressBar = %EnergyBar
@onready var accuracy_label: Label = %AccuracyLabel
@onready var input_label: Label = %InputLabel
@onready var feedback_label: Label = %FeedbackLabel
@onready var result_score_label: Label = %ResultScoreLabel
@onready var result_combo_label: Label = %ResultComboLabel
@onready var result_accuracy_label: Label = %ResultAccuracyLabel
@onready var success_audio_player: AudioStreamPlayer = %SuccessAudioPlayer

var state: GameState = GameState.START
var practice_mode: PracticeMode = PracticeMode.MIXED
var score := 0
var combo := 0
var best_combo := 0
var energy := 100
var typed_letters := 0
var mistakes := 0
var completed_targets := 0
var current_input := ""
var spawn_timer := 0.0
var active_targets: Array[Area2D] = []

func _ready() -> void:
	randomize()
	success_audio_player.stream = build_celebration_stream()
	set_state(GameState.START)
	update_hud()

func _process(delta: float) -> void:
	if state != GameState.PLAYING:
		return
	spawn_timer -= delta
	if spawn_timer <= 0.0 and active_targets.size() < WordBank.get_max_targets(score):
		spawn_target()
		spawn_timer = WordBank.get_spawn_interval(score)

func _unhandled_input(event: InputEvent) -> void:
	if state != GameState.PLAYING:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_BACKSPACE:
			current_input = current_input.substr(0, max(0, current_input.length() - 1))
			evaluate_input()
			return
		if event.keycode == KEY_ENTER:
			current_input = ""
			evaluate_input()
			return
		if event.keycode >= KEY_A and event.keycode <= KEY_Z:
			var letter := String.chr(event.keycode).to_lower()
			current_input += letter
			typed_letters += 1
			evaluate_input()

func set_state(new_state: GameState) -> void:
	state = new_state
	start_panel.visible = state == GameState.START
	results_panel.visible = state == GameState.RESULTS
	input_label.visible = state == GameState.PLAYING
	feedback_label.visible = state == GameState.PLAYING

func _on_letters_pressed() -> void:
	practice_mode = PracticeMode.LETTERS
	start_round()

func _on_words_pressed() -> void:
	practice_mode = PracticeMode.MIXED
	start_round()

func _on_play_pressed() -> void:
	practice_mode = PracticeMode.MIXED
	start_round()

func _on_retry_pressed() -> void:
	start_round()

func start_round() -> void:
	for target in active_targets:
		if is_instance_valid(target):
			target.queue_free()
	active_targets.clear()
	score = 0
	combo = 0
	best_combo = 0
	energy = 100
	typed_letters = 0
	mistakes = 0
	completed_targets = 0
	current_input = ""
	spawn_timer = 0.2
	set_state(GameState.PLAYING)
	show_feedback("Ready!")
	update_hud()

func spawn_target() -> void:
	var target: Area2D = FALLING_WORD_SCENE.instantiate()
	play_field.add_child(target)
	var margin := 90.0
	target.position = Vector2(randf_range(margin, PLAY_WIDTH - margin), -40.0)
	var target_text := WordBank.pick_letter() if practice_mode == PracticeMode.LETTERS else WordBank.pick_target(score)
	target.setup(target_text, WordBank.get_fall_speed(score), PLAY_BOTTOM)
	target.collected.connect(_on_target_collected)
	target.missed.connect(_on_target_missed)
	active_targets.append(target)

func evaluate_input() -> void:
	input_label.text = "Type: " + (current_input if current_input != "" else "_")
	for target in active_targets:
		if is_instance_valid(target):
			target.set_match_length(0)
	if current_input == "":
		return
	var matches := active_targets.filter(func(target: Area2D) -> bool:
		return is_instance_valid(target) and target.matches_prefix(current_input)
	)
	if matches.is_empty():
		mistakes += 1
		show_feedback("Try again!")
		shake_input()
		update_hud()
		return
	matches.sort_custom(func(a: Area2D, b: Area2D) -> bool:
		return a.position.y > b.position.y
	)
	for target in matches:
		target.set_match_length(current_input.length())
	var completed: Area2D = null
	for target in matches:
		if target.is_complete_match(current_input):
			completed = target
			break
	if completed != null:
		award_for_word(completed.word)
		active_targets.erase(completed)
		completed.collect()
		play_success_sound()
		current_input = ""
		completed_targets += 1
		show_feedback("Great!")
		update_hud()

func award_for_word(word: String) -> void:
	combo += 1
	best_combo = max(best_combo, combo)
	if word.length() == 1:
		score += 10 + combo
	elif word.length() <= 4:
		score += word.length() * 10 + combo
	else:
		score += word.length() * 12 + combo

func _on_target_collected(node: Area2D) -> void:
	active_targets.erase(node)

func _on_target_missed(node: Area2D) -> void:
	active_targets.erase(node)
	energy = max(0, energy - 10)
	combo = 0
	show_feedback("Keep going!")
	update_hud()
	if energy <= 0:
		finish_round()

func finish_round() -> void:
	current_input = ""
	for target in active_targets:
		if is_instance_valid(target):
			target.queue_free()
	active_targets.clear()
	result_score_label.text = "Score: %d" % score
	result_combo_label.text = "Best Combo: %d" % best_combo
	result_accuracy_label.text = "Accuracy: %d%%" % get_accuracy_percent()
	set_state(GameState.RESULTS)

func update_hud() -> void:
	score_label.text = "Score: %d" % score
	combo_label.text = "Combo: %d" % combo
	energy_bar.value = energy
	accuracy_label.text = "Accuracy: %d%%" % get_accuracy_percent()
	input_label.text = "Type: " + (current_input if current_input != "" else "_")

func get_accuracy_percent() -> int:
	var total := typed_letters + mistakes
	if total <= 0:
		return 100
	return int(round(float(max(0, typed_letters - mistakes)) / float(total) * 100.0))

func show_feedback(text: String) -> void:
	feedback_label.text = text
	feedback_label.modulate = Color.WHITE
	var tween := create_tween()
	tween.tween_property(feedback_label, "scale", Vector2(1.08, 1.08), 0.08)
	tween.tween_property(feedback_label, "scale", Vector2.ONE, 0.12)

func play_success_sound() -> void:
	if success_audio_player.stream == null:
		return
	success_audio_player.stop()
	success_audio_player.pitch_scale = 1.0 + minf(float(combo), 10.0) * 0.018
	success_audio_player.play()

func build_celebration_stream() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.42
	var sample_count := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var notes: Array[float] = [523.25, 659.25, 783.99]
	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var note_index = min(int(t / 0.14), notes.size() - 1)
		var local_t := fmod(t, 0.14)
		var envelope := minf(local_t / 0.018, 1.0) * maxf(0.0, 1.0 - local_t / 0.16)
		var wave := sin(TAU * notes[note_index] * t) + 0.35 * sin(TAU * notes[note_index] * 2.0 * t)
		var sample := int(clampf(wave * envelope * 0.32, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream

func shake_input() -> void:
	var start_position := input_label.position
	var tween := create_tween()
	tween.tween_property(input_label, "position", start_position + Vector2(8, 0), 0.04)
	tween.tween_property(input_label, "position", start_position - Vector2(8, 0), 0.04)
	tween.tween_property(input_label, "position", start_position, 0.04)
