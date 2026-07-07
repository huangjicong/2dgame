## A character's move table: move_id -> MoveData.
##
## This is the Godot equivalent of KOF's CHActionTableDirectory -> ACTRoleTable
## lookup: given a (character, action) pair, resolve the base address of that
## action's Mov bytecode. Here we resolve a String move_id to a MoveData
## Resource. The hero build_* helpers below construct a minimal but complete
## skeleton so the engine has something to drive.
class_name CharacterData
extends Resource

@export var display_name: String = ""
@export var moves: Dictionary = {}  # move_id (String) -> MoveData


func get_move(move_id: String) -> MoveData:
	if moves.has(move_id):
		return moves[move_id]
	return null


func get_move_ids() -> Array:
	return moves.keys()


# Build the hero character: locomotion + normals + specials + super + reactions.
# Frame counts and hitboxes are intentionally minimal -- they exist so the
# interpreter and hit system have real data to chew on; tuning happens later.
static func build_hero() -> CharacterData:
	var data := CharacterData.new()
	data.display_name = "Hero"
	data.moves = {
		"idle": _make_idle(),
		"walk_forward": _make_walk_forward(),
		"walk_backward": _make_walk_backward(),
		"jump": _make_jump(),
		"crouch": _make_crouch(),
		"stand_lp": _make_stand_lp(),
		"stand_hp": _make_stand_hp(),
		"stand_lk": _make_stand_lk(),
		"stand_hk": _make_stand_hk(),
		"crouch_lp": _make_crouch_lp(),
		"crouch_hp": _make_crouch_hp(),
		"crouch_lk": _make_crouch_lk(),
		"crouch_hk": _make_crouch_hk(),
		"jump_lk": _make_jump_lk(),
		"jump_hp": _make_jump_hp(),
		"jump_hk": _make_jump_hk(),
		"dash_forward": _make_dash_forward(),
		"back_dash": _make_back_dash(),
		"hadouken": _make_hadouken(),
		"shoryuken": _make_shoryuken(),
		"hadouken_super": _make_hadouken_super(),
		"hit_stun": _make_hit_stun(),
		"knockdown": _make_knockdown(),
	}
	return data


static func _make_idle() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Idle"
	move.kind = MoveData.MoveKind.NORMAL
	move.loop = true
	move.frames = [FrameData.make(4)]
	return move


static func _make_walk_forward() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Walk Forward"
	move.kind = MoveData.MoveKind.NORMAL
	move.loop = true
	# A 6-frame walk cycle with forward push each tick.
	var frames: Array[FrameData] = []
	for i in 6:
		frames.append(FrameData.make(3))
	move.frames = frames
	return move


static func _make_jump() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Jump"
	move.kind = MoveData.MoveKind.NORMAL
	move.loop = false
	# Startup impulse + air hang + landing recovery.
	move.frames = [
		FrameData.make(2, [], Vector2(0.0, 0.0)),
		FrameData.make(10, [], Vector2(0.0, 0.0)),
		FrameData.make(3, [], Vector2(0.0, 0.0)),
	]
	return move


static func _make_crouch() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Crouch"
	move.kind = MoveData.MoveKind.NORMAL
	move.loop = true
	move.frames = [FrameData.make(4)]
	return move


static func _make_stand_lp() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Standing Light Punch"
	move.kind = MoveData.MoveKind.NORMAL
	move.button = "P"
	move.damage = 5
	move.knockback = Vector2(180.0, -40.0)
	move.attack_level = MoveData.AttackLevel.HIGH
	# Startup (no hitbox) -> active (attack box) -> recovery (cancellable).
	var attack_box := HitBox.make(
		HitBox.BoxType.ATTACK,
		Rect2(20.0, -56.0, 42.0, 20.0),
	)
	move.frames = [
		FrameData.make(2),                                                       # startup
		FrameData.make(3, [attack_box], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL | FrameData.CANCEL_SPECIAL),
		FrameData.make(4, [], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL),    # recovery
	]
	return move


static func _make_hit_stun() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Hit Stun"
	move.kind = MoveData.MoveKind.NORMAL
	move.loop = false
	move.frames = [FrameData.make(18)]
	return move


static func _make_walk_backward() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Walk Backward"
	move.kind = MoveData.MoveKind.NORMAL
	move.loop = true
	var frames: Array[FrameData] = []
	for i in 6:
		# Negative-x delta walks against facing (i.e. backward).
		frames.append(FrameData.make(3))
	move.frames = frames
	return move


static func _make_stand_hp() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Standing Heavy Punch"
	move.kind = MoveData.MoveKind.NORMAL
	move.button = "HP"
	move.damage = 10
	move.knockback = Vector2(260.0, -70.0)
	move.attack_level = MoveData.AttackLevel.HIGH
	var attack_box := HitBox.make(
		HitBox.BoxType.ATTACK,
		Rect2(24.0, -66.0, 58.0, 28.0),
	)
	move.frames = [
		FrameData.make(6),
		FrameData.make(6, [attack_box], Vector2(2.0, 0.0), -1, EffectSpawner.EffectId.HIT_SPARK, FrameData.CANCEL_SPECIAL),
		FrameData.make(12, [], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL),
	]
	return move


static func _make_crouch_lp() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Crouching Light Punch"
	move.kind = MoveData.MoveKind.NORMAL
	move.button = "P"
	move.damage = 4
	move.knockback = Vector2(120.0, -20.0)
	move.attack_level = MoveData.AttackLevel.MID
	var attack_box := HitBox.make(
		HitBox.BoxType.ATTACK,
		Rect2(18.0, -42.0, 38.0, 18.0),
	)
	move.frames = [
		FrameData.make(2),
		FrameData.make(3, [attack_box], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL | FrameData.CANCEL_SPECIAL),
		FrameData.make(4, [], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL),
	]
	return move


static func _make_crouch_hp() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Crouching Heavy Punch"
	move.kind = MoveData.MoveKind.NORMAL
	move.button = "HP"
	move.damage = 8
	move.knockback = Vector2(220.0, -60.0)
	move.attack_level = MoveData.AttackLevel.MID
	var attack_box := HitBox.make(
		HitBox.BoxType.ATTACK,
		Rect2(18.0, -48.0, 62.0, 24.0),
	)
	move.frames = [
		FrameData.make(6),
		FrameData.make(6, [attack_box], Vector2(1.4, 0.0), -1, EffectSpawner.EffectId.HIT_SPARK, FrameData.CANCEL_SPECIAL),
		FrameData.make(12, [], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL),
	]
	return move


static func _make_stand_lk() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Standing Light Kick"
	move.kind = MoveData.MoveKind.NORMAL
	move.button = "K"
	move.damage = 5
	move.knockback = Vector2(150.0, -35.0)
	move.attack_level = MoveData.AttackLevel.MID
	var attack_box := HitBox.make(
		HitBox.BoxType.ATTACK,
		Rect2(20.0, -38.0, 50.0, 18.0),
	)
	move.frames = [
		FrameData.make(3),
		FrameData.make(4, [attack_box], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL | FrameData.CANCEL_SPECIAL),
		FrameData.make(5, [], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL),
	]
	return move


static func _make_stand_hk() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Standing Heavy Kick"
	move.kind = MoveData.MoveKind.NORMAL
	move.button = "HK"
	move.damage = 11
	move.knockback = Vector2(300.0, -90.0)
	move.attack_level = MoveData.AttackLevel.HIGH
	var attack_box := HitBox.make(
		HitBox.BoxType.ATTACK,
		Rect2(24.0, -72.0, 72.0, 28.0),
	)
	move.frames = [
		FrameData.make(7),
		FrameData.make(7, [attack_box], Vector2(1.5, 0.0), -1, EffectSpawner.EffectId.HIT_SPARK, FrameData.CANCEL_SUPER),
		FrameData.make(16, [], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL),
	]
	return move


static func _make_crouch_lk() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Crouching Light Kick"
	move.kind = MoveData.MoveKind.NORMAL
	move.button = "K"
	move.damage = 4
	move.knockback = Vector2(115.0, -20.0)
	move.attack_level = MoveData.AttackLevel.LOW
	var attack_box := HitBox.make(
		HitBox.BoxType.ATTACK,
		Rect2(16.0, -22.0, 46.0, 16.0),
	)
	move.frames = [
		FrameData.make(2),
		FrameData.make(3, [attack_box], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL | FrameData.CANCEL_SPECIAL),
		FrameData.make(5, [], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL),
	]
	return move


static func _make_crouch_hk() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Crouching Heavy Kick"
	move.kind = MoveData.MoveKind.NORMAL
	move.button = "HK"
	move.damage = 9
	move.knockback = Vector2(210.0, -180.0)
	move.attack_level = MoveData.AttackLevel.LOW
	var attack_box := HitBox.make(
		HitBox.BoxType.ATTACK,
		Rect2(16.0, -26.0, 78.0, 20.0),
	)
	move.frames = [
		FrameData.make(7),
		FrameData.make(7, [attack_box], Vector2(1.5, 0.0), -1, EffectSpawner.EffectId.HIT_SPARK, FrameData.CANCEL_SUPER),
		FrameData.make(16, [], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL),
	]
	return move


static func _make_jump_hp() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Jumping Heavy Punch"
	move.kind = MoveData.MoveKind.NORMAL
	move.button = "HP"
	move.damage = 11
	move.knockback = Vector2(230.0, -150.0)
	move.attack_level = MoveData.AttackLevel.AIR
	var attack_box := HitBox.make(
		HitBox.BoxType.ATTACK,
		Rect2(18.0, -74.0, 58.0, 36.0),
	)
	move.frames = [
		FrameData.make(4),
		FrameData.make(8, [attack_box], Vector2(1.5, 1.0), -1, EffectSpawner.EffectId.HIT_SPARK, FrameData.CANCEL_SUPER),
		FrameData.make(5),
	]
	return move


static func _make_jump_lk() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Jumping Light Kick"
	move.kind = MoveData.MoveKind.NORMAL
	move.button = "K"
	move.damage = 6
	move.knockback = Vector2(160.0, -110.0)
	move.attack_level = MoveData.AttackLevel.AIR
	var attack_box := HitBox.make(
		HitBox.BoxType.ATTACK,
		Rect2(18.0, -52.0, 48.0, 24.0),
	)
	move.frames = [
		FrameData.make(3),
		FrameData.make(7, [attack_box], Vector2(1.0, 1.0), -1, EffectSpawner.EffectId.HIT_SPARK, FrameData.CANCEL_SUPER),
		FrameData.make(4),
	]
	return move


static func _make_jump_hk() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Jumping Heavy Kick"
	move.kind = MoveData.MoveKind.NORMAL
	move.button = "HK"
	move.damage = 12
	move.knockback = Vector2(260.0, -170.0)
	move.attack_level = MoveData.AttackLevel.AIR
	var attack_box := HitBox.make(
		HitBox.BoxType.ATTACK,
		Rect2(20.0, -64.0, 72.0, 30.0),
	)
	move.frames = [
		FrameData.make(5),
		FrameData.make(8, [attack_box], Vector2(1.6, 1.0), -1, EffectSpawner.EffectId.HIT_SPARK, FrameData.CANCEL_SUPER),
		FrameData.make(5),
	]
	return move


static func _make_dash_forward() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Forward Dash"
	move.kind = MoveData.MoveKind.NORMAL
	move.frames = [
		FrameData.make(3, [], Vector2(11.0, 0.0)),
		FrameData.make(4, [], Vector2(9.0, 0.0)),
		FrameData.make(5, [], Vector2(4.0, 0.0)),
	]
	return move


static func _make_back_dash() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Back Dash"
	move.kind = MoveData.MoveKind.NORMAL
	move.frames = [
		FrameData.make(3, [], Vector2(-10.0, -3.0)),
		FrameData.make(4, [], Vector2(-8.0, 0.0)),
		FrameData.make(5, [], Vector2(-3.0, 2.0)),
	]
	return move


static func _make_hadouken() -> MoveData:
	# Quarter-circle forward + P. A projectile-style burst punch.
	var move := MoveData.new()
	move.display_name = "Hadouken"
	move.kind = MoveData.MoveKind.SPECIAL
	move.motion = [2, 3, 6]
	move.button = "P"
	move.damage = 12
	move.knockback = Vector2(360.0, -80.0)
	move.attack_level = MoveData.AttackLevel.MID
	var attack_box := HitBox.make(
		HitBox.BoxType.ATTACK,
		Rect2(24.0, -60.0, 60.0, 26.0),
	)
	# Specials are cancellable from normals, and can themselves cancel into super.
	move.frames = [
		FrameData.make(4, [], Vector2.ZERO, -1, -1, FrameData.CANCEL_SPECIAL),
		FrameData.make(6, [attack_box], Vector2.ZERO, -1, EffectSpawner.EffectId.HIT_SPARK, FrameData.CANCEL_SUPER),
		FrameData.make(8, [], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL),
	]
	return move


static func _make_shoryuken() -> MoveData:
	# Dragon punch: forward, down, down-forward + P. Invincible-ish rising upper.
	var move := MoveData.new()
	move.display_name = "Shoryuken"
	move.kind = MoveData.MoveKind.SPECIAL
	move.motion = [6, 2, 3]
	move.button = "P"
	move.damage = 16
	move.knockback = Vector2(280.0, -360.0)
	move.attack_level = MoveData.AttackLevel.HIGH
	var attack_box := HitBox.make(
		HitBox.BoxType.ATTACK,
		Rect2(18.0, -90.0, 40.0, 40.0),
	)
	move.frames = [
		FrameData.make(3, [], Vector2(0.0, -10.0)),
		FrameData.make(5, [attack_box], Vector2(0.0, -8.0), -1, EffectSpawner.EffectId.HIT_SPARK, FrameData.CANCEL_SUPER),
		FrameData.make(10, [], Vector2(0.0, 4.0), -1, -1, FrameData.CANCEL_SPECIAL),
	]
	return move


static func _make_hadouken_super() -> MoveData:
	# Half-circle back -> forward + P. Costs 1 power stock, big damage.
	var move := MoveData.new()
	move.display_name = "Hadouken Super"
	move.kind = MoveData.MoveKind.SUPER
	move.motion = [4, 1, 2, 3, 6]
	move.button = "P"
	move.damage = 38
	move.knockback = Vector2(720.0, -200.0)
	move.attack_level = MoveData.AttackLevel.MID
	move.power_cost = 1
	var big_attack := HitBox.make(
		HitBox.BoxType.ATTACK,
		Rect2(20.0, -70.0, 96.0, 50.0),
	)
	move.frames = [
		FrameData.make(6, [], Vector2.ZERO, -1, EffectSpawner.EffectId.POWER_MAX),
		FrameData.make(4, [], Vector2.ZERO, -1, EffectSpawner.EffectId.SCREEN_SHAKE),
		FrameData.make(10, [big_attack], Vector2.ZERO, -1, EffectSpawner.EffectId.HIT_SPARK, FrameData.CANCEL_SUPER),
		FrameData.make(14, [], Vector2.ZERO, -1, -1, FrameData.CANCEL_SUPER),
	]
	return move


static func _make_knockdown() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Knockdown"
	move.kind = MoveData.MoveKind.NORMAL
	move.loop = false
	move.frames = [FrameData.make(60)]
	return move
