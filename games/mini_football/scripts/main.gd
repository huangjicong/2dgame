extends Node2D

enum GameMode { MATCH, PENALTY }
enum MatchState { READY, PLAYING, GOAL_PAUSE, FINISHED }
enum PenaltyState { AIMING, BALL_MOVING, ROUND_PAUSE, SHOOTOUT_OVER }

const MATCH_DURATION := 90.0
const WINNING_SCORE := 3
const FIELD_LEFT := 96.0
const FIELD_RIGHT := 1056.0
const FIELD_TOP := 72.0
const FIELD_BOTTOM := 576.0
const GOAL_TOP := 260.0
const GOAL_BOTTOM := 388.0
const PLAYER_GOAL := Vector2(116.0, 324.0)
const OPPONENT_GOAL := Vector2(1036.0, 324.0)
const PLAYER_START := Vector2(244.0, 292.0)
const OPPONENT_START := Vector2(860.0, 292.0)
const BALL_START := Vector2(564.0, 312.0)
const PLAYER_SPEED := 360.0
const OPPONENT_SPEED := 305.0
const BALL_FRICTION := 0.985
const DRIBBLE_DISTANCE := 62.0
const ACTOR_COLLISION_RADIUS := 30.0
const CONTACT_BALL_RELEASE_SPEED := 180.0
const TACKLE_DISTANCE := 78.0
const TACKLE_COOLDOWN := 0.45
const PLAYER_SHOOT_POWER := 820.0
const OPPONENT_SHOOT_POWER := 700.0
const PENALTY_SHOTS := 5
const PENALTY_POWER_MIN := 520.0
const PENALTY_POWER_MAX := 980.0
const PENALTY_BALL_START := Vector2(564.0, 486.0)
const PENALTY_SHOOTER_START := Vector2(540.0, 530.0)
const GOALKEEPER_START := Vector2(540.0, 112.0)

@onready var player_body: ColorRect = %PlayerBody
@onready var opponent_body: ColorRect = %OpponentBody
@onready var ball: Node2D = %Ball
@onready var score_label: Label = %ScoreLabel
@onready var timer_label: Label = %TimerLabel
@onready var status_label: Label = %StatusLabel
@onready var start_panel: Control = %StartPanel
@onready var result_panel: Control = %ResultPanel
@onready var result_title_label: Label = %ResultTitleLabel
@onready var result_score_label: Label = %ResultScoreLabel
@onready var sfx_player: AudioStreamPlayer = %SfxPlayer
@onready var goalkeeper_body: ColorRect = %GoalkeeperBody
@onready var power_bar: ProgressBar = %PowerBar

var game_mode: GameMode = GameMode.MATCH
var state: MatchState = MatchState.READY
var penalty_state: PenaltyState = PenaltyState.AIMING
var player_score := 0
var opponent_score := 0
var match_time_left := MATCH_DURATION
var ball_velocity := Vector2.ZERO
var opponent_tackle_cooldown := 0.0
var tackle_cooldown := 0.0
var goal_pause_timer := 0.0
var status_message_timer := 0.0
var last_player_direction := Vector2.RIGHT
var last_opponent_direction := Vector2.LEFT
var penalty_score := 0
var penalty_shots_taken := 0
var penalty_power := 0.0
var penalty_power_direction := 1.0
var penalty_aim := 0.0
var penalty_round_timer := 0.0
var goalkeeper_target := GOALKEEPER_START
var penalty_charging := false
var shoot_stream: AudioStreamWAV
var tackle_stream: AudioStreamWAV
var goal_stream: AudioStreamWAV
var finish_stream: AudioStreamWAV
var button_stream: AudioStreamWAV

func _ready() -> void:
	setup_audio()
	set_state(MatchState.READY)
	reset_positions()
	update_hud()

func _process(delta: float) -> void:
	if state == MatchState.PLAYING and game_mode == GameMode.MATCH:
		update_match(delta)
	elif state == MatchState.PLAYING and game_mode == GameMode.PENALTY:
		update_penalty(delta)
	elif state == MatchState.GOAL_PAUSE:
		goal_pause_timer -= delta
		if goal_pause_timer <= 0.0:
			reset_positions()
			set_state(MatchState.PLAYING)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE and game_mode == GameMode.PENALTY and state == MatchState.PLAYING:
			penalty_charging = true
		elif event.keycode == KEY_SPACE and state == MatchState.PLAYING:
			var direction := (ball_center() - player_center()).normalized()
			if direction == Vector2.ZERO:
				direction = last_player_direction
			shoot_ball(direction, PLAYER_SHOOT_POWER)
		elif event.keycode == KEY_E and state == MatchState.PLAYING:
			try_tackle()
		elif event.keycode == KEY_ENTER and state == MatchState.PLAYING:
			var direction := (ball_center() - opponent_center()).normalized()
			if direction == Vector2.ZERO:
				direction = last_opponent_direction
			shoot_ball_from(opponent_center(), direction, OPPONENT_SHOOT_POWER)
		elif event.keycode == KEY_SLASH and state == MatchState.PLAYING:
			try_opponent_tackle()
		elif event.keycode == KEY_R:
			if game_mode == GameMode.PENALTY:
				start_penalty_shootout()
			else:
				start_match()
	elif event is InputEventKey and not event.pressed and not event.echo:
		if event.keycode == KEY_SPACE and game_mode == GameMode.PENALTY and state == MatchState.PLAYING:
			if penalty_state == PenaltyState.AIMING and penalty_charging:
				take_penalty_shot()
			penalty_charging = false

func set_state(new_state: MatchState) -> void:
	state = new_state
	start_panel.visible = state == MatchState.READY
	result_panel.visible = state == MatchState.FINISHED
	power_bar.visible = game_mode == GameMode.PENALTY and state == MatchState.PLAYING

func _on_start_pressed() -> void:
	play_sfx(button_stream)
	start_match()

func _on_penalty_pressed() -> void:
	play_sfx(button_stream)
	start_penalty_shootout()

func _on_retry_pressed() -> void:
	play_sfx(button_stream)
	if game_mode == GameMode.PENALTY:
		start_penalty_shootout()
	else:
		start_match()

func start_match() -> void:
	game_mode = GameMode.MATCH
	player_score = 0
	opponent_score = 0
	match_time_left = MATCH_DURATION
	ball_velocity = Vector2.ZERO
	opponent_tackle_cooldown = 0.0
	tackle_cooldown = 0.0
	status_message_timer = 0.0
	last_player_direction = Vector2.RIGHT
	last_opponent_direction = Vector2.LEFT
	player_body.visible = true
	opponent_body.visible = true
	goalkeeper_body.visible = false
	power_bar.visible = false
	reset_positions()
	set_state(MatchState.PLAYING)
	update_hud()

func start_penalty_shootout() -> void:
	game_mode = GameMode.PENALTY
	penalty_state = PenaltyState.AIMING
	penalty_score = 0
	penalty_shots_taken = 0
	penalty_power = 0.0
	penalty_power_direction = 1.0
	penalty_aim = 0.0
	penalty_round_timer = 0.0
	penalty_charging = false
	ball_velocity = Vector2.ZERO
	player_body.visible = true
	opponent_body.visible = false
	goalkeeper_body.visible = true
	reset_penalty_round()
	set_state(MatchState.PLAYING)
	update_hud()

func reset_after_goal(scoring_side: int) -> void:
	play_sfx(goal_stream)
	if scoring_side > 0:
		player_score += 1
		status_label.text = "P1 scores!"
	else:
		opponent_score += 1
		status_label.text = "P2 scores. Next kickoff."
	update_hud()
	if player_score >= WINNING_SCORE or opponent_score >= WINNING_SCORE:
		finish_match()
		return
	goal_pause_timer = 1.15
	ball_velocity = Vector2.ZERO
	set_state(MatchState.GOAL_PAUSE)

func finish_match() -> void:
	set_state(MatchState.FINISHED)
	ball_velocity = Vector2.ZERO
	play_sfx(finish_stream)
	if player_score > opponent_score:
		result_title_label.text = "P1 Wins!"
	elif opponent_score > player_score:
		result_title_label.text = "P2 Wins!"
	else:
		result_title_label.text = "Draw"
	result_score_label.text = "P1 %d : %d P2" % [player_score, opponent_score]
	status_label.text = "Press R to restart."
	update_hud()

func update_match(delta: float) -> void:
	match_time_left = maxf(0.0, match_time_left - delta)
	tackle_cooldown = maxf(0.0, tackle_cooldown - delta)
	opponent_tackle_cooldown = maxf(0.0, opponent_tackle_cooldown - delta)
	status_message_timer = maxf(0.0, status_message_timer - delta)
	update_player(delta)
	update_opponent(delta)
	resolve_actor_collision()
	update_ball(delta)
	var goal := check_goal()
	if goal != 0:
		reset_after_goal(goal)
	elif match_time_left <= 0.0:
		finish_match()
	else:
		update_hud()

func update_player(delta: float) -> void:
	var input_direction := Vector2.ZERO
	if Input.is_key_pressed(KEY_W):
		input_direction.y -= 1.0
	if Input.is_key_pressed(KEY_A):
		input_direction.x -= 1.0
	if Input.is_key_pressed(KEY_S):
		input_direction.y += 1.0
	if Input.is_key_pressed(KEY_D):
		input_direction.x += 1.0
	if input_direction != Vector2.ZERO:
		input_direction = input_direction.normalized()
		last_player_direction = input_direction
		player_body.position += input_direction * PLAYER_SPEED * delta
		player_body.position = clamp_actor_position(player_body.position)
	if player_center().distance_to(ball_center()) <= DRIBBLE_DISTANCE and ball_velocity.length() < 280.0:
		ball.position = clamp_ball_position(player_center() + last_player_direction * 38.0)
		ball_velocity = last_player_direction * 120.0

func update_opponent(delta: float) -> void:
	var input_direction := Vector2.ZERO
	if Input.is_key_pressed(KEY_UP):
		input_direction.y -= 1.0
	if Input.is_key_pressed(KEY_LEFT):
		input_direction.x -= 1.0
	if Input.is_key_pressed(KEY_DOWN):
		input_direction.y += 1.0
	if Input.is_key_pressed(KEY_RIGHT):
		input_direction.x += 1.0
	if input_direction != Vector2.ZERO:
		input_direction = input_direction.normalized()
		last_opponent_direction = input_direction
		opponent_body.position += input_direction * OPPONENT_SPEED * delta
		opponent_body.position = clamp_actor_position(opponent_body.position)
	if opponent_center().distance_to(ball_center()) <= DRIBBLE_DISTANCE and ball_velocity.length() < 280.0:
		ball.position = clamp_ball_position(opponent_center() + last_opponent_direction * 38.0)
		ball_velocity = last_opponent_direction * 120.0

func update_ball(delta: float) -> void:
	ball.position += ball_velocity * delta
	ball.call("set_roll_from_velocity", ball_velocity, delta)
	ball_velocity *= pow(BALL_FRICTION, delta * 60.0)
	if ball_velocity.length() < 8.0:
		ball_velocity = Vector2.ZERO
	var center := ball_center()
	if center.y < FIELD_TOP or center.y > FIELD_BOTTOM:
		ball_velocity.y *= -0.72
	if center.x < FIELD_LEFT and not is_in_goal_y(center.y):
		ball_velocity.x = absf(ball_velocity.x) * 0.72
	if center.x > FIELD_RIGHT and not is_in_goal_y(center.y):
		ball_velocity.x = -absf(ball_velocity.x) * 0.72
	ball.position = clamp_ball_position(ball.position)

func shoot_ball(direction: Vector2, power: float) -> void:
	shoot_ball_from(player_center(), direction, power)

func shoot_ball_from(shooter_center: Vector2, direction: Vector2, power: float) -> void:
	if shooter_center.distance_to(ball_center()) > DRIBBLE_DISTANCE:
		return
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	ball_velocity = direction.normalized() * power
	play_sfx(shoot_stream)
	show_status("Shot!")

func try_tackle() -> void:
	if tackle_cooldown > 0.0:
		return
	tackle_cooldown = TACKLE_COOLDOWN
	if player_center().distance_to(opponent_center()) <= TACKLE_DISTANCE and player_center().distance_to(ball_center()) <= TACKLE_DISTANCE:
		var tackle_direction := (ball_center() - player_center()).normalized()
		if tackle_direction == Vector2.ZERO:
			tackle_direction = last_player_direction
		last_player_direction = tackle_direction
		ball.position = clamp_ball_position(player_center() + last_player_direction * 44.0)
		ball_velocity = last_player_direction * 260.0
		play_sfx(tackle_stream)
		status_label.text = "Tackle won!"
		status_message_timer = 0.8
	else:
		show_status("Missed tackle.")

func try_opponent_tackle() -> void:
	if opponent_tackle_cooldown > 0.0:
		return
	opponent_tackle_cooldown = TACKLE_COOLDOWN
	if opponent_center().distance_to(player_center()) <= TACKLE_DISTANCE and opponent_center().distance_to(ball_center()) <= TACKLE_DISTANCE:
		var tackle_direction := (ball_center() - opponent_center()).normalized()
		if tackle_direction == Vector2.ZERO:
			tackle_direction = last_opponent_direction
		last_opponent_direction = tackle_direction
		ball.position = clamp_ball_position(opponent_center() + last_opponent_direction * 44.0)
		ball_velocity = last_opponent_direction * 260.0
		play_sfx(tackle_stream)
		show_status("P2 tackle won!")
	else:
		show_status("P2 missed tackle.")

func resolve_actor_collision() -> void:
	var delta_between_players := opponent_center() - player_center()
	var distance := delta_between_players.length()
	var minimum_distance := ACTOR_COLLISION_RADIUS * 2.0
	if distance >= minimum_distance:
		return
	var collision_direction := Vector2.RIGHT
	if distance > 0.001:
		collision_direction = delta_between_players / distance
	var overlap := minimum_distance - distance
	var push := collision_direction * (overlap * 0.5)
	player_body.position -= push
	opponent_body.position += push
	player_body.position = clamp_actor_position(player_body.position)
	opponent_body.position = clamp_actor_position(opponent_body.position)
	release_ball_on_contact(collision_direction)

func release_ball_on_contact(collision_direction: Vector2) -> void:
	var player_has_ball := player_center().distance_to(ball_center()) <= DRIBBLE_DISTANCE
	var opponent_has_ball := opponent_center().distance_to(ball_center()) <= DRIBBLE_DISTANCE
	if player_has_ball and opponent_has_ball:
		ball_velocity = collision_direction * CONTACT_BALL_RELEASE_SPEED
	elif player_has_ball:
		ball_velocity = -collision_direction * CONTACT_BALL_RELEASE_SPEED
	elif opponent_has_ball:
		ball_velocity = collision_direction * CONTACT_BALL_RELEASE_SPEED

func check_goal() -> int:
	var center := ball_center()
	if center.x >= FIELD_RIGHT and is_in_goal_y(center.y):
		return 1
	if center.x <= FIELD_LEFT and is_in_goal_y(center.y):
		return -1
	return 0

func update_hud() -> void:
	if game_mode == GameMode.PENALTY:
		score_label.text = "Penalty %d/%d" % [penalty_score, PENALTY_SHOTS]
		timer_label.text = "Shot %d/%d" % [min(penalty_shots_taken + 1, PENALTY_SHOTS), PENALTY_SHOTS]
		power_bar.value = penalty_power * 100.0
		if state == MatchState.PLAYING and status_message_timer <= 0.0:
			status_label.text = "A/D aim, hold Space for power, release to shoot"
		return
	score_label.text = "P1 %d : %d P2" % [player_score, opponent_score]
	timer_label.text = "%02ds" % ceili(match_time_left)
	if state == MatchState.PLAYING and status_message_timer <= 0.0:
		status_label.text = "P1 WASD/E/Space | P2 Arrows///Enter | R restart"

func update_penalty(delta: float) -> void:
	status_message_timer = maxf(0.0, status_message_timer - delta)
	update_penalty_aim()
	if penalty_state == PenaltyState.AIMING:
		if penalty_charging:
			penalty_power += penalty_power_direction * delta * 1.7
			if penalty_power >= 1.0:
				penalty_power = 1.0
				penalty_power_direction = -1.0
			elif penalty_power <= 0.0:
				penalty_power = 0.0
				penalty_power_direction = 1.0
	elif penalty_state == PenaltyState.BALL_MOVING:
		update_ball(delta)
		goalkeeper_body.position = goalkeeper_body.position.move_toward(goalkeeper_target, 520.0 * delta)
		if ball_center().y <= FIELD_TOP + 18.0 or ball_velocity.length() <= 12.0:
			resolve_penalty_shot()
	elif penalty_state == PenaltyState.ROUND_PAUSE:
		penalty_round_timer -= delta
		if penalty_round_timer <= 0.0:
			if penalty_shots_taken >= PENALTY_SHOTS:
				finish_penalty_shootout()
			else:
				reset_penalty_round()
	update_hud()

func update_penalty_aim() -> void:
	if penalty_state != PenaltyState.AIMING:
		return
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		penalty_aim -= 0.04
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		penalty_aim += 0.04
	penalty_aim = clampf(penalty_aim, -1.0, 1.0)
	player_body.position.x = PENALTY_SHOOTER_START.x + penalty_aim * 70.0

func take_penalty_shot() -> void:
	if penalty_state != PenaltyState.AIMING:
		return
	var power := lerpf(PENALTY_POWER_MIN, PENALTY_POWER_MAX, penalty_power)
	var target := Vector2(576.0 + penalty_aim * 210.0, FIELD_TOP - 8.0)
	var direction := (target - ball_center()).normalized()
	ball_velocity = direction * power
	var keeper_guess := randi_range(-1, 1)
	goalkeeper_target = GOALKEEPER_START + Vector2(keeper_guess * 130.0, 0.0)
	penalty_state = PenaltyState.BALL_MOVING
	penalty_shots_taken += 1
	play_sfx(shoot_stream)
	show_status("Shot %d!" % penalty_shots_taken)

func resolve_penalty_shot() -> void:
	var saved := goalkeeper_body.position.distance_to(ball.position) < 92.0
	var on_target := ball_center().x >= 420.0 and ball_center().x <= 732.0 and ball_center().y <= FIELD_TOP + 28.0
	if on_target and not saved:
		penalty_score += 1
		play_sfx(goal_stream)
		show_status("Goal!")
	else:
		play_sfx(tackle_stream)
		show_status("Saved!" if saved else "Wide!")
	ball_velocity = Vector2.ZERO
	penalty_round_timer = 1.0
	penalty_state = PenaltyState.ROUND_PAUSE

func reset_penalty_round() -> void:
	penalty_state = PenaltyState.AIMING
	penalty_power = 0.0
	penalty_power_direction = 1.0
	penalty_aim = 0.0
	penalty_charging = false
	player_body.position = PENALTY_SHOOTER_START
	goalkeeper_body.position = GOALKEEPER_START
	goalkeeper_target = GOALKEEPER_START
	ball.position = PENALTY_BALL_START
	ball_velocity = Vector2.ZERO
	status_message_timer = 0.0
	update_hud()

func finish_penalty_shootout() -> void:
	penalty_state = PenaltyState.SHOOTOUT_OVER
	set_state(MatchState.FINISHED)
	play_sfx(finish_stream)
	result_title_label.text = "Shootout Complete"
	result_score_label.text = "%d / %d scored" % [penalty_score, PENALTY_SHOTS]
	status_label.text = "Press R to restart."

func show_status(message: String) -> void:
	status_label.text = message
	status_message_timer = 0.8

func setup_audio() -> void:
	shoot_stream = build_tone_stream(150.0, 0.12, 0.32)
	tackle_stream = build_tone_stream(320.0, 0.09, 0.28)
	goal_stream = build_rising_stream()
	finish_stream = build_finish_stream()
	button_stream = build_tone_stream(620.0, 0.06, 0.18)

func play_sfx(stream: AudioStreamWAV) -> void:
	if stream == null:
		return
	sfx_player.stop()
	sfx_player.stream = stream
	sfx_player.pitch_scale = 1.0
	sfx_player.play()

func build_tone_stream(frequency: float, duration: float, volume: float) -> AudioStreamWAV:
	var sample_rate := 44100
	var sample_count := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var envelope := minf(t / 0.012, 1.0) * maxf(0.0, 1.0 - t / duration)
		var wave := sin(TAU * frequency * t) + 0.35 * sin(TAU * frequency * 2.0 * t)
		var sample := int(clampf(wave * envelope * volume, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream

func build_rising_stream() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.55
	var sample_count := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var frequency := lerpf(440.0, 880.0, t / duration)
		var envelope := minf(t / 0.02, 1.0) * maxf(0.0, 1.0 - t / duration)
		var wave := sin(TAU * frequency * t) + 0.28 * sin(TAU * frequency * 1.5 * t)
		var sample := int(clampf(wave * envelope * 0.26, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream

func build_finish_stream() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.5
	var sample_count := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var notes: Array[float] = [392.0, 523.25, 659.25]
	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var note_index: int = min(int(t / 0.16), notes.size() - 1)
		var local_t := fmod(t, 0.16)
		var envelope := minf(local_t / 0.018, 1.0) * maxf(0.0, 1.0 - local_t / 0.17)
		var wave := sin(TAU * notes[note_index] * t)
		var sample := int(clampf(wave * envelope * 0.24, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream

func reset_positions() -> void:
	player_body.position = PLAYER_START
	opponent_body.position = OPPONENT_START
	ball.position = BALL_START
	ball_velocity = Vector2.ZERO

func player_center() -> Vector2:
	return player_body.position + player_body.size * 0.5

func opponent_center() -> Vector2:
	return opponent_body.position + opponent_body.size * 0.5

func ball_center() -> Vector2:
	return ball.position

func ball_radius() -> float:
	return float(ball.get("visual_radius"))

func clamp_actor_position(actor_position: Vector2) -> Vector2:
	return Vector2(
		clampf(actor_position.x, FIELD_LEFT + 8.0, FIELD_RIGHT - 56.0),
		clampf(actor_position.y, FIELD_TOP + 8.0, FIELD_BOTTOM - 56.0)
	)

func clamp_ball_position(ball_position: Vector2) -> Vector2:
	var center := ball_position
	var radius := ball_radius()
	var min_x: float = FIELD_LEFT + radius
	var max_x: float = FIELD_RIGHT - radius
	if is_in_goal_y(center.y):
		min_x = FIELD_LEFT - 38.0
		max_x = FIELD_RIGHT + 38.0
	return Vector2(
		clampf(ball_position.x, min_x, max_x),
		clampf(ball_position.y, FIELD_TOP + radius, FIELD_BOTTOM - radius)
	)

func is_in_goal_y(y: float) -> bool:
	return y >= GOAL_TOP and y <= GOAL_BOTTOM
