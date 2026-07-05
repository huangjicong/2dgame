extends Node2D

const StickmanFighter = preload("res://games/stickman_brawler/scripts/fighter.gd")
const StickmanEnemyAI = preload("res://games/stickman_brawler/scripts/enemy_ai.gd")
const StickmanPoseAnimator = preload("res://games/stickman_brawler/scripts/pose_animator.gd")

enum GameState { MENU, READY, PLAYING, PAUSED, WAVE_CLEAR, VICTORY, DEFEAT }

const BATTLE_MUSIC_PATH := "res://games/stickman_brawler/assets/music/swinging_sweet.ogg"
const PUNCH_SFX_PATHS := [
	"res://games/stickman_brawler/assets/music/punch/qubodupPunch01.ogg",
	"res://games/stickman_brawler/assets/music/punch/qubodupPunch02.ogg",
	"res://games/stickman_brawler/assets/music/punch/qubodupPunch03.ogg",
]
const ATTACK_SFX_PATHS := [
	"res://games/stickman_brawler/assets/music/swish/swosh-01.ogg",
	"res://games/stickman_brawler/assets/music/swish/swosh-02.ogg",
	"res://games/stickman_brawler/assets/music/swish/swosh-03.ogg",
]
const STAGE_ASSET_DIR := "res://games/stickman_brawler/assets/stage/"
const PLAYER_MAX_LIVES := 3
const COMBO_WINDOW := 1.25
const COMBO_DAMAGE_STEP := 0.08
const MAX_COMBO_DAMAGE_MULTIPLIER := 1.6
const HIT_SPARK_LIFETIME := 0.18
const DAMAGE_NUMBER_LIFETIME := 0.55
const HEALTH_PICKUP_AMOUNT := 32
const PICKUP_COLLECT_RADIUS := 52.0
const WEAPON_PICKUP_COLLECT_RADIUS := 56.0
const PLAYER_MAX_RAGE := 100.0
const RAGE_GAIN_PER_DAMAGE := 1.15
const SPECIAL_ATTACK_RADIUS := 185.0
const SPECIAL_ATTACK_DAMAGE := 38
const PLAYABLE_GROUND_Y := 500.0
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
		"pickups": [Vector2(840.0, 486.0)],
		"weapon_pickups": [{ "type": "staff", "position": Vector2(420.0, 486.0) }],
		"elite": false,
		"stage_theme": "cartoon_city",
	},
	{
		"explore_left": 360.0,
		"explore_right": 1530.0,
		"progress_gate": 1360.0,
		"spawns": [Vector2(1030.0, 500.0), Vector2(1160.0, 500.0), Vector2(1280.0, 500.0)],
		"pickups": [Vector2(1460.0, 486.0)],
		"weapon_pickups": [{ "type": "dagger", "position": Vector2(940.0, 486.0) }],
		"elite": false,
		"stage_theme": "streets_day",
	},
	{
		"explore_left": 920.0,
		"explore_right": STAGE_RIGHT,
		"progress_gate": 1930.0,
		"spawns": [Vector2(1620.0, 500.0)],
		"pickups": [Vector2(2100.0, 486.0)],
		"weapon_pickups": [{ "type": "hammer", "position": Vector2(1500.0, 486.0) }],
		"elite": true,
		"boss": true,
		"stage_theme": "streets_night",
	},
]

@onready var player: StickmanFighter = %Player
@onready var enemy_container: Node2D = %EnemyContainer
@onready var camera: Camera2D = %Camera2D
@onready var health_bar: ProgressBar = %HealthBar
@onready var stamina_bar: ProgressBar = %StaminaBar
@onready var rage_bar: ProgressBar = %RageBar
@onready var progress_label: Label = %ProgressLabel
@onready var weapon_label: Label = %WeaponLabel
@onready var boss_label: Label = %BossLabel
@onready var boss_health_bar: ProgressBar = %BossHealthBar
@onready var feedback_label: Label = %FeedbackLabel
@onready var menu_panel: Control = %MenuPanel
@onready var pause_panel: Control = %PausePanel
@onready var result_panel: Control = %ResultPanel
@onready var result_label: Label = %ResultLabel
@onready var stage_art: Node2D = %OpenGameArtStage
@onready var music_player: AudioStreamPlayer = %MusicPlayer
@onready var hit_audio_player: AudioStreamPlayer = %HitAudioPlayer
@onready var attack_audio_player: AudioStreamPlayer = %AttackAudioPlayer

var state: GameState = GameState.READY
var current_wave_index := 0
var active_enemies: Array[StickmanFighter] = []
var active_pickups: Array[Node2D] = []
var active_weapon_pickups: Array[Node2D] = []
var attack_slot_enemy: StickmanFighter
var boss_enemy_ref: StickmanFighter
var defeated_count := 0
var combo_count := 0
var player_lives := PLAYER_MAX_LIVES
var player_rage := 0.0
var combo_timer := 0.0
var feedback_timer := 0.0
var hit_stop_timer := 0.0
var shake_timer := 0.0
var shake_strength := 0.0
var camera_base_position := Vector2.ZERO
var explore_left := STAGE_LEFT
var explore_right := STAGE_RIGHT
var progress_gate := STAGE_RIGHT
var punch_sfx_streams: Array[AudioStream] = []
var attack_sfx_streams: Array[AudioStream] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	setup_stage_art()
	setup_music()
	setup_hit_sfx()
	setup_attack_sfx()
	camera_base_position = camera.offset
	if not player.attack_started.is_connected(_on_player_attack_started):
		player.attack_started.connect(_on_player_attack_started)
	show_main_menu()

func _exit_tree() -> void:
	if music_player != null:
		music_player.stop()
		music_player.stream = null
	if hit_audio_player != null:
		hit_audio_player.stop()
		hit_audio_player.stream = null
	if attack_audio_player != null:
		attack_audio_player.stop()
		attack_audio_player.stream = null

func _process(delta: float) -> void:
	if hit_stop_timer > 0.0:
		hit_stop_timer = maxf(0.0, hit_stop_timer - delta)
		if hit_stop_timer <= 0.0:
			Engine.time_scale = 1.0
	update_screen_shake(delta)
	if state == GameState.PAUSED:
		update_hud()
		return
	if state == GameState.PLAYING:
		handle_player_input()
		update_enemy_attack_slot()
		update_enemy_ai(delta)
		resolve_attacks()
		update_pickups()
		update_weapon_pickups()
		update_zone_lock()
		update_camera()
		if combo_timer > 0.0:
			combo_timer = maxf(0.0, combo_timer - delta)
			if combo_timer <= 0.0:
				reset_combo()
		if not player.is_alive():
			handle_player_life_lost()
	feedback_timer = maxf(0.0, feedback_timer - delta)
	if feedback_timer <= 0.0 and state == GameState.PLAYING:
		feedback_label.text = ""
	update_hud()

func show_main_menu() -> void:
	state = GameState.MENU
	get_tree().paused = false
	Engine.time_scale = 1.0
	menu_panel.visible = true
	pause_panel.visible = false
	result_panel.visible = false
	feedback_label.text = ""
	clear_enemies()
	clear_pickups()
	clear_weapon_pickups()
	update_hud()

func start_game() -> void:
	get_tree().paused = false
	state = GameState.PLAYING
	current_wave_index = 0
	defeated_count = 0
	player_lives = PLAYER_MAX_LIVES
	player_rage = 0.0
	feedback_timer = 0.0
	hit_stop_timer = 0.0
	shake_timer = 0.0
	shake_strength = 0.0
	camera.offset = camera_base_position
	Engine.time_scale = 1.0
	menu_panel.visible = false
	pause_panel.visible = false
	player.global_position = PLAYER_START
	player.velocity = Vector2.ZERO
	player.setup_fighter(true, 120, 360.0, 1.0)
	reset_combo()
	result_panel.visible = false
	clear_enemies()
	clear_pickups()
	clear_weapon_pickups()
	spawn_wave()
	play_music_if_available()
	update_hud()

func toggle_pause() -> void:
	set_paused(state != GameState.PAUSED)

func set_paused(value: bool) -> void:
	state = GameState.PAUSED if value else GameState.PLAYING
	get_tree().paused = value
	pause_panel.visible = value
	feedback_label.text = "" if value else feedback_label.text
	update_hud()

func should_play_audio() -> bool:
	return DisplayServer.get_name() != "headless"

func setup_music() -> void:
	music_player.stop()
	music_player.stream = null
	music_player.volume_db = -80.0

func play_music_if_available() -> void:
	return

func setup_hit_sfx() -> void:
	punch_sfx_streams.clear()
	for path in PUNCH_SFX_PATHS:
		var stream := ResourceLoader.load(path)
		if stream is AudioStream:
			punch_sfx_streams.append(stream)
	hit_audio_player.volume_db = -1.0

func play_hit_sfx() -> void:
	if not should_play_audio() or punch_sfx_streams.is_empty():
		return
	hit_audio_player.stop()
	hit_audio_player.stream = punch_sfx_streams.pick_random()
	hit_audio_player.volume_db = -1.0
	hit_audio_player.play()

func setup_attack_sfx() -> void:
	attack_sfx_streams.clear()
	for path in ATTACK_SFX_PATHS:
		var stream := ResourceLoader.load(path)
		if stream is AudioStream:
			attack_sfx_streams.append(stream)
	attack_audio_player.volume_db = -5.0

func play_attack_sfx(attack_name: String) -> void:
	if not should_play_audio() or attack_sfx_streams.is_empty():
		return
	attack_audio_player.stop()
	attack_audio_player.stream = attack_sfx_streams.pick_random()
	attack_audio_player.volume_db = -3.0 if attack_name == "attack_heavy" else -5.0
	attack_audio_player.play()

func setup_stage_art(stage_theme: String = "cartoon_city") -> void:
	for child in stage_art.get_children():
		child.queue_free()
	match stage_theme:
		"streets_day":
			add_streets_of_fight_stage(false)
		"streets_night":
			add_streets_of_fight_stage(true)
		_:
			add_cartoon_city_stage()
	add_playable_ground_layer()

func add_cartoon_city_stage() -> void:
	add_stage_sprite("cartoon_city/backgrnd_480x600.png", Vector2(0.0, 48.0), Vector2(4.0, 4.0), -30)
	add_stage_sprite("cartoon_city/backgrnd.png", Vector2(800.0, 104.0), Vector2(7.0, 7.0), -25)
	add_stage_sprite("cartoon_city/backgrnd-2.png", Vector2(1560.0, 96.0), Vector2(4.4, 4.4), -25)

func add_streets_of_fight_stage(night_variant: bool) -> void:
	var back := add_stage_sprite("back.png", Vector2(0.0, 80.0), Vector2(3.4, 3.4), -30)
	var fore := add_stage_sprite("fore.png", Vector2(0.0, 288.0), Vector2(3.4, 3.4), -20)
	if night_variant:
		if back != null:
			back.modulate = Color(0.46, 0.52, 0.72, 1.0)
		if fore != null:
			fore.modulate = Color(0.58, 0.62, 0.82, 1.0)

func add_playable_ground_layer() -> void:
	var ground := Polygon2D.new()
	ground.name = "PlayableGround"
	ground.polygon = PackedVector2Array([Vector2(0.0, PLAYABLE_GROUND_Y), Vector2(2400.0, PLAYABLE_GROUND_Y), Vector2(2400.0, 648.0), Vector2(0.0, 648.0)])
	ground.color = Color(0.56, 0.46, 0.34, 1.0)
	ground.z_index = -9
	stage_art.add_child(ground)

	var edge := Line2D.new()
	edge.name = "PlayableGroundEdge"
	edge.points = PackedVector2Array([Vector2(0.0, PLAYABLE_GROUND_Y), Vector2(2400.0, PLAYABLE_GROUND_Y)])
	edge.width = 8.0
	edge.default_color = Color(0.18, 0.13, 0.09, 1.0)
	edge.z_index = -4
	stage_art.add_child(edge)

	for x in range(0, 2401, 160):
		var detail := Line2D.new()
		detail.name = "GroundDetail"
		detail.points = PackedVector2Array([Vector2(float(x), PLAYABLE_GROUND_Y + 34.0), Vector2(float(x + 92), 648.0)])
		detail.width = 3.0
		detail.default_color = Color(0.42, 0.34, 0.25, 0.55)
		detail.z_index = -8
		stage_art.add_child(detail)

func add_stage_sprite(asset_name: String, position_value: Vector2, scale_value: Vector2, z_index_value: int) -> Sprite2D:
	var image := Image.load_from_file(ProjectSettings.globalize_path(STAGE_ASSET_DIR + asset_name))
	if image == null:
		push_warning("Could not load stage asset: %s" % asset_name)
		return null
	var sprite := Sprite2D.new()
	sprite.name = asset_name.get_file().get_basename()
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.centered = false
	sprite.position = position_value
	sprite.scale = scale_value
	sprite.z_index = z_index_value
	stage_art.add_child(sprite)
	return sprite

func spawn_wave() -> void:
	if current_wave_index >= WAVES.size():
		finish_game(true)
		return
	state = GameState.PLAYING
	var wave: Dictionary = WAVES[current_wave_index]
	apply_wave_stage_theme(wave)
	explore_left = float(wave["explore_left"])
	explore_right = float(wave["explore_right"])
	progress_gate = float(wave["progress_gate"])
	active_enemies.clear()
	for spawn_position in wave["spawns"]:
		active_enemies.append(spawn_enemy(spawn_position, bool(wave["elite"]), bool(wave.get("boss", false))))
	spawn_wave_pickups(wave)
	spawn_wave_weapon_pickups(wave)
	feedback_label.text = "Boss incoming" if bool(wave.get("boss", false)) else "Wave %d" % (current_wave_index + 1)
	feedback_timer = 1.0

func spawn_wave_pickups(wave: Dictionary) -> void:
	for pickup_position in wave.get("pickups", []):
		active_pickups.append(spawn_health_pickup(pickup_position))

func spawn_wave_weapon_pickups(wave: Dictionary) -> void:
	for pickup_data in wave.get("weapon_pickups", []):
		active_weapon_pickups.append(spawn_weapon_pickup(str(pickup_data["type"]), pickup_data["position"]))

func spawn_health_pickup(world_position: Vector2) -> Node2D:
	var pickup := Node2D.new()
	pickup.name = "HealthBottle"
	pickup.global_position = world_position
	pickup.z_index = 18
	add_child(pickup)

	var body := Polygon2D.new()
	body.name = "BottleBody"
	body.polygon = PackedVector2Array([Vector2(-11.0, -28.0), Vector2(11.0, -28.0), Vector2(15.0, 6.0), Vector2(8.0, 22.0), Vector2(-8.0, 22.0), Vector2(-15.0, 6.0)])
	body.color = Color(0.92, 0.16, 0.18, 1.0)
	pickup.add_child(body)

	var cap := Polygon2D.new()
	cap.name = "BottleCap"
	cap.polygon = PackedVector2Array([Vector2(-7.0, -38.0), Vector2(7.0, -38.0), Vector2(7.0, -28.0), Vector2(-7.0, -28.0)])
	cap.color = Color(0.95, 0.95, 0.88, 1.0)
	pickup.add_child(cap)

	var cross_horizontal := Line2D.new()
	cross_horizontal.name = "HealthCrossH"
	cross_horizontal.points = PackedVector2Array([Vector2(-7.0, -5.0), Vector2(7.0, -5.0)])
	cross_horizontal.width = 4.0
	cross_horizontal.default_color = Color.WHITE
	pickup.add_child(cross_horizontal)

	var cross_vertical := Line2D.new()
	cross_vertical.name = "HealthCrossV"
	cross_vertical.points = PackedVector2Array([Vector2(0.0, -12.0), Vector2(0.0, 2.0)])
	cross_vertical.width = 4.0
	cross_vertical.default_color = Color.WHITE
	pickup.add_child(cross_vertical)
	return pickup

func spawn_weapon_pickup(weapon_type: String, world_position: Vector2) -> Node2D:
	var pickup := Node2D.new()
	pickup.name = "WeaponPickup"
	pickup.global_position = world_position
	pickup.z_index = 20
	pickup.set_meta("weapon_type", weapon_type)
	add_child(pickup)

	var line := Line2D.new()
	line.name = "WeaponShape"
	line.width = 7.0
	line.default_color = Color(0.94, 0.78, 0.3, 1.0)
	match weapon_type:
		"dagger":
			line.points = PackedVector2Array([Vector2(-18.0, 12.0), Vector2(18.0, -24.0)])
			line.default_color = Color(0.78, 0.88, 0.96, 1.0)
		"hammer":
			line.points = PackedVector2Array([Vector2(-20.0, 18.0), Vector2(14.0, -16.0), Vector2(30.0, -22.0), Vector2(18.0, -34.0)])
			line.default_color = Color(0.64, 0.56, 0.48, 1.0)
		_:
			line.points = PackedVector2Array([Vector2(-30.0, 12.0), Vector2(30.0, -28.0)])
	pickup.add_child(line)
	return pickup

func apply_wave_stage_theme(wave: Dictionary) -> void:
	setup_stage_art(str(wave.get("stage_theme", "cartoon_city")))

func spawn_enemy(spawn_position: Vector2, elite_enemy: bool, boss_enemy: bool = false) -> StickmanFighter:
	var enemy := StickmanFighter.new()
	enemy.name = "Boss" if boss_enemy else "EliteEnemy" if elite_enemy else "Enemy"
	enemy.global_position = spawn_position
	enemy.scale = Vector2(1.36, 1.36) if boss_enemy else Vector2(1.18, 1.18) if elite_enemy else Vector2.ONE
	enemy.modulate = Color(0.55, 0.08, 0.1, 1.0) if boss_enemy else Color(0.9, 0.18, 0.16, 1.0) if elite_enemy else Color(0.16, 0.18, 0.2, 1.0)
	var sprite := AnimatedSprite2D.new()
	sprite.name = "AnimatedSprite2D"
	enemy.add_child(sprite)
	add_stickman_visual(enemy, Color(0.55, 0.08, 0.1, 1.0) if boss_enemy else Color(0.9, 0.18, 0.16, 1.0) if elite_enemy else Color(0.05, 0.05, 0.055, 1.0))
	add_pose_animator(enemy, Color(0.55, 0.08, 0.1, 1.0) if boss_enemy else Color(0.9, 0.18, 0.16, 1.0) if elite_enemy else Color(0.05, 0.05, 0.055, 1.0))
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var shape := CapsuleShape2D.new()
	shape.radius = 18.0
	shape.height = 74.0
	collision.shape = shape
	collision.position = Vector2(0.0, -38.0)
	enemy.add_child(collision)
	enemy_container.add_child(enemy)
	enemy.setup_fighter(false, 260 if boss_enemy else 125 if elite_enemy else 55, 245.0 if boss_enemy else 265.0 if elite_enemy else 235.0, 1.45 if boss_enemy else 1.25 if elite_enemy else 0.8)
	if boss_enemy:
		boss_enemy_ref = enemy
	enemy.damaged.connect(_on_enemy_damaged)
	enemy.knocked_down.connect(_on_enemy_knocked_down)
	enemy.died.connect(_on_enemy_died)
	enemy.attack_started.connect(_on_enemy_attack_started.bind(enemy))
	var ai := StickmanEnemyAI.new()
	ai.name = "EnemyAI"
	enemy.add_child(ai)
	ai.setup(enemy, player, elite_enemy, boss_enemy)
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
	player.request_attack_turn(direction)
	var dash_pressed := Input.is_key_pressed(KEY_L) or Input.is_key_pressed(KEY_SHIFT)
	if dash_pressed:
		player.request_dash(direction)
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_SPACE):
		player.request_jump()
	if Input.is_key_pressed(KEY_J):
		player.request_light_attack()
	if Input.is_key_pressed(KEY_K):
		player.request_heavy_attack()
	if Input.is_key_pressed(KEY_U):
		try_special_attack()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ENTER and state == GameState.MENU:
			start_game()
		if event.keycode == KEY_ESCAPE and (state == GameState.PLAYING or state == GameState.PAUSED):
			toggle_pause()
		if event.keycode == KEY_R:
			restart_game()

func _on_enemy_died(fighter: StickmanFighter) -> void:
	if fighter == boss_enemy_ref:
		boss_enemy_ref = null
	active_enemies.erase(fighter)
	defeated_count += 1
	feedback_label.text = "KO x%d" % defeated_count
	feedback_timer = 1.2
	if active_enemies.is_empty():
		current_wave_index += 1
		if current_wave_index >= WAVES.size():
			finish_game(true)
		else:
			state = GameState.WAVE_CLEAR
			call_deferred("spawn_wave")

func _on_enemy_damaged(amount: int) -> void:
	register_player_hit(amount)
	spawn_hit_spark(player.global_position.lerp(attack_slot_enemy.global_position, 0.5) if attack_slot_enemy != null else player.global_position)
	spawn_damage_number(amount, attack_slot_enemy.global_position if attack_slot_enemy != null else player.global_position)
	apply_screen_shake(5.0, 0.12)
	feedback_timer = 0.35
	play_hit_sfx()
	apply_hit_stop(0.045)

func register_player_hit(amount: int) -> void:
	combo_count += 1
	combo_timer = COMBO_WINDOW
	player.damage_multiplier = get_combo_damage_multiplier()
	gain_rage(amount)
	feedback_label.text = "Combo x%d  -%d" % [combo_count, amount]

func gain_rage(amount: int) -> void:
	player_rage = minf(PLAYER_MAX_RAGE, player_rage + float(amount) * RAGE_GAIN_PER_DAMAGE)

func can_use_special_attack() -> bool:
	return state == GameState.PLAYING and player_rage >= PLAYER_MAX_RAGE and player.is_alive()

func try_special_attack() -> void:
	if not can_use_special_attack():
		return
	apply_special_attack()

func apply_special_attack() -> void:
	player_rage = 0.0
	var hit_count := 0
	spawn_special_range_preview()
	for enemy in active_enemies:
		if enemy == null or not enemy.is_alive():
			continue
		if enemy.global_position.distance_to(player.global_position) <= SPECIAL_ATTACK_RADIUS:
			enemy.receive_hit(SPECIAL_ATTACK_DAMAGE, Vector2(760.0 * signf(enemy.global_position.x - player.global_position.x), -260.0), 0.85)
			spawn_hit_spark(enemy.global_position + Vector2(0.0, -52.0))
			spawn_damage_number(SPECIAL_ATTACK_DAMAGE, enemy.global_position)
			hit_count += 1
	player_rage = 0.0
	if hit_count > 0:
		feedback_label.text = "SPECIAL x%d" % hit_count
		feedback_timer = 0.9
		play_hit_sfx()
	apply_screen_shake(14.0, 0.22)
	apply_hit_stop(0.08)

func get_combo_damage_multiplier() -> float:
	return minf(MAX_COMBO_DAMAGE_MULTIPLIER, 1.0 + float(maxi(combo_count - 1, 0)) * COMBO_DAMAGE_STEP)

func reset_combo() -> void:
	combo_count = 0
	combo_timer = 0.0
	player.damage_multiplier = 1.0

func _on_enemy_knocked_down(fighter: StickmanFighter) -> void:
	feedback_label.text = "Knockdown"
	feedback_timer = 0.85
	apply_screen_shake(9.0, 0.18)
	apply_hit_stop(0.07)

func _on_player_attack_started(attack_name: String, range_value: float, attack_origin_value: Vector2, facing_value: float) -> void:
	play_attack_sfx(attack_name)
	spawn_attack_range_preview(player, attack_name, range_value, attack_origin_value, facing_value, false)

func _on_enemy_attack_started(attack_name: String, range_value: float, attack_origin_value: Vector2, facing_value: float, enemy: StickmanFighter) -> void:
	spawn_attack_range_preview(enemy, attack_name, range_value, attack_origin_value, facing_value, true)

func spawn_attack_range_preview(source: StickmanFighter, attack_name: String, range_value: float, attack_origin_value: Vector2, facing_value: float, enemy_preview: bool = false) -> void:
	var preview := Polygon2D.new()
	preview.name = "AttackRangePreview"
	preview.name = "EnemyAttackRangePreview" if enemy_preview else "AttackRangePreview"
	var center := source.global_position + Vector2(attack_origin_value.x * facing_value, attack_origin_value.y)
	var half_height := 28.0 if attack_name == "attack_light" else 38.0
	var start_x := -range_value * 0.24
	var end_x := range_value
	preview.global_position = center
	preview.polygon = PackedVector2Array([
		Vector2(start_x * facing_value, -half_height),
		Vector2(end_x * facing_value, -half_height),
		Vector2((end_x + 20.0) * facing_value, 0.0),
		Vector2(end_x * facing_value, half_height),
		Vector2(start_x * facing_value, half_height),
	])
	preview.color = Color(1.0, 0.2, 0.12, 0.22) if enemy_preview else Color(1.0, 0.82, 0.24, 0.24)
	preview.z_index = 25
	add_child(preview)

	var outline := Line2D.new()
	outline.name = "AttackRangeOutline"
	outline.name = "EnemyAttackRangeOutline" if enemy_preview else "AttackRangeOutline"
	outline.points = preview.polygon
	outline.closed = true
	outline.width = 3.0
	outline.default_color = Color(1.0, 0.28, 0.16, 0.78) if enemy_preview else Color(1.0, 0.9, 0.28, 0.78)
	preview.add_child(outline)

	var tween := create_tween()
	tween.tween_property(preview, "modulate:a", 0.0, 0.16)
	tween.tween_callback(preview.queue_free)

func spawn_special_range_preview() -> void:
	var preview := Polygon2D.new()
	preview.name = "SpecialRangePreview"
	preview.global_position = player.global_position + Vector2(0.0, -38.0)
	var points := PackedVector2Array()
	for index in range(32):
		points.append(Vector2(SPECIAL_ATTACK_RADIUS, 0.0).rotated(TAU * float(index) / 32.0))
	preview.polygon = points
	preview.color = Color(1.0, 0.28, 0.12, 0.18)
	preview.z_index = 24
	add_child(preview)
	var outline := Line2D.new()
	outline.name = "SpecialRangeOutline"
	outline.points = points
	outline.closed = true
	outline.width = 4.0
	outline.default_color = Color(1.0, 0.45, 0.18, 0.85)
	preview.add_child(outline)
	var tween := create_tween()
	tween.tween_property(preview, "scale", Vector2(1.12, 1.12), 0.18)
	tween.parallel().tween_property(preview, "modulate:a", 0.0, 0.18)
	tween.tween_callback(preview.queue_free)

func update_pickups() -> void:
	for pickup in active_pickups.duplicate():
		if pickup == null:
			active_pickups.erase(pickup)
			continue
		if player.global_position.distance_to(pickup.global_position) <= PICKUP_COLLECT_RADIUS:
			collect_health_pickup(pickup)

func update_weapon_pickups() -> void:
	for pickup in active_weapon_pickups.duplicate():
		if pickup == null:
			active_weapon_pickups.erase(pickup)
			continue
		if player.global_position.distance_to(pickup.global_position) <= WEAPON_PICKUP_COLLECT_RADIUS:
			collect_weapon_pickup(pickup)

func collect_health_pickup(pickup: Node2D) -> void:
	player.health = mini(player.max_health, player.health + HEALTH_PICKUP_AMOUNT)
	active_pickups.erase(pickup)
	pickup.queue_free()
	feedback_label.text = "+HP"
	feedback_timer = 0.8

func collect_weapon_pickup(pickup: Node2D) -> void:
	var weapon_type := str(pickup.get_meta("weapon_type"))
	player.equip_weapon(weapon_type)
	active_weapon_pickups.erase(pickup)
	pickup.queue_free()
	feedback_label.text = "Weapon: %s" % String(StickmanFighter.WEAPON_STATS[weapon_type]["display_name"])
	feedback_timer = 0.9

func clear_pickups() -> void:
	for pickup in active_pickups:
		if pickup != null:
			pickup.queue_free()
	active_pickups.clear()

func clear_weapon_pickups() -> void:
	for pickup in active_weapon_pickups:
		if pickup != null:
			pickup.queue_free()
	active_weapon_pickups.clear()

func clear_enemies() -> void:
	for child in enemy_container.get_children():
		child.queue_free()
	active_enemies.clear()
	boss_enemy_ref = null

func update_enemy_ai(delta: float) -> void:
	for enemy in active_enemies:
		if enemy == null:
			continue
		var ai := enemy.get_node_or_null("EnemyAI")
		if ai is StickmanEnemyAI:
			ai.update_ai(delta)

func update_enemy_attack_slot() -> void:
	attack_slot_enemy = null
	var best_distance := INF
	for enemy in active_enemies:
		if enemy == null or not enemy.is_alive():
			continue
		var distance := absf(enemy.global_position.x - player.global_position.x)
		if distance < best_distance:
			best_distance = distance
			attack_slot_enemy = enemy
	for enemy in active_enemies:
		if enemy == null:
			continue
		var ai := enemy.get_node_or_null("EnemyAI")
		if ai is StickmanEnemyAI:
			ai.set_attack_slot(enemy == attack_slot_enemy)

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
	stamina_bar.max_value = StickmanFighter.PLAYER_MAX_STAMINA
	stamina_bar.value = player.stamina
	rage_bar.max_value = PLAYER_MAX_RAGE
	rage_bar.value = player_rage
	weapon_label.text = "Weapon: Fists" if player.equipped_weapon == "" else "Weapon: %s %d" % [String(StickmanFighter.WEAPON_STATS[player.equipped_weapon]["display_name"]), player.weapon_durability]
	update_boss_health_hud()
	if state == GameState.VICTORY:
		progress_label.text = "Stage clear"
	elif state == GameState.DEFEAT:
		progress_label.text = "Try again"
	else:
		progress_label.text = "Lives %d  Wave %d / %d  KOs %d" % [player_lives, min(current_wave_index + 1, WAVES.size()), WAVES.size(), defeated_count]

func update_boss_health_hud() -> void:
	var boss_visible := boss_enemy_ref != null and boss_enemy_ref.is_alive()
	boss_label.visible = boss_visible
	boss_health_bar.visible = boss_visible
	if not boss_visible:
		return
	boss_health_bar.max_value = boss_enemy_ref.max_health
	boss_health_bar.value = boss_enemy_ref.health

func handle_player_life_lost() -> void:
	player_lives -= 1
	if player_lives <= 0:
		finish_game(false)
		return
	revive_player()

func revive_player() -> void:
	player.setup_fighter(true, 120, 360.0, 1.0)
	player.global_position = Vector2(clampf(player.global_position.x, explore_left + 80.0, explore_right - 120.0), PLAYER_START.y)
	player.velocity = Vector2.ZERO
	feedback_label.text = "Lives %d" % player_lives
	feedback_timer = 1.0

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

func apply_screen_shake(strength: float, duration: float) -> void:
	shake_strength = maxf(shake_strength, strength)
	shake_timer = maxf(shake_timer, duration)

func update_screen_shake(delta: float) -> void:
	if shake_timer > 0.0:
		shake_timer = maxf(0.0, shake_timer - delta)
		camera.offset = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))
		if shake_timer <= 0.0:
			shake_strength = 0.0
			camera.offset = Vector2.ZERO
	else:
		camera.offset = Vector2.ZERO

func spawn_hit_spark(world_position: Vector2) -> void:
	var spark := Node2D.new()
	spark.name = "HitSpark"
	spark.global_position = world_position
	spark.z_index = 30
	add_child(spark)
	for index in range(6):
		var ray := Line2D.new()
		ray.points = PackedVector2Array([Vector2.ZERO, Vector2(18.0, 0.0).rotated(float(index) * TAU / 6.0)])
		ray.width = 4.0
		ray.default_color = Color(1.0, 0.86, 0.22, 1.0)
		spark.add_child(ray)
	spark.queue_redraw()
	var tween := create_tween()
	tween.tween_property(spark, "scale", Vector2(1.8, 1.8), HIT_SPARK_LIFETIME)
	tween.parallel().tween_property(spark, "modulate:a", 0.0, HIT_SPARK_LIFETIME)
	tween.tween_callback(spark.queue_free)

func spawn_damage_number(amount: int, world_position: Vector2) -> void:
	var label := Label.new()
	label.name = "DamageNumber"
	label.text = "-%d" % amount
	label.global_position = world_position + Vector2(-14.0, -96.0)
	label.z_index = 40
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.34, 1.0))
	add_child(label)
	var tween := create_tween()
	tween.tween_property(label, "global_position", label.global_position + Vector2(0.0, -42.0), DAMAGE_NUMBER_LIFETIME)
	tween.parallel().tween_property(label, "modulate:a", 0.0, DAMAGE_NUMBER_LIFETIME)
	tween.tween_callback(label.queue_free)
