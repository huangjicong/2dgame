extends Node2D

const StickmanFighter = preload("res://games/stickman_brawler/scripts/fighter.gd")
const StickmanEnemyAI = preload("res://games/stickman_brawler/scripts/enemy_ai.gd")
const StickmanPoseAnimator = preload("res://games/stickman_brawler/scripts/pose_animator.gd")

enum GameState { READY, PLAYING, WAVE_CLEAR, VICTORY, DEFEAT }

const BATTLE_MUSIC_PATH := "res://games/stickman_brawler/assets/music/fight_looped.wav"
const PLAYER_START := Vector2(150.0, 500.0)
const CAMERA_MIN_X := 576.0
const CAMERA_MAX_X := 1850.0
const STAGE_LEFT := 64.0
const STAGE_RIGHT := 2300.0
const WAVES := [
	{
		"explore_left": STAGE_LEFT,
		"explore_right": 980.0,
		"progress_gate": 760.0,
		"spawns": [Vector2(560.0, 500.0), Vector2(690.0, 500.0)],
		"elite": false,
	},
	{
		"explore_left": 360.0,
		"explore_right": 1530.0,
		"progress_gate": 1360.0,
		"spawns": [Vector2(1030.0, 500.0), Vector2(1160.0, 500.0), Vector2(1280.0, 500.0)],
		"elite": false,
	},
	{
		"explore_left": 920.0,
		"explore_right": STAGE_RIGHT,
		"progress_gate": 1930.0,
		"spawns": [Vector2(1620.0, 500.0)],
		"elite": true,
	},
]

@onready var player: StickmanFighter = %Player
@onready var enemy_container: Node2D = %EnemyContainer
@onready var camera: Camera2D = %Camera2D
@onready var health_bar: ProgressBar = %HealthBar
@onready var progress_label: Label = %ProgressLabel
@onready var feedback_label: Label = %FeedbackLabel
@onready var result_panel: Control = %ResultPanel
@onready var result_label: Label = %ResultLabel
@onready var music_player: AudioStreamPlayer = %MusicPlayer

var state: GameState = GameState.READY
var current_wave_index := 0
var active_enemies: Array[StickmanFighter] = []
var defeated_count := 0
var combo_count := 0
var feedback_timer := 0.0
var hit_stop_timer := 0.0
var explore_left := STAGE_LEFT
var explore_right := STAGE_RIGHT
var progress_gate := STAGE_RIGHT

func _ready() -> void:
	setup_music()
	start_game()

func _exit_tree() -> void:
	if music_player != null:
		music_player.stop()
		music_player.stream = null

func _process(delta: float) -> void:
	if hit_stop_timer > 0.0:
		hit_stop_timer = maxf(0.0, hit_stop_timer - delta)
		if hit_stop_timer <= 0.0:
			Engine.time_scale = 1.0
	if state == GameState.PLAYING:
		handle_player_input()
		update_enemy_ai(delta)
		resolve_attacks()
		update_zone_lock()
		update_camera()
		if not player.is_alive():
			finish_game(false)
	feedback_timer = maxf(0.0, feedback_timer - delta)
	if feedback_timer <= 0.0 and state == GameState.PLAYING:
		feedback_label.text = ""
	update_hud()

func start_game() -> void:
	state = GameState.PLAYING
	current_wave_index = 0
	defeated_count = 0
	combo_count = 0
	feedback_timer = 0.0
	hit_stop_timer = 0.0
	Engine.time_scale = 1.0
	player.global_position = PLAYER_START
	player.velocity = Vector2.ZERO
	player.setup_fighter(true, 120, 360.0, 1.0)
	result_panel.visible = false
	clear_enemies()
	spawn_wave()
	if should_play_music() and music_player.stream != null and not music_player.playing:
		music_player.play()
	update_hud()

func should_play_music() -> bool:
	return DisplayServer.get_name() != "headless"

func setup_music() -> void:
	var battle_music := ResourceLoader.load(BATTLE_MUSIC_PATH)
	if battle_music is AudioStreamWAV:
		battle_music.loop_mode = AudioStreamWAV.LOOP_FORWARD
	if battle_music is AudioStream:
		music_player.stream = battle_music
		music_player.volume_db = -11.0

func spawn_wave() -> void:
	if current_wave_index >= WAVES.size():
		finish_game(true)
		return
	state = GameState.PLAYING
	var wave: Dictionary = WAVES[current_wave_index]
	explore_left = float(wave["explore_left"])
	explore_right = float(wave["explore_right"])
	progress_gate = float(wave["progress_gate"])
	active_enemies.clear()
	for spawn_position in wave["spawns"]:
		active_enemies.append(spawn_enemy(spawn_position, bool(wave["elite"])))
	feedback_label.text = "Wave %d" % (current_wave_index + 1)
	feedback_timer = 1.0

func spawn_enemy(spawn_position: Vector2, elite_enemy: bool) -> StickmanFighter:
	var enemy := StickmanFighter.new()
	enemy.name = "EliteEnemy" if elite_enemy else "Enemy"
	enemy.global_position = spawn_position
	enemy.scale = Vector2(1.18, 1.18) if elite_enemy else Vector2.ONE
	enemy.modulate = Color(0.9, 0.18, 0.16, 1.0) if elite_enemy else Color(0.16, 0.18, 0.2, 1.0)
	var sprite := AnimatedSprite2D.new()
	sprite.name = "AnimatedSprite2D"
	enemy.add_child(sprite)
	add_stickman_visual(enemy, Color(0.9, 0.18, 0.16, 1.0) if elite_enemy else Color(0.05, 0.05, 0.055, 1.0))
	add_pose_animator(enemy, Color(0.9, 0.18, 0.16, 1.0) if elite_enemy else Color(0.05, 0.05, 0.055, 1.0))
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var shape := CapsuleShape2D.new()
	shape.radius = 18.0
	shape.height = 74.0
	collision.shape = shape
	collision.position = Vector2(0.0, -38.0)
	enemy.add_child(collision)
	enemy_container.add_child(enemy)
	enemy.setup_fighter(false, 125 if elite_enemy else 55, 265.0 if elite_enemy else 235.0, 1.25 if elite_enemy else 0.8)
	enemy.damaged.connect(_on_enemy_damaged)
	enemy.knocked_down.connect(_on_enemy_knocked_down)
	enemy.died.connect(_on_enemy_died)
	var ai := StickmanEnemyAI.new()
	ai.name = "EnemyAI"
	enemy.add_child(ai)
	ai.setup(enemy, player, elite_enemy)
	ai.set_active(true)
	return enemy

func update_zone_lock() -> void:
	var right_limit := explore_right
	if not active_enemies.is_empty():
		right_limit = minf(explore_right, progress_gate)
	player.global_position.x = clampf(player.global_position.x, explore_left, right_limit)

func finish_game(victory: bool) -> void:
	state = GameState.VICTORY if victory else GameState.DEFEAT
	result_panel.visible = true
	result_label.text = "Victory" if victory else "Defeat"
	feedback_label.text = "Press R to restart"

func restart_game() -> void:
	start_game()

func handle_player_input() -> void:
	var direction := 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction += 1.0
	player.request_move(direction)
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_SPACE):
		player.request_jump()
	if Input.is_key_pressed(KEY_J):
		player.request_light_attack()
	if Input.is_key_pressed(KEY_K):
		player.request_heavy_attack()
	if Input.is_key_pressed(KEY_R) and state != GameState.PLAYING:
		restart_game()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			restart_game()

func _on_enemy_died(fighter: StickmanFighter) -> void:
	active_enemies.erase(fighter)
	defeated_count += 1
	combo_count += 1
	feedback_label.text = "KO x%d" % combo_count
	feedback_timer = 1.2
	if active_enemies.is_empty():
		current_wave_index += 1
		if current_wave_index >= WAVES.size():
			finish_game(true)
		else:
			state = GameState.WAVE_CLEAR
			call_deferred("spawn_wave")

func _on_enemy_damaged(amount: int) -> void:
	feedback_label.text = "Hit -%d" % amount
	feedback_timer = 0.35
	apply_hit_stop(0.045)

func _on_enemy_knocked_down(fighter: StickmanFighter) -> void:
	feedback_label.text = "Knockdown"
	feedback_timer = 0.85
	apply_hit_stop(0.07)

func clear_enemies() -> void:
	for child in enemy_container.get_children():
		child.queue_free()
	active_enemies.clear()

func update_enemy_ai(delta: float) -> void:
	for enemy in active_enemies:
		if enemy == null:
			continue
		var ai := enemy.get_node_or_null("EnemyAI")
		if ai is StickmanEnemyAI:
			ai.update_ai(delta)

func resolve_attacks() -> void:
	for enemy in active_enemies:
		if enemy == null or not enemy.is_alive():
			continue
		player.apply_attack_to(enemy)
		enemy.apply_attack_to(player)

func update_camera() -> void:
	camera.global_position.x = clampf(player.global_position.x + 260.0, CAMERA_MIN_X, CAMERA_MAX_X)

func update_hud() -> void:
	health_bar.max_value = player.max_health
	health_bar.value = player.health
	if state == GameState.VICTORY:
		progress_label.text = "Stage clear"
	elif state == GameState.DEFEAT:
		progress_label.text = "Try again"
	else:
		progress_label.text = "Wave %d / %d  KOs %d" % [min(current_wave_index + 1, WAVES.size()), WAVES.size(), defeated_count]

func add_stickman_visual(parent: Node, line_color: Color) -> void:
	var head := Line2D.new()
	head.name = "Head"
	head.position = Vector2(0.0, -74.0)
	head.points = PackedVector2Array([Vector2(10, 0), Vector2(7, 7), Vector2(0, 10), Vector2(-7, 7), Vector2(-10, 0), Vector2(-7, -7), Vector2(0, -10), Vector2(7, -7), Vector2(10, 0)])
	head.width = 5.0
	head.default_color = line_color
	parent.add_child(head)
	var body := Line2D.new()
	body.name = "BodyLines"
	body.points = PackedVector2Array([Vector2(0, -64), Vector2(0, -28), Vector2(-22, -48), Vector2(22, -48), Vector2(0, -28), Vector2(-18, 0), Vector2(0, -28), Vector2(20, 0)])
	body.width = 6.0
	body.default_color = line_color
	parent.add_child(body)

func add_pose_animator(parent: Node, line_color: Color) -> void:
	var animator := StickmanPoseAnimator.new()
	animator.name = "PoseAnimator"
	animator.line_color = line_color
	parent.add_child(animator)

func apply_hit_stop(duration: float) -> void:
	hit_stop_timer = duration
	Engine.time_scale = 0.18
