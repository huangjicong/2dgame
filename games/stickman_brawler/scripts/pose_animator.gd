extends Node2D
class_name StickmanPoseAnimator

@export var line_color := Color(0.03, 0.03, 0.035, 1.0)

var head: Line2D
var body: Line2D
var pose_clock := 0.0

func _ready() -> void:
	head = get_parent().get_node_or_null("Head")
	body = get_parent().get_node_or_null("BodyLines")
	apply_idle_pose()

func set_pose(pose_name: String, facing: float, velocity: Vector2, attack_time_left: float) -> void:
	pose_clock += get_process_delta_time()
	if head == null or body == null:
		return
	head.default_color = line_color
	body.default_color = line_color
	var speed_factor := clampf(absf(velocity.x) / 360.0, 0.0, 1.0)
	match pose_name:
		"run":
			apply_run_pose(pose_clock * (7.5 + speed_factor * 3.0))
		"jump":
			apply_jump_pose(velocity.y)
		"attack_light":
			apply_light_attack_pose(clampf(1.0 - attack_time_left / 0.32, 0.0, 1.0))
		"attack_heavy":
			apply_heavy_attack_pose(clampf(1.0 - attack_time_left / 0.48, 0.0, 1.0))
		"attack_air":
			apply_air_attack_pose(clampf(1.0 - attack_time_left / 0.34, 0.0, 1.0))
		"hurt":
			apply_hurt_pose()
		"death":
			apply_death_pose()
		_:
			apply_idle_pose()

func apply_idle_pose() -> void:
	set_body([
		Vector2(0, -66), Vector2(0, -28),
		Vector2(0, -54), Vector2(-24, -40),
		Vector2(0, -54), Vector2(24, -40),
		Vector2(0, -28), Vector2(-18, 0),
		Vector2(0, -28), Vector2(20, 0),
	])
	head.position = Vector2(0, -76)
	head.rotation = 0.0

func apply_run_pose(time: float) -> void:
	var swing := sin(time)
	var back_swing := -swing
	set_body([
		Vector2(0, -66), Vector2(0, -28),
		Vector2(0, -54), Vector2(-20 - swing * 10.0, -42 + back_swing * 5.0),
		Vector2(0, -54), Vector2(24 + swing * 10.0, -44 + swing * 4.0),
		Vector2(0, -28), Vector2(-16 - swing * 18.0, 0),
		Vector2(0, -28), Vector2(20 + swing * 18.0, -2),
	])
	head.position = Vector2(0, -77 + absf(swing) * 2.0)
	head.rotation = swing * 0.05

func apply_jump_pose(vertical_speed: float) -> void:
	var lift := clampf(-vertical_speed / 620.0, -0.4, 1.0)
	set_body([
		Vector2(0, -66), Vector2(0, -30),
		Vector2(0, -54), Vector2(-25, -34 - lift * 12.0),
		Vector2(0, -54), Vector2(28, -36 - lift * 10.0),
		Vector2(0, -30), Vector2(-14, -4),
		Vector2(0, -30), Vector2(26, -8),
	])
	head.position = Vector2(0, -78)
	head.rotation = -0.08

func apply_light_attack_pose(progress: float) -> void:
	var reach := sin(progress * PI)
	set_body([
		Vector2(0, -66), Vector2(0, -28),
		Vector2(0, -54), Vector2(-20, -42),
		Vector2(0, -54), Vector2(32 + reach * 42.0, -48),
		Vector2(0, -28), Vector2(-18, 0),
		Vector2(0, -28), Vector2(24, -2),
	])
	head.position = Vector2(3.0 * reach, -76)
	head.rotation = -0.08 * reach

func apply_heavy_attack_pose(progress: float) -> void:
	var windup := sin(progress * PI)
	set_body([
		Vector2(0, -66), Vector2(5 * windup, -28),
		Vector2(0, -54), Vector2(-18 - windup * 22.0, -60),
		Vector2(0, -54), Vector2(38 + windup * 54.0, -34),
		Vector2(5 * windup, -28), Vector2(-20, 0),
		Vector2(5 * windup, -28), Vector2(28, -6),
	])
	head.position = Vector2(5 * windup, -76)
	head.rotation = -0.16 * windup

func apply_air_attack_pose(progress: float) -> void:
	var slash := sin(progress * PI)
	set_body([
		Vector2(0, -66), Vector2(0, -30),
		Vector2(0, -54), Vector2(-26, -64 + slash * 8.0),
		Vector2(0, -54), Vector2(36 + slash * 38.0, -32),
		Vector2(0, -30), Vector2(-24, -8),
		Vector2(0, -30), Vector2(28, -14),
	])
	head.position = Vector2(4 * slash, -78)
	head.rotation = -0.22 * slash

func apply_hurt_pose() -> void:
	set_body([
		Vector2(0, -66), Vector2(-8, -28),
		Vector2(0, -54), Vector2(-30, -50),
		Vector2(0, -54), Vector2(14, -64),
		Vector2(-8, -28), Vector2(-26, 0),
		Vector2(-8, -28), Vector2(12, -2),
	])
	head.position = Vector2(-10, -76)
	head.rotation = 0.18

func apply_death_pose() -> void:
	set_body([
		Vector2(-34, -18), Vector2(30, -18),
		Vector2(-18, -18), Vector2(-42, -34),
		Vector2(8, -18), Vector2(42, -34),
		Vector2(-8, -18), Vector2(-42, 0),
		Vector2(18, -18), Vector2(44, 0),
	])
	head.position = Vector2(-44, -20)
	head.rotation = PI * 0.5

func set_body(points: Array[Vector2]) -> void:
	body.points = PackedVector2Array(points)
