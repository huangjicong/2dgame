## Generic tick-based move interpreter.
##
## Reproduces kof97react's GetNextMov (Action.s) algorithm:
##   1. If hitstop_ticks > 0, burn it down and return (KOF FreezeDelayTime).
##   2. Decrement span_remaining; if still > 0, stay on the current frame.
##   3. When span_remaining hits 0, advance to the next frame record.
##   4. On reaching the end: loop back to frame 0 (KOF opcode FF) or finish (FE).
##
## State = (current_move, current_frame_index). Changing the move via play()
## resets the cursor, span time and hitstop -- exactly like KOF writing a new
## ActCode and having GetNextMov detect PrevActCode != ActCode.
class_name MoveInterpreter
extends RefCounted

var _move: MoveData = null
var current_frame_index: int = 0
var span_remaining: int = 0
var hitstop_ticks: int = 0
var finished: bool = false


func play(move: MoveData) -> void:
	# Switching state = writing a new ActCode; the interpreter resets.
	_move = move
	current_frame_index = 0
	span_remaining = 0
	hitstop_ticks = 0
	finished = false
	if move == null or move.frames.is_empty():
		finished = true
		return
	_load_current_frame()


func advance_tick() -> void:
	if _move == null or finished:
		return
	# Step 1: hitstop gates frame advance (KOF FreezeDelayTime).
	if hitstop_ticks > 0:
		hitstop_ticks -= 1
		return
	# Step 2: hold the current frame for its span.
	if span_remaining > 0:
		span_remaining -= 1
		if span_remaining > 0:
			return
	# Step 3: advance to the next frame record.
	current_frame_index += 1
	if current_frame_index >= _move.frames.size():
		# Step 4: loop (KOF opcode FF) or finish (opcode FE).
		if _move.loop:
			current_frame_index = 0
		else:
			finished = true
			return
	_load_current_frame()


func get_current_frame() -> FrameData:
	if _move == null or finished or current_frame_index >= _move.frames.size():
		return null
	return _move.frames[current_frame_index]


func get_active_hitboxes() -> Array[HitBox]:
	var frame := get_current_frame()
	if frame == null:
		return []
	var out: Array[HitBox] = []
	for box in frame.hitboxes:
		if box.active:
			out.append(box)
	return out


func is_finished() -> bool:
	return finished


func apply_hitstop(ticks: int) -> void:
	# KOF objects write FreezeDelayTime on hit; this gates their frame advance.
	hitstop_ticks = maxi(hitstop_ticks, ticks)


func _load_current_frame() -> void:
	var frame := get_current_frame()
	if frame == null:
		finished = true
		return
	span_remaining = maxi(0, frame.span_ticks)
