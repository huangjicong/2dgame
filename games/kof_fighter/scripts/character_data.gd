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


# Build the hero character: idle / walk / jump / crouch / light punch / hit stun.
# Frame counts and hitboxes are intentionally minimal -- they exist so the
# interpreter and hit system have real data to chew on; tuning happens later.
static func build_hero() -> CharacterData:
	var data := CharacterData.new()
	data.display_name = "Hero"
	data.moves = {
		"idle": _make_idle(),
		"walk_forward": _make_walk_forward(),
		"jump": _make_jump(),
		"crouch": _make_crouch(),
		"stand_lp": _make_stand_lp(),
		"hit_stun": _make_hit_stun(),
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
		frames.append(FrameData.make(3, [], Vector2(3.0, 0.0)))
	move.frames = frames
	return move


static func _make_jump() -> MoveData:
	var move := MoveData.new()
	move.display_name = "Jump"
	move.kind = MoveData.MoveKind.NORMAL
	move.loop = false
	# Startup impulse + air hang + landing recovery.
	move.frames = [
		FrameData.make(2, [], Vector2(0.0, -14.0)),
		FrameData.make(8, [], Vector2(2.0, 0.0)),
		FrameData.make(3, [], Vector2(0.0, 6.0)),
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
