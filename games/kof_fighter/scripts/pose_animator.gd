## Procedural stick-figure animator for KOF fighters.
##
## Uses OpenGameArt fighter sprites when assigned, with the vector skeleton kept
## as a fallback. set_pose() is called each tick with the current move_id and
## progress so the pose matches the active MoveData frame.
class_name KofPoseAnimator
extends Node2D

const SPRITE_ANIMATION_FRAMES := {
	"idle": [
		"fighter_Idle_0001.png", "fighter_Idle_0002.png", "fighter_Idle_0003.png", "fighter_Idle_0004.png",
		"fighter_Idle_0005.png", "fighter_Idle_0006.png", "fighter_Idle_0007.png", "fighter_Idle_0008.png",
	],
	"walk": [
		"fighter_walk_0009.png", "fighter_walk_0010.png", "fighter_walk_0011.png", "fighter_walk_0012.png",
		"fighter_walk_0013.png", "fighter_walk_0014.png", "fighter_walk_0015.png", "fighter_walk_0016.png",
	],
	"dash": [
		"fighter_run_0017.png", "fighter_run_0018.png", "fighter_run_0019.png", "fighter_run_0020.png",
		"fighter_run_0021.png", "fighter_run_0022.png", "fighter_run_0023.png", "fighter_run_0024.png",
	],
	"crouch": ["fighter_slide_0025.png", "fighter_slide_0026.png", "fighter_slide_0027.png"],
	"jump": [
		"fighter_jump_0043.png", "fighter_jump_0044.png", "fighter_jump_0045.png",
		"fighter_jump_0046.png", "fighter_jump_0047.png",
	],
	"attack_light": [
		"fighter_combo_0064.png", "fighter_combo_0065.png", "fighter_combo_0066.png",
		"fighter_combo_0067.png", "fighter_combo_0068.png",
	],
	"attack_heavy": [
		"fighter_combo_0072.png", "fighter_combo_0073.png", "fighter_combo_0074.png",
		"fighter_combo_0075.png", "fighter_combo_0076.png", "fighter_combo_0077.png",
	],
	"attack_air": ["fighter_air_attack_0062.png", "fighter_air_attack_0063.png"],
	"hurt": ["fighter_hit_0048.png", "fighter_hit_0049.png", "fighter_hit_0050.png", "fighter_hit_0051.png"],
	"death": [
		"fighter_death_0052.png", "fighter_death_0053.png", "fighter_death_0054.png",
		"fighter_death_0055.png", "fighter_death_0056.png",
	],
}

@export var skeleton_color := Color(0.05, 0.28, 0.95, 1.0)
@export var accent_color := Color(1.0, 0.88, 0.18, 1.0)
@export var sprite_texture: Texture2D
@export var sprite_frame_size := Vector2i(64, 64)
@export var sprite_frame_dir := ""
@export var sprite_scale := 0.65
@export var sprite_anchor := Vector2(0.0, -80.0)
@export var sprite_tint := Color(1.0, 1.0, 1.0, 1.0)

var body: Line2D
var head: Line2D
var aura: Line2D
var shadow: Line2D
var visual_root: Node2D
var sprite: Sprite2D
var sprite_frames: Dictionary = {}
var pose_clock := 0.0


func _ready() -> void:
	_build_skeleton()
	_build_shadow()
	_build_sprite()
	apply_idle_pose()


# Sprite-swap seam: a future task implements this to load a CC0 sprite pack and
# hide the procedural skeleton, leaving the fighter untouched.
func set_sprite_pack(pack_path: String) -> void:
	var loaded := load(pack_path)
	if loaded is Texture2D:
		sprite_texture = loaded
		if sprite == null:
			_build_sprite()
		else:
			_apply_sprite_texture()


func set_pose(move_id: String, facing: int, velocity: Vector2, attack_progress: float) -> void:
	pose_clock += get_process_delta_time()
	sync_attack_visual_mode(move_id)
	apply_sprite_pose(move_id, velocity, attack_progress)
	match move_id:
		"walk_forward":
			apply_walk_pose(pose_clock * 9.0)
		"walk_backward":
			apply_walk_pose(pose_clock * 9.0)
		"jump":
			apply_jump_pose(velocity.y)
		"stand_lp", "crouch_lp":
			apply_attack_pose(attack_progress)
		"stand_lk", "crouch_lk", "jump_lk":
			apply_light_kick_pose(attack_progress)
		"stand_hp", "crouch_hp", "jump_hp":
			apply_heavy_attack_pose(attack_progress)
		"stand_hk", "jump_hk":
			apply_heavy_kick_pose(attack_progress)
		"crouch_hk":
			apply_sweep_pose(attack_progress)
		"dash_forward", "back_dash":
			apply_dash_pose(velocity.x)
		"hadouken_super":
			apply_super_pose(attack_progress)
		"crouch":
			apply_crouch_pose()
		"block_stand":
			apply_block_pose(false)
		"block_crouch":
			apply_block_pose(true)
		"knockdown":
			apply_knockdown_pose()
		"hit_stun":
			apply_hit_pose()
		_:
			apply_idle_pose()
	apply_visual_facing(facing)


# --- Poses -----------------------------------------------------------------

func apply_idle_pose() -> void:
	set_sprite_frame(10)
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
	set_sprite_frame(int(absf(swing) * 3.0) % 3)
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
	set_sprite_frame(6 if vertical_speed < 0.0 else 7)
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
	set_sprite_frame(22)
	set_body([
		Vector2(0, -70), Vector2(0, -30),
		Vector2(0, -58), Vector2(-20, -44),
		Vector2(0, -58), Vector2(30 + reach * 46.0, -50),
		Vector2(0, -30), Vector2(-16, 0),
		Vector2(0, -30), Vector2(22, -2),
	])
	head.position = Vector2(3.0 * reach, -82)
	head.rotation = -0.08 * reach


func apply_heavy_attack_pose(progress: float) -> void:
	var heavy_reach := sin(progress * PI)
	set_sprite_frame(22)
	set_body([
		Vector2(-8, -74), Vector2(8, -30),
		Vector2(-4, -60), Vector2(-42 - heavy_reach * 18.0, -66),
		Vector2(-4, -60), Vector2(46 + heavy_reach * 82.0, -56),
		Vector2(8, -30), Vector2(-26, 0),
		Vector2(8, -30), Vector2(34, -4),
	])
	head.position = Vector2(8.0 * heavy_reach, -84)
	head.rotation = -0.22 * heavy_reach


func apply_light_kick_pose(progress: float) -> void:
	var kick := sin(progress * PI)
	set_sprite_frame(15)
	set_body([
		Vector2(0, -68), Vector2(0, -30),
		Vector2(0, -56), Vector2(-20, -42),
		Vector2(0, -56), Vector2(20, -42),
		Vector2(0, -30), Vector2(-18, 0),
		Vector2(0, -30), Vector2(32 + kick * 36.0, -18),
	])
	head.position = Vector2(2.0 * kick, -80)
	head.rotation = -0.05 * kick


func apply_heavy_kick_pose(progress: float) -> void:
	var heavy_kick := sin(progress * PI)
	set_sprite_frame(15)
	set_body([
		Vector2(-8, -72), Vector2(-2, -30),
		Vector2(-8, -58), Vector2(-38, -52),
		Vector2(-8, -58), Vector2(30, -62),
		Vector2(-2, -30), Vector2(-34, 0),
		Vector2(-2, -30), Vector2(54 + heavy_kick * 92.0, -54),
	])
	head.position = Vector2(-6 + heavy_kick * 5.0, -82)
	head.rotation = -0.22 * heavy_kick


func apply_sweep_pose(progress: float) -> void:
	var sweep := sin(progress * PI)
	set_sprite_frame(8)
	set_body([
		Vector2(0, -48), Vector2(-2, -20),
		Vector2(0, -40), Vector2(-26, -34),
		Vector2(0, -40), Vector2(26, -32),
		Vector2(-2, -20), Vector2(-22, 0),
		Vector2(-2, -20), Vector2(34 + sweep * 56.0, -8),
	])
	head.position = Vector2(-4, -58)
	head.rotation = -0.08


func apply_dash_pose(horizontal_speed: float) -> void:
	var lean := clampf(horizontal_speed / 360.0, -1.0, 1.0)
	set_sprite_frame(3)
	set_body([
		Vector2(8 * lean, -70), Vector2(-8 * lean, -30),
		Vector2(4 * lean, -58), Vector2(-30, -44),
		Vector2(4 * lean, -58), Vector2(34, -46),
		Vector2(-8 * lean, -30), Vector2(-30, -2),
		Vector2(-8 * lean, -30), Vector2(28, 0),
	])
	head.position = Vector2(8 * lean, -82)
	head.rotation = -0.16 * lean


func apply_super_pose(progress: float) -> void:
	var charge := sin(progress * PI)
	set_sprite_frame(22)
	set_body([
		Vector2(0, -74), Vector2(0, -30),
		Vector2(0, -60), Vector2(-36, -62 - charge * 10.0),
		Vector2(0, -60), Vector2(38 + charge * 28.0, -62),
		Vector2(0, -30), Vector2(-24, 0),
		Vector2(0, -30), Vector2(28, 0),
	])
	head.position = Vector2(0, -86)
	head.rotation = -0.04


func apply_crouch_pose() -> void:
	set_sprite_frame(12)
	set_body([
		Vector2(0, -50), Vector2(0, -22),
		Vector2(0, -42), Vector2(-18, -34),
		Vector2(0, -42), Vector2(20, -34),
		Vector2(0, -22), Vector2(-20, 0),
		Vector2(0, -22), Vector2(22, 0),
	])
	head.position = Vector2(0, -60)
	head.rotation = 0.0


func apply_block_pose(crouching: bool) -> void:
	if crouching:
		set_sprite_frame(12)
		set_body([
			Vector2(-2, -50), Vector2(-4, -22),
			Vector2(-2, -42), Vector2(24, -52),
			Vector2(-2, -42), Vector2(22, -34),
			Vector2(-4, -22), Vector2(-24, 0),
			Vector2(-4, -22), Vector2(20, 0),
		])
		head.position = Vector2(-4, -60)
		head.rotation = 0.06
	else:
		set_sprite_frame(10)
		set_body([
			Vector2(-3, -70), Vector2(-4, -30),
			Vector2(-3, -58), Vector2(22, -70),
			Vector2(-3, -58), Vector2(26, -48),
			Vector2(-4, -30), Vector2(-22, 0),
			Vector2(-4, -30), Vector2(18, 0),
		])
		head.position = Vector2(-4, -82)
		head.rotation = 0.08


func apply_hit_pose() -> void:
	set_sprite_frame(8)
	set_body([
		Vector2(0, -70), Vector2(-10, -30),
		Vector2(-10, -58), Vector2(-30, -50),
		Vector2(-10, -58), Vector2(12, -64),
		Vector2(-10, -30), Vector2(-26, 0),
		Vector2(-10, -30), Vector2(12, -2),
	])
	head.position = Vector2(-12, -82)
	head.rotation = 0.2


func apply_knockdown_pose() -> void:
	set_sprite_frame(9)
	set_body([
		Vector2(-38, -10), Vector2(8, -8),
		Vector2(-22, -14), Vector2(-48, -18),
		Vector2(-22, -14), Vector2(22, -20),
		Vector2(8, -8), Vector2(34, -2),
		Vector2(8, -8), Vector2(-8, 0),
	])
	head.position = Vector2(-50, -18)
	head.rotation = 1.2


# --- Skeleton construction --------------------------------------------------

func _build_skeleton() -> void:
	visual_root = Node2D.new()
	visual_root.name = "VisualRoot"
	add_child(visual_root)

	body = Line2D.new()
	body.name = "SkeletonBody"
	body.width = 5.0
	body.default_color = skeleton_color
	body.z_index = 5
	visual_root.add_child(body)

	head = Line2D.new()
	head.name = "SkeletonHead"
	head.width = 7.0
	head.default_color = skeleton_color
	head.z_index = 6
	# Draw the head as a small closed loop (circle approximation).
	head.closed = true
	head.points = PackedVector2Array([
		Vector2(-7, 0), Vector2(-5, -6), Vector2(0, -8),
		Vector2(5, -6), Vector2(7, 0), Vector2(5, 4), Vector2(0, 6), Vector2(-5, 4),
	])
	visual_root.add_child(head)

	aura = Line2D.new()
	aura.name = "Aura"
	aura.width = 3.0
	aura.default_color = accent_color
	aura.z_index = 4
	aura.visible = false
	visual_root.add_child(aura)


func _build_shadow() -> void:
	shadow = Line2D.new()
	shadow.name = "FighterShadow"
	shadow.width = 8.0
	shadow.default_color = Color(0.0, 0.0, 0.0, 0.28)
	shadow.z_index = 1
	shadow.points = PackedVector2Array([
		Vector2(-26, 0), Vector2(26, 0),
	])
	add_child(shadow)


func _build_sprite() -> void:
	sprite = Sprite2D.new()
	sprite.name = "SpriteFighter"
	sprite.z_index = 7
	sprite.centered = true
	sprite.region_enabled = true
	sprite.scale = Vector2(sprite_scale, sprite_scale)
	sprite.position = sprite_anchor
	sprite.modulate = sprite_tint
	add_child(sprite)
	if not sprite_frame_dir.is_empty():
		load_sprite_pack()
	else:
		_apply_sprite_texture()


func _apply_sprite_texture() -> void:
	sprite.texture = sprite_texture
	if sprite_texture != null:
		sprite.texture = make_chroma_keyed_texture(sprite_texture)
		sprite.visible = true
		set_sprite_frame(10)
	else:
		sprite.visible = false
	body.visible = not sprite.visible
	head.visible = not sprite.visible


func load_sprite_pack() -> void:
	sprite_frames.clear()
	for animation_name in SPRITE_ANIMATION_FRAMES.keys():
		var textures: Array[Texture2D] = []
		for frame_name in SPRITE_ANIMATION_FRAMES[animation_name]:
			var image := Image.load_from_file(ProjectSettings.globalize_path(sprite_frame_dir + frame_name))
			if image == null:
				continue
			textures.append(ImageTexture.create_from_image(image))
		sprite_frames[animation_name] = textures
	sprite.region_enabled = false
	sprite.visible = not sprite_frames.is_empty()
	body.visible = not sprite.visible
	head.visible = not sprite.visible
	set_sprite_animation("idle", 0.0)


func make_chroma_keyed_texture(source: Texture2D) -> Texture2D:
	var image := source.get_image()
	image.convert(Image.FORMAT_RGBA8)
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var pixel := image.get_pixel(x, y)
			if pixel.r > 0.9 and pixel.g < 0.1 and pixel.b > 0.9:
				pixel.a = 0.0
				image.set_pixel(x, y, pixel)
	return ImageTexture.create_from_image(image)


func apply_sprite_pose(move_id: String, velocity: Vector2, attack_progress: float) -> void:
	if sprite == null or not sprite.visible:
		return
	if not sprite_frames.is_empty():
		match move_id:
			"walk_forward", "walk_backward":
				set_sprite_animation("walk", pose_clock * 10.0)
			"dash_forward", "back_dash":
				set_sprite_animation("dash", pose_clock * 14.0)
			"jump":
				set_sprite_animation("jump", 1.0 if velocity.y < 0.0 else 3.0)
			"stand_lp", "crouch_lp", "hadouken":
				set_sprite_animation("attack_light", attack_progress * 5.0)
			"stand_hp", "crouch_hp", "jump_hp", "stand_hk", "jump_hk", "hadouken_super":
				set_sprite_animation("attack_heavy", attack_progress * 6.0)
			"stand_lk", "crouch_lk", "jump_lk", "shoryuken":
				set_sprite_animation("attack_air", attack_progress * 2.0)
			"crouch_hk", "crouch", "block_crouch":
				set_sprite_animation("crouch", attack_progress * 3.0)
			"knockdown":
				set_sprite_animation("death", 3.0)
			"hit_stun":
				set_sprite_animation("hurt", pose_clock * 9.0)
			_:
				set_sprite_animation("idle", pose_clock * 8.0)
		return
	match move_id:
		"walk_forward", "walk_backward":
			set_sprite_frame(int(pose_clock * 10.0) % 6)
		"jump":
			set_sprite_frame(6 if velocity.y < 0.0 else 7)
		"stand_lp", "crouch_lp", "stand_hp", "crouch_hp", "jump_hp", "stand_hk", "jump_hk", "hadouken", "hadouken_super":
			set_sprite_frame(22 if attack_progress < 0.75 else 23)
		"stand_lk", "crouch_lk", "jump_lk", "shoryuken":
			set_sprite_frame(15)
		"crouch_hk":
			set_sprite_frame(8)
		"dash_forward", "back_dash":
			set_sprite_frame(3)
		"crouch", "block_crouch":
			set_sprite_frame(12)
		"knockdown":
			set_sprite_frame(9)
		"hit_stun":
			set_sprite_frame(8)
		_:
			set_sprite_frame(10)


func uses_vector_pose_for_attack(move_id: String) -> bool:
	return move_id in [
		"stand_lp", "crouch_lp", "stand_lk", "crouch_lk",
		"stand_hp", "crouch_hp", "jump_hp",
		"stand_hk", "jump_hk", "crouch_hk",
	]


func sync_attack_visual_mode(move_id: String) -> void:
	if sprite != null and not sprite_frames.is_empty():
		sprite.visible = not uses_vector_pose_for_attack(move_id)
		body.visible = uses_vector_pose_for_attack(move_id)
		head.visible = uses_vector_pose_for_attack(move_id)


func apply_visual_facing(facing: int) -> void:
	if visual_root != null:
		visual_root.scale.x = absf(visual_root.scale.x) * signf(float(facing))
	if sprite != null:
		sprite.flip_h = facing < 0


func set_sprite_animation(animation_name: String, frame_cursor: float) -> void:
	if not sprite_frames.has(animation_name):
		return
	var textures: Array = sprite_frames[animation_name]
	if textures.is_empty():
		return
	var frame_index := clampi(int(frame_cursor) % textures.size(), 0, textures.size() - 1)
	sprite.texture = textures[frame_index]


func set_sprite_frame(frame_index: int) -> void:
	if sprite == null or sprite.texture == null:
		return
	var columns: int = max(1, int(sprite.texture.get_width() / sprite_frame_size.x))
	var x: int = (frame_index % columns) * sprite_frame_size.x
	var y: int = int(frame_index / columns) * sprite_frame_size.y
	sprite.region_rect = Rect2(Vector2(x, y), Vector2(sprite_frame_size))


func set_body(points: Array[Vector2]) -> void:
	body.points = PackedVector2Array(points)


func set_aura_visible(visible_flag: bool) -> void:
	aura.visible = visible_flag
