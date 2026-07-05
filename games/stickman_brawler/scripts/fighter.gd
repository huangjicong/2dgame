extends CharacterBody2D
class_name StickmanFighter

const StickmanPoseAnimator = preload("res://games/stickman_brawler/scripts/pose_animator.gd")

signal damaged(amount: int)
signal died(fighter: StickmanFighter)
signal knocked_down(fighter: StickmanFighter)
signal attack_started(attack_name: String, range_value: float, attack_origin_value: Vector2, facing_value: float)
signal attack_finished(attack_name: String)

const GRAVITY := 1650.0
const JUMP_SPEED := -620.0
const FLOOR_Y := 500.0
const FLOOR_STAGE_LEFT := 64.0
const FLOOR_STAGE_RIGHT := 2300.0
const FRICTION := 0.82
const HIT_STUN_DURATION := 0.28
const INVULNERABLE_DURATION := 0.65
const KNOCKDOWN_RECOVERY_DURATION := 1.15
const LAUNCH_GRAVITY_SCALE := 0.86
const WALL_BOUNCE_DAMPING := 0.58
const WALL_BOUNCE_MIN_SPEED := 160.0
const AIRBORNE_GROUND_ATTACK_HIT_MARGIN := 95.0
const PLAYER_MAX_JUMPS := 2
const ENEMY_MAX_JUMPS := 1
const PLAYER_MAX_STAMINA := 100.0
const DASH_STAMINA_COST := 34.0
const STAMINA_REGEN_RATE := 42.0
const DASH_SPEED := 760.0
const DASH_DURATION := 0.18
const DASH_INVULNERABLE_DURATION := 0.26
const WEAPON_STATS := {
	"staff": {
		"display_name": "Staff",
		"durability": 9,
		"light_damage": 16,
		"light_range": 122.0,
		"light_duration": 0.34,
		"light_active": 0.18,
		"light_knockback": Vector2(520.0, -90.0),
		"light_knockdown": 0.24,
		"light_targets": 3,
		"heavy_damage": 25,
		"heavy_range": 144.0,
		"heavy_duration": 0.52,
		"heavy_active": 0.22,
		"heavy_knockback": Vector2(720.0, -135.0),
		"heavy_knockdown": 0.62,
		"heavy_targets": 3,
		"air_damage": 19,
		"air_range": 110.0,
		"air_duration": 0.36,
		"air_active": 0.18,
		"air_knockback": Vector2(560.0, 120.0),
		"air_knockdown": 0.42,
		"air_targets": 2,
	},
	"dagger": {
		"display_name": "Dagger",
		"durability": 14,
		"light_damage": 12,
		"light_range": 66.0,
		"light_duration": 0.22,
		"light_active": 0.13,
		"light_knockback": Vector2(260.0, -45.0),
		"light_knockdown": 0.08,
		"light_targets": 2,
		"heavy_damage": 20,
		"heavy_range": 76.0,
		"heavy_duration": 0.34,
		"heavy_active": 0.16,
		"heavy_knockback": Vector2(420.0, -70.0),
		"heavy_knockdown": 0.22,
		"heavy_targets": 2,
		"air_damage": 16,
		"air_range": 70.0,
		"air_duration": 0.26,
		"air_active": 0.14,
		"air_knockback": Vector2(360.0, 80.0),
		"air_knockdown": 0.18,
		"air_targets": 2,
	},
	"hammer": {
		"display_name": "Hammer",
		"durability": 6,
		"light_damage": 22,
		"light_range": 88.0,
		"light_duration": 0.44,
		"light_active": 0.18,
		"light_knockback": Vector2(680.0, -145.0),
		"light_knockdown": 0.58,
		"light_targets": 2,
		"heavy_damage": 36,
		"heavy_range": 106.0,
		"heavy_duration": 0.66,
		"heavy_active": 0.24,
		"heavy_knockback": Vector2(920.0, -240.0),
		"heavy_knockdown": 0.86,
		"heavy_targets": 3,
		"air_damage": 28,
		"air_range": 92.0,
		"air_duration": 0.5,
		"air_active": 0.2,
		"air_knockback": Vector2(760.0, 180.0),
		"air_knockdown": 0.72,
		"air_targets": 2,
	},
}
const ANIMATIONS := {
	"idle": "idle",
	"run": "run",
	"jump": "jump",
	"attack_light": "attack_light",
	"attack_heavy": "attack_heavy",
	"attack_air": "attack_air",
	"hurt": "hurt",
	"death": "death",
}
const SPRITE_FRAME_DIR := "res://games/stickman_brawler/assets/fighter/"
const SPRITE_ANIMATION_FRAMES := {
	"idle": ["fighter_Idle_0001.png", "fighter_Idle_0002.png", "fighter_Idle_0003.png", "fighter_Idle_0004.png", "fighter_Idle_0005.png", "fighter_Idle_0006.png", "fighter_Idle_0007.png", "fighter_Idle_0008.png"],
	"run": ["fighter_run_0017.png", "fighter_run_0018.png", "fighter_run_0019.png", "fighter_run_0020.png", "fighter_run_0021.png", "fighter_run_0022.png", "fighter_run_0023.png", "fighter_run_0024.png"],
	"jump": ["fighter_jump_0043.png", "fighter_jump_0044.png", "fighter_jump_0045.png", "fighter_jump_0046.png", "fighter_jump_0047.png"],
	"attack_light": ["fighter_combo_0064.png", "fighter_combo_0065.png", "fighter_combo_0066.png", "fighter_combo_0067.png", "fighter_combo_0068.png", "fighter_combo_0069.png", "fighter_combo_0070.png", "fighter_combo_0071.png", "fighter_combo_0072.png"],
	"attack_heavy": ["fighter_combo_0073.png", "fighter_combo_0074.png", "fighter_combo_0075.png", "fighter_combo_0076.png", "fighter_combo_0077.png", "fighter_combo_0078.png", "fighter_combo_0079.png", "fighter_combo_0080.png", "fighter_combo_0081.png", "fighter_combo_0082.png"],
	"attack_air": ["fighter_air_attack_0062.png", "fighter_air_attack_0063.png"],
	"hurt": ["fighter_hit_0048.png", "fighter_hit_0049.png", "fighter_hit_0050.png", "fighter_hit_0051.png"],
	"death": ["fighter_death_0052.png", "fighter_death_0053.png", "fighter_death_0054.png", "fighter_death_0055.png", "fighter_death_0056.png", "fighter_death_0057.png", "fighter_death_0058.png", "fighter_death_0059.png", "fighter_death_0060.png", "fighter_death_0061.png"],
}

@export var is_player := false
@export var max_health := 100
@export var move_speed := 330.0
@export var damage_multiplier := 1.0
@export var body_radius := 28.0
@export var attack_origin := Vector2(34.0, -34.0)

@onready var sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var pose_animator: StickmanPoseAnimator = get_node_or_null("PoseAnimator")
@onready var health := max_health

var facing := 1.0
var move_direction := 0.0
var hit_stun_timer := 0.0
var invulnerable_timer := 0.0
var attack_timer := 0.0
var attack_active_timer := 0.0
var attack_has_landed := false
var attack_max_targets := 1
var attack_hit_targets: Array[StickmanFighter] = []
var attack_damage := 0
var attack_range := 0.0
var attack_knockback := Vector2.ZERO
var knockdown_chance := 0.0
var knockdown_timer := 0.0
var knockdown_recovery_velocity := Vector2.ZERO
var launched := false
var launch_velocity := Vector2.ZERO
var current_attack_name := ""
var current_pose_key := "idle"
var last_input_direction := 1.0
var jumps_remaining := PLAYER_MAX_JUMPS
var was_floorish := true
var stamina := PLAYER_MAX_STAMINA
var dash_timer := 0.0
var equipped_weapon := ""
var weapon_durability := 0
var weapon_visual: Node2D
var dead := false

func _ready() -> void:
	health = max_health
	load_sprite_pack()
	play_animation("idle")

func _physics_process(delta: float) -> void:
	if dead:
		velocity.x *= FRICTION
		move_and_slide()
		return
	update_timers(delta)
	update_weapon_swing()
	if launched:
		update_launch(delta)
		move_and_slide()
		global_position.y = minf(global_position.y, FLOOR_Y)
		update_landing_state()
		return
	if is_knocked_down():
		velocity = velocity.lerp(knockdown_recovery_velocity, 0.08)
		move_and_slide()
		global_position.y = minf(global_position.y, FLOOR_Y)
		return
	update_motion(delta)
	update_animation()
	update_visible_pose()
	move_and_slide()
	global_position.y = minf(global_position.y, FLOOR_Y)
	update_landing_state()

func setup_fighter(is_player_controlled: bool, max_health_value: int, move_speed_value: float, damage_multiplier_value: float) -> void:
	is_player = is_player_controlled
	max_health = max_health_value
	health = max_health
	move_speed = move_speed_value
	damage_multiplier = damage_multiplier_value
	dead = false
	hit_stun_timer = 0.0
	invulnerable_timer = 0.0
	dash_timer = 0.0
	stamina = PLAYER_MAX_STAMINA
	clear_weapon()
	attack_timer = 0.0
	attack_active_timer = 0.0
	attack_max_targets = 1
	attack_hit_targets.clear()
	knockdown_chance = 0.0
	knockdown_timer = 0.0
	knockdown_recovery_velocity = Vector2.ZERO
	launched = false
	launch_velocity = Vector2.ZERO
	current_attack_name = ""
	current_pose_key = "idle"
	last_input_direction = 1.0
	jumps_remaining = max_jump_count()
	was_floorish = is_on_floorish()
	play_animation("idle")

func request_move(direction: float) -> void:
	move_direction = clampf(direction, -1.0, 1.0)
	if absf(move_direction) > 0.01:
		last_input_direction = signf(move_direction)
		facing = last_input_direction
		apply_facing()

func request_jump() -> void:
	if is_on_floorish() and was_floorish:
		jumps_remaining = max_jump_count()
	if can_accept_input() and jumps_remaining > 0:
		velocity.y = JUMP_SPEED
		jumps_remaining -= 1
		was_floorish = false
		play_animation("jump")

func request_light_attack() -> void:
	if not can_accept_input():
		return
	face_attack_direction()
	var knockback: Vector2 = get_weapon_attack_stat("light_knockback", Vector2(360.0, -70.0))
	knockback.x = absf(knockback.x) * facing
	start_attack("attack_light", int(get_weapon_attack_stat("light_damage", 14)), float(get_weapon_attack_stat("light_range", 76.0)), float(get_weapon_attack_stat("light_duration", 0.32)), float(get_weapon_attack_stat("light_active", 0.16)), knockback, float(get_weapon_attack_stat("light_knockdown", 0.18)), int(get_weapon_attack_stat("light_targets", 2)))

func request_heavy_attack() -> void:
	if not can_accept_input():
		return
	face_attack_direction()
	if not is_on_floorish():
		var air_knockback: Vector2 = get_weapon_attack_stat("air_knockback", Vector2(440.0, 130.0))
		air_knockback.x = absf(air_knockback.x) * facing
		start_attack("attack_air", int(get_weapon_attack_stat("air_damage", 18)), float(get_weapon_attack_stat("air_range", 72.0)), float(get_weapon_attack_stat("air_duration", 0.34)), float(get_weapon_attack_stat("air_active", 0.18)), air_knockback, float(get_weapon_attack_stat("air_knockdown", 0.34)), int(get_weapon_attack_stat("air_targets", 2)))
		return
	var heavy_knockback: Vector2 = get_weapon_attack_stat("heavy_knockback", Vector2(620.0, -115.0))
	heavy_knockback.x = absf(heavy_knockback.x) * facing
	start_attack("attack_heavy", int(get_weapon_attack_stat("heavy_damage", 24)), float(get_weapon_attack_stat("heavy_range", 92.0)), float(get_weapon_attack_stat("heavy_duration", 0.48)), float(get_weapon_attack_stat("heavy_active", 0.2)), heavy_knockback, float(get_weapon_attack_stat("heavy_knockdown", 0.55)), int(get_weapon_attack_stat("heavy_targets", 3)))

func request_attack_turn(direction: float) -> void:
	if absf(direction) <= 0.01:
		return
	if not attack_can_turn():
		return
	facing = signf(direction)
	last_input_direction = facing
	attack_knockback.x = absf(attack_knockback.x) * facing
	apply_facing()

func request_dash(direction: float) -> void:
	if not is_player or not can_start_dash():
		return
	var dash_direction := direction
	if absf(dash_direction) <= 0.01:
		dash_direction = last_input_direction if absf(last_input_direction) > 0.01 else facing
	dash_direction = signf(dash_direction)
	facing = dash_direction
	last_input_direction = facing
	stamina -= DASH_STAMINA_COST
	dash_timer = DASH_DURATION
	invulnerable_timer = maxf(invulnerable_timer, DASH_INVULNERABLE_DURATION)
	velocity.x = dash_direction * DASH_SPEED
	apply_facing()
	play_animation("run")

func receive_hit(amount: int, knockback: Vector2, knockdown_probability: float = 0.0) -> void:
	if dead or invulnerable_timer > 0.0 or launched or is_knocked_down():
		return
	var final_amount := maxi(1, amount)
	health = maxi(0, health - final_amount)
	velocity = knockback
	invulnerable_timer = INVULNERABLE_DURATION
	if is_player:
		hit_stun_timer = 0.0
	else:
		hit_stun_timer = HIT_STUN_DURATION
		attack_timer = 0.0
		attack_active_timer = 0.0
		current_attack_name = ""
	damaged.emit(final_amount)
	if health <= 0:
		dead = true
		knockdown_timer = 0.0
		play_animation("death")
		died.emit(self)
	elif health > 0 and randf() < knockdown_probability:
		enter_launch(knockback)
	else:
		play_animation("hurt")

func is_alive() -> bool:
	return not dead and health > 0

func can_accept_input() -> bool:
	return is_alive() and not is_knocked_down() and hit_stun_timer <= 0.0 and attack_timer <= 0.0

func can_start_dash() -> bool:
	return is_alive() and not is_knocked_down() and attack_timer <= 0.0 and dash_timer <= 0.0 and stamina >= DASH_STAMINA_COST

func set_facing_from_target(target_x: float) -> void:
	if target_x < global_position.x:
		facing = -1.0
	elif target_x > global_position.x:
		facing = 1.0
	last_input_direction = facing
	apply_facing()

func apply_attack_to(target: StickmanFighter) -> void:
	if not attack_is_active() or not target.is_alive():
		return
	if attack_hit_targets.has(target) or attack_hit_targets.size() >= attack_max_targets:
		return
	if not is_player and target.is_player and current_attack_name != "attack_air" and not can_ground_attack_hit_target(target):
		return
	var hit_center := global_position + Vector2(attack_origin.x * facing, attack_origin.y)
	var target_center := target.global_position + Vector2(0.0, -36.0)
	if hit_center.distance_to(target_center) <= attack_range + target.body_radius:
		attack_has_landed = true
		attack_hit_targets.append(target)
		target.receive_hit(roundi(float(attack_damage) * damage_multiplier), attack_knockback, knockdown_chance)
		spend_weapon_durability()

func can_ground_attack_hit_target(target: StickmanFighter) -> bool:
	if target.is_on_floorish():
		return true
	if target.velocity.y < 0.0:
		return false
	return target.global_position.y >= FLOOR_Y - AIRBORNE_GROUND_ATTACK_HIT_MARGIN

func attack_is_active() -> bool:
	return attack_active_timer > 0.0 and current_attack_name != ""

func attack_can_turn() -> bool:
	return attack_timer > 0.0 and not attack_has_landed

func start_attack(attack_name: String, damage_value: int, range_value: float, duration: float, active_duration: float, knockback: Vector2, knockdown_probability: float, max_targets: int) -> void:
	current_attack_name = attack_name
	attack_damage = damage_value
	attack_range = range_value
	attack_timer = duration
	attack_active_timer = active_duration
	attack_knockback = knockback
	knockdown_chance = knockdown_probability
	attack_max_targets = max_targets
	attack_has_landed = false
	attack_hit_targets.clear()
	play_animation(attack_name)
	attack_started.emit(attack_name, attack_range, attack_origin, facing)

func equip_weapon(weapon_type: String) -> void:
	if not WEAPON_STATS.has(weapon_type):
		return
	equipped_weapon = weapon_type
	weapon_durability = int(WEAPON_STATS[weapon_type]["durability"])
	update_weapon_visual()

func clear_weapon() -> void:
	equipped_weapon = ""
	weapon_durability = 0
	update_weapon_visual()

func get_weapon_attack_stat(stat_name: String, fallback: Variant) -> Variant:
	if equipped_weapon == "" or not WEAPON_STATS.has(equipped_weapon):
		return fallback
	return WEAPON_STATS[equipped_weapon].get(stat_name, fallback)

func spend_weapon_durability() -> void:
	if equipped_weapon == "":
		return
	weapon_durability -= 1
	if weapon_durability <= 0:
		clear_weapon()

func update_weapon_swing() -> void:
	if weapon_visual == null:
		return
	if equipped_weapon == "" or attack_timer <= 0.0:
		weapon_visual.rotation = 0.0
		return
	var swing_progress := 1.0 - clampf(attack_timer / 0.5, 0.0, 1.0)
	weapon_visual.rotation = lerpf(-0.85, 0.7, swing_progress)

func update_weapon_visual() -> void:
	if weapon_visual != null:
		weapon_visual.queue_free()
		weapon_visual = null
	if equipped_weapon == "":
		return
	weapon_visual = Node2D.new()
	weapon_visual.name = "HeldWeapon"
	weapon_visual.position = Vector2(26.0, -42.0)
	weapon_visual.z_index = 12
	add_child(weapon_visual)
	add_held_weapon_shape(equipped_weapon)

func add_held_weapon_shape(weapon_type: String) -> void:
	if weapon_visual == null:
		return
	var line := Line2D.new()
	line.name = "HeldWeaponShape"
	line.width = 7.0
	line.default_color = Color(0.95, 0.78, 0.28, 1.0)
	match weapon_type:
		"dagger":
			line.points = PackedVector2Array([Vector2(-10.0, 8.0), Vector2(22.0, -18.0)])
			line.width = 5.0
			line.default_color = Color(0.78, 0.9, 1.0, 1.0)
		"hammer":
			line.points = PackedVector2Array([Vector2(-14.0, 18.0), Vector2(18.0, -16.0), Vector2(34.0, -24.0), Vector2(22.0, -36.0)])
			line.width = 9.0
			line.default_color = Color(0.62, 0.52, 0.42, 1.0)
		_:
			line.points = PackedVector2Array([Vector2(-20.0, 16.0), Vector2(38.0, -24.0)])
	weapon_visual.add_child(line)

func update_timers(delta: float) -> void:
	hit_stun_timer = maxf(0.0, hit_stun_timer - delta)
	invulnerable_timer = maxf(0.0, invulnerable_timer - delta)
	if dash_timer > 0.0:
		dash_timer = maxf(0.0, dash_timer - delta)
	update_stamina(delta)
	if knockdown_timer > 0.0:
		knockdown_timer = maxf(0.0, knockdown_timer - delta)
		if knockdown_timer <= 0.0 and is_alive():
			recover_from_knockdown()
	if attack_timer > 0.0:
		attack_timer = maxf(0.0, attack_timer - delta)
		attack_active_timer = maxf(0.0, attack_active_timer - delta)
		if attack_timer <= 0.0:
			var finished_attack := current_attack_name
			current_attack_name = ""
			knockdown_chance = 0.0
			attack_hit_targets.clear()
			attack_finished.emit(finished_attack)
	else:
		attack_active_timer = 0.0

func update_motion(delta: float) -> void:
	if not is_on_floorish():
		velocity.y += GRAVITY * delta
	elif velocity.y > 0.0:
		velocity.y = 0.0
	if dash_timer > 0.0:
		velocity.x = facing * DASH_SPEED
	elif hit_stun_timer > 0.0 or attack_timer > 0.0:
		velocity.x *= FRICTION
	else:
		velocity.x = move_direction * move_speed
	move_direction = 0.0

func update_stamina(delta: float) -> void:
	if not is_player or dash_timer > 0.0:
		return
	stamina = minf(PLAYER_MAX_STAMINA, stamina + STAMINA_REGEN_RATE * delta)

func update_animation() -> void:
	if dead or is_knocked_down() or hit_stun_timer > 0.0 or attack_timer > 0.0:
		return
	if not is_on_floorish():
		play_animation("jump")
	elif absf(velocity.x) > 5.0:
		play_animation("run")
	else:
		play_animation("idle")

func play_animation(animation_key: String) -> void:
	current_pose_key = animation_key
	if pose_animator != null:
		pose_animator.set_pose(animation_key, facing, velocity, attack_timer)
	if sprite == null:
		return
	var animation_name: String = ANIMATIONS.get(animation_key, "idle")
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(animation_name):
		if sprite.animation != animation_name:
			sprite.play(animation_name)
	elif sprite.sprite_frames != null and sprite.sprite_frames.has_animation("idle"):
		push_warning("Missing stickman animation: %s" % animation_name)
		sprite.play("idle")

func is_on_floorish() -> bool:
	return is_on_floor() or global_position.y >= FLOOR_Y - 0.5

func max_jump_count() -> int:
	return PLAYER_MAX_JUMPS if is_player else ENEMY_MAX_JUMPS

func update_landing_state() -> void:
	var now_floorish := is_on_floorish()
	if now_floorish and not was_floorish:
		jumps_remaining = max_jump_count()
	was_floorish = now_floorish

func update_visible_pose() -> void:
	if pose_animator != null:
		pose_animator.set_pose(current_pose_key, facing, velocity, attack_timer)
	update_weapon_swing()

func enter_knockdown(knockback: Vector2) -> void:
	launched = false
	launch_velocity = Vector2.ZERO
	knockdown_timer = KNOCKDOWN_RECOVERY_DURATION
	knockdown_recovery_velocity = Vector2(knockback.x * 0.25, 0.0)
	velocity = Vector2(knockback.x, 0.0)
	invulnerable_timer = maxf(invulnerable_timer, KNOCKDOWN_RECOVERY_DURATION)
	hit_stun_timer = KNOCKDOWN_RECOVERY_DURATION
	attack_timer = 0.0
	attack_active_timer = 0.0
	current_attack_name = ""
	play_animation("death")
	knocked_down.emit(self)

func enter_launch(knockback: Vector2) -> void:
	launched = true
	launch_velocity = Vector2(knockback.x, minf(knockback.y, -420.0))
	velocity = launch_velocity
	invulnerable_timer = maxf(invulnerable_timer, KNOCKDOWN_RECOVERY_DURATION)
	hit_stun_timer = KNOCKDOWN_RECOVERY_DURATION
	attack_timer = 0.0
	attack_active_timer = 0.0
	current_attack_name = ""
	play_animation("death")

func update_launch(delta: float) -> void:
	launch_velocity.y += GRAVITY * LAUNCH_GRAVITY_SCALE * delta
	velocity = launch_velocity
	apply_wall_bounce()
	if is_on_floorish() and launch_velocity.y >= 0.0:
		enter_knockdown(Vector2(launch_velocity.x, 0.0))

func apply_wall_bounce() -> void:
	if global_position.x <= FLOOR_STAGE_LEFT or global_position.x >= FLOOR_STAGE_RIGHT:
		global_position.x = clampf(global_position.x, FLOOR_STAGE_LEFT, FLOOR_STAGE_RIGHT)
		launch_velocity.x = -launch_velocity.x * WALL_BOUNCE_DAMPING
		if absf(launch_velocity.x) < WALL_BOUNCE_MIN_SPEED:
			launch_velocity.x = 0.0

func recover_from_knockdown() -> void:
	knockdown_timer = 0.0
	hit_stun_timer = 0.0
	invulnerable_timer = maxf(invulnerable_timer, 0.35)
	velocity = Vector2.ZERO
	play_animation("idle")

func is_knocked_down() -> bool:
	return knockdown_timer > 0.0 and is_alive()

func face_attack_direction() -> void:
	if absf(last_input_direction) > 0.01:
		facing = signf(last_input_direction)
	apply_facing()

func apply_facing() -> void:
	scale.x = absf(scale.x) * facing

func load_sprite_pack() -> void:
	if sprite == null:
		return
	var frames := SpriteFrames.new()
	build_animation(frames, "idle", SPRITE_ANIMATION_FRAMES["idle"], 9.0, true)
	build_animation(frames, "run", SPRITE_ANIMATION_FRAMES["run"], 14.0, true)
	build_animation(frames, "jump", SPRITE_ANIMATION_FRAMES["jump"], 10.0, false)
	build_animation(frames, "attack_light", SPRITE_ANIMATION_FRAMES["attack_light"], 18.0, false)
	build_animation(frames, "attack_heavy", SPRITE_ANIMATION_FRAMES["attack_heavy"], 15.0, false)
	build_animation(frames, "attack_air", SPRITE_ANIMATION_FRAMES["attack_air"], 10.0, false)
	build_animation(frames, "hurt", SPRITE_ANIMATION_FRAMES["hurt"], 12.0, false)
	build_animation(frames, "death", SPRITE_ANIMATION_FRAMES["death"], 10.0, false)
	if frames.has_animation("idle") and frames.get_frame_count("idle") > 0:
		sprite.sprite_frames = frames
		sprite.visible = true
		sprite.centered = true
		sprite.position = Vector2(0.0, -54.0)
		sprite.scale = Vector2(0.36, 0.36)
		if pose_animator != null:
			pose_animator.visible = false
		var head := get_node_or_null("Head")
		if head != null:
			head.visible = false
		var body := get_node_or_null("BodyLines")
		if body != null:
			body.visible = false

func build_animation(frames: SpriteFrames, animation_name: String, frame_names: Array, speed: float, loops: bool) -> void:
	if frames.has_animation(animation_name):
		frames.clear(animation_name)
	else:
		frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, speed)
	frames.set_animation_loop(animation_name, loops)
	for frame_name in frame_names:
		var image := Image.load_from_file(ProjectSettings.globalize_path(SPRITE_FRAME_DIR + frame_name))
		if image != null and not image.is_empty():
			var texture := ImageTexture.create_from_image(image)
			frames.add_frame(animation_name, texture)
