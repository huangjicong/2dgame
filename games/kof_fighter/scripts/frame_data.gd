## A single frame record, mirroring the layout of a KOF Mov entry.
##
## In kof97react each 6-byte Mov record is:
##   byte 0 = SpanTime      -> span_ticks
##   byte 1 = HitSpecial    -> (folded into hitboxes active flags)
##   word 2 = graph index   -> (rendered by the animator, not stored here)
##   byte 4 = HitBoxFlag    -> hitboxes (which of up to 4 boxes are active)
##   byte 5 = RecoveryFlags -> cancel_flags
## Control opcodes FB/FC/FA become velocity_delta / sound_id / spawn_effect.
class_name FrameData
extends Resource

# Cancel bitfield (KOF RecoveryFlags). Read when a new input would interrupt the
# current move to decide whether the cancel is legal.
const CANCEL_NORMAL := 1
const CANCEL_SPECIAL := 2
const CANCEL_SUPER := 4

@export var span_ticks: int = 1
@export var hitboxes: Array[HitBox] = []
@export var velocity_delta: Vector2 = Vector2.ZERO
@export var sound_id: int = -1
@export var spawn_effect: int = -1
@export var cancel_flags: int = 0


static func make(
		span_ticks: int,
		hitboxes: Array[HitBox] = [],
		velocity_delta: Vector2 = Vector2.ZERO,
		sound_id: int = -1,
		spawn_effect: int = -1,
		cancel_flags: int = 0,
) -> FrameData:
	var frame := FrameData.new()
	frame.span_ticks = span_ticks
	frame.hitboxes = hitboxes
	frame.velocity_delta = velocity_delta
	frame.sound_id = sound_id
	frame.spawn_effect = spawn_effect
	frame.cancel_flags = cancel_flags
	return frame


func has_attack_box() -> bool:
	for box in hitboxes:
		if box.active and box.box_type == HitBox.BoxType.ATTACK:
			return true
	return false


func allows_cancel_to(query_kind: int) -> bool:
	# A super cancel can always interrupt; specials need the SPECIAL bit; normals
	# need the NORMAL bit. Mirrors KOF's per-frame recovery-flag checks.
	if cancel_flags & CANCEL_SUPER != 0:
		return true
	match query_kind:
		MoveData.MoveKind.SPECIAL:
			return cancel_flags & CANCEL_SPECIAL != 0
		MoveData.MoveKind.NORMAL:
			return cancel_flags & CANCEL_NORMAL != 0
		MoveData.MoveKind.SUPER:
			return cancel_flags & CANCEL_SUPER != 0
	return false
