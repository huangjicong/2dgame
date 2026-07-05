## Procedural stick-figure animator for KOF fighters.
##
## MVP uses vector-drawn skeletons (no sprite sheets). The architecture mirrors
## the stickman_brawler pose_animator: the body is a single Line2D chain of
## limb endpoints, the head is a separate Line2D. set_pose() is called each
## tick with the current move_id and progress so the pose matches the active
## MoveData frame. A set_sprite_pack() seam is documented for later swap to
## OpenGameArt CC0 sprites without touching the fighter.
class_name KofPoseAnimator
extends Node2D

const SKELETON_COLOR := Color(0.05, 0.05, 0.06, 1.0)
const ACCENT_COLOR := Color(0.95, 0.78, 0.28, 1.0)

var body: Line2D
var head: Line2D
var aura: Line2D
var pose_clock := 0.0


func _ready() -> void:
	_build_skeleton()
	apply_idle_pose()


# Sprite-swap seam: a future task implements this to load a CC0 sprite pack and
# hide the procedural skeleton, leaving the fighter untouched.
func set_sprite_pack(_pack_path: String) -> void:
	pass


func set_pose(move_id: String, facing: int, velocity: Vector2, attack_progress: float) -> void:
	pose_clock += get_process_delta_time()
	match move_id:
		"walk_forward":
			apply_walk_pose(pose_clock * 9.0)
		"walk_backward":
			apply_walk_pose(pose_clock * 9.0)
		"jump":
			apply_jump_pose(velocity.y)
		"stand_lp", "stand_hp", "stand_lk", "stand_hk":
			apply_attack_pose(attack_progress)
		"crouch":
			apply_crouch_pose()
		"hit_stun", "knockdown":
			apply_hit_pose()
		_:
			apply_idle_pose()
	# Facing flips the whole skeleton horizontally via the parent scale.
	if get_parent() != null:
		get_parent().scale.x = absf(get_parent().scale.x) * signf(float(facing))


# --- Poses -----------------------------------------------------------------

func apply_idle_pose() -> void:
	set_body([
		Vector2(0, -70), Vector2(0, -30),
		Vector2(0, -58), Vector2(-22, -42),
		Vector2(0, -58), Vector2(24, -40),
		Vector2(0, -30), Vector2(-16, 0),
		Vector2(0, -30), Vector2(20, 0),
	])
	head.position = Vector2(0, -82)
	head.rotation = 0.0


func apply_walk_pose(time: float) -> void:
	var swing := sin(time)
	set_body([
		Vector2(0, -70), Vector2(0, -30),
		Vector2(0, -58), Vector2(-22 - swing * 8.0, -42),
		Vector2(0, -58), Vector2(24 + swing * 8.0, -44),
		Vector2(0, -30), Vector2(-16 - swing * 16.0, -2),
		Vector2(0, -30), Vector2(20 + swing * 16.0, 0),
	])
	head.position = Vector2(0, -82 + absf(swing) * 2.0)
	head.rotation = swing * 0.06


func apply_jump_pose(vertical_speed: float) -> void:
	var lift := clampf(-vertical_speed / 480.0, -0.4, 1.0)
	set_body([
		Vector2(0, -70), Vector2(0, -32),
		Vector2(0, -58), Vector2(-24, -36 - lift * 12.0),
		Vector2(0, -58), Vector2(26, -38 - lift * 10.0),
		Vector2(0, -32), Vector2(-12, -6),
		Vector2(0, -32), Vector2(22, -8),
	])
	head.position = Vector2(0, -82)
	head.rotation = -0.08


func apply_attack_pose(progress: float) -> void:
	var reach := sin(progress * PI)
	set_body([
		Vector2(0, -70), Vector2(0, -30),
		Vector2(0, -58), Vector2(-20, -44),
		Vector2(0, -58), Vector2(30 + reach * 46.0, -50),
		Vector2(0, -30), Vector2(-16, 0),
		Vector2(0, -30), Vector2(22, -2),
	])
	head.position = Vector2(3.0 * reach, -82)
	head.rotation = -0.08 * reach


func apply_crouch_pose() -> void:
	set_body([
		Vector2(0, -50), Vector2(0, -22),
		Vector2(0, -42), Vector2(-18, -34),
		Vector2(0, -42), Vector2(20, -34),
		Vector2(0, -22), Vector2(-20, 0),
		Vector2(0, -22), Vector2(22, 0),
	])
	head.position = Vector2(0, -60)
	head.rotation = 0.0


func apply_hit_pose() -> void:
	set_body([
		Vector2(0, -70), Vector2(-10, -30),
		Vector2(-10, -58), Vector2(-30, -50),
		Vector2(-10, -58), Vector2(12, -64),
		Vector2(-10, -30), Vector2(-26, 0),
		Vector2(-10, -30), Vector2(12, -2),
	])
	head.position = Vector2(-12, -82)
	head.rotation = 0.2


# --- Skeleton construction --------------------------------------------------

func _build_skeleton() -> void:
	body = Line2D.new()
	body.name = "SkeletonBody"
	body.width = 5.0
	body.default_color = SKELETON_COLOR
	body.z_index = 5
	add_child(body)

	head = Line2D.new()
	head.name = "SkeletonHead"
	head.width = 7.0
	head.default_color = SKELETON_COLOR
	head.z_index = 6
	# Draw the head as a small closed loop (circle approximation).
	head.closed = true
	head.points = PackedVector2Array([
		Vector2(-7, 0), Vector2(-5, -6), Vector2(0, -8),
		Vector2(5, -6), Vector2(7, 0), Vector2(5, 4), Vector2(0, 6), Vector2(-5, 4),
	])
	add_child(head)

	aura = Line2D.new()
	aura.name = "Aura"
	aura.width = 3.0
	aura.default_color = ACCENT_COLOR
	aura.z_index = 4
	aura.visible = false
	add_child(aura)


func set_body(points: Array[Vector2]) -> void:
	body.points = PackedVector2Array(points)


func set_aura_visible(visible_flag: bool) -> void:
	aura.visible = visible_flag
