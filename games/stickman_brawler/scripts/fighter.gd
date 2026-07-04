extends CharacterBody2D
class_name StickmanFighter

const StickmanPoseAnimator = preload("res://games/stickman_brawler/scripts/pose_animator.gd")

signal damaged(amount: int)
signal died(fighter: StickmanFighter)
signal attack_started(attack_name: String)
signal attack_finished(attack_name: String)

const GRAVITY := 1650.0
const JUMP_SPEED := -620.0
const FLOOR_Y := 500.0
const FRICTION := 0.82
const HIT_STUN_DURATION := 0.28
const INVULNERABLE_DURATION := 0.65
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
var attack_damage := 0
var attack_range := 0.0
var attack_knockback := Vector2.ZERO
var current_attack_name := ""
var current_pose_key := "idle"
var dead := false

func _ready() -> void:
	health = max_health
	play_animation("idle")

func _physics_process(delta: float) -> void:
	if dead:
		velocity.x *= FRICTION
		move_and_slide()
		return
	update_timers(delta)
	update_motion(delta)
	update_animation()
	update_visible_pose()
	move_and_slide()
	global_position.y = minf(global_position.y, FLOOR_Y)

func setup_fighter(is_player_controlled: bool, max_health_value: int, move_speed_value: float, damage_multiplier_value: float) -> void:
	is_player = is_player_controlled
	max_health = max_health_value
	health = max_health
	move_speed = move_speed_value
	damage_multiplier = damage_multiplier_value
	dead = false
	hit_stun_timer = 0.0
	invulnerable_timer = 0.0
	attack_timer = 0.0
	attack_active_timer = 0.0
	current_attack_name = ""
	current_pose_key = "idle"
	play_animation("idle")

func request_move(direction: float) -> void:
	move_direction = clampf(direction, -1.0, 1.0)
	if absf(move_direction) > 0.01:
		facing = signf(move_direction)
		scale.x = absf(scale.x) * facing

func request_jump() -> void:
	if can_accept_input() and is_on_floorish():
		velocity.y = JUMP_SPEED
		play_animation("jump")

func request_light_attack() -> void:
	if not can_accept_input():
		return
	start_attack("attack_light", 14, 76.0, 0.32, 0.16, Vector2(220.0 * facing, -40.0))

func request_heavy_attack() -> void:
	if not can_accept_input():
		return
	if not is_on_floorish():
		start_attack("attack_air", 18, 72.0, 0.34, 0.18, Vector2(170.0 * facing, 120.0))
		return
	start_attack("attack_heavy", 24, 92.0, 0.48, 0.2, Vector2(360.0 * facing, -55.0))

func receive_hit(amount: int, knockback: Vector2) -> void:
	if dead or invulnerable_timer > 0.0:
		return
	var final_amount := maxi(1, amount)
	health = maxi(0, health - final_amount)
	velocity = knockback
	hit_stun_timer = HIT_STUN_DURATION
	invulnerable_timer = INVULNERABLE_DURATION
	attack_timer = 0.0
	attack_active_timer = 0.0
	current_attack_name = ""
	damaged.emit(final_amount)
	if health <= 0:
		dead = true
		play_animation("death")
		died.emit(self)
	else:
		play_animation("hurt")

func is_alive() -> bool:
	return not dead and health > 0

func can_accept_input() -> bool:
	return is_alive() and hit_stun_timer <= 0.0 and attack_timer <= 0.0

func set_facing_from_target(target_x: float) -> void:
	if target_x < global_position.x:
		facing = -1.0
	elif target_x > global_position.x:
		facing = 1.0
	scale.x = absf(scale.x) * facing

func apply_attack_to(target: StickmanFighter) -> void:
	if not attack_is_active() or attack_has_landed or not target.is_alive():
		return
	var hit_center := global_position + Vector2(attack_origin.x * facing, attack_origin.y)
	var target_center := target.global_position + Vector2(0.0, -36.0)
	if hit_center.distance_to(target_center) <= attack_range + target.body_radius:
		attack_has_landed = true
		target.receive_hit(roundi(float(attack_damage) * damage_multiplier), attack_knockback)

func attack_is_active() -> bool:
	return attack_active_timer > 0.0 and current_attack_name != ""

func start_attack(attack_name: String, damage_value: int, range_value: float, duration: float, active_duration: float, knockback: Vector2) -> void:
	current_attack_name = attack_name
	attack_damage = damage_value
	attack_range = range_value
	attack_timer = duration
	attack_active_timer = active_duration
	attack_knockback = knockback
	attack_has_landed = false
	play_animation(attack_name)
	attack_started.emit(attack_name)

func update_timers(delta: float) -> void:
	hit_stun_timer = maxf(0.0, hit_stun_timer - delta)
	invulnerable_timer = maxf(0.0, invulnerable_timer - delta)
	if attack_timer > 0.0:
		attack_timer = maxf(0.0, attack_timer - delta)
		attack_active_timer = maxf(0.0, attack_active_timer - delta)
		if attack_timer <= 0.0:
			var finished_attack := current_attack_name
			current_attack_name = ""
			attack_finished.emit(finished_attack)
	else:
		attack_active_timer = 0.0

func update_motion(delta: float) -> void:
	if not is_on_floorish():
		velocity.y += GRAVITY * delta
	elif velocity.y > 0.0:
		velocity.y = 0.0
	if hit_stun_timer > 0.0 or attack_timer > 0.0:
		velocity.x *= FRICTION
	else:
		velocity.x = move_direction * move_speed
	move_direction = 0.0

func update_animation() -> void:
	if dead or hit_stun_timer > 0.0 or attack_timer > 0.0:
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

func update_visible_pose() -> void:
	if pose_animator != null:
		pose_animator.set_pose(current_pose_key, facing, velocity, attack_timer)
