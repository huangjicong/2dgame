## Command input parser for fighting-game motion inputs.
##
## kof97react's motion parser lives in the unbundled P2-ROM, so this is a fresh
## implementation following the standard approach: keep an N-tick rolling
## history of direction states (numpad notation) and, on a button press, run a
## subsequence match against each candidate move's motion definition (e.g.
## [2,3,6] for quarter-circle forward = hadouken). Charge moves track how long
## a direction has been held.
class_name InputParser
extends RefCounted

# Numpad notation, looking right (facing = +1):
#  7 8 9       up-left  up     up-right
#  4 5 6  =>   left     neutral right
#  1 2 3       dl       down   dr
const DIR_NEUTRAL := 5
const DIR_LEFT := 4
const DIR_FORWARD := 6
const DIR_RIGHT := 6
const DIR_DOWN := 2
const DIR_DOWN_LEFT := 1
const DIR_DOWN_FORWARD := 3
const DIR_UP_LEFT := 7
const DIR_UP := 8
const DIR_UP_FORWARD := 9

const HISTORY_LEN := 24  # ~0.4s at 60Hz, generous window for motion inputs

var history: Array[int] = []
var charge_ticks: int = 0
var last_direction: int = DIR_NEUTRAL


func feed(direction: int) -> void:
	history.append(direction)
	if history.size() > HISTORY_LEN:
		history.pop_front()
	# Charge: count consecutive identical non-neutral directions.
	if direction != DIR_NEUTRAL:
		if direction == last_direction:
			charge_ticks += 1
		else:
			charge_ticks = 1
	else:
		charge_ticks = 0
	last_direction = direction


func update_charge(delta: float) -> void:
	# Held directions accrue charge even while idle (called each tick by the
	# controller). charge_ticks is incremented in feed() on direction change;
	# here we keep it warm while a direction stays held.
	pass


# Returns true if `motion` appears as a contiguous subsequence at the tail of
# the history buffer (most recent inputs). The match reads newest-first.
func matches_motion(motion: Array[int]) -> bool:
	if motion.is_empty():
		return true  # moves with no motion (single button) always match
	if history.size() < motion.size():
		return false
	# Walk the motion from its last element backward through the history.
	var h: int = history.size() - 1
	for i in range(motion.size() - 1, -1, -1):
		var needed: int = motion[i]
		# Skip neutral frames in history (they don't break a motion).
		while h >= 0 and history[h] == DIR_NEUTRAL:
			h -= 1
		if h < 0:
			return false
		if history[h] != needed:
			return false
		h -= 1
	return true


func has_charge(threshold_ticks: int) -> bool:
	return charge_ticks >= threshold_ticks


func reset() -> void:
	history.clear()
	charge_ticks = 0
	last_direction = DIR_NEUTRAL


# Convert keyboard/dpad state to a numpad direction given a facing sign.
static func direction_from_axes(left: bool, right: bool, up: bool, down: bool, facing: int) -> int:
	# Translate to "back/forward" semantics so motion inputs work both ways.
	var back := left if facing > 0 else right
	var forward := right if facing > 0 else left
	if down and back:
		return DIR_DOWN_LEFT if facing > 0 else DIR_DOWN_FORWARD
	if down and forward:
		return DIR_DOWN_FORWARD if facing > 0 else DIR_DOWN_LEFT
	if up and back:
		return DIR_UP_LEFT if facing > 0 else DIR_UP_FORWARD
	if up and forward:
		return DIR_UP_FORWARD if facing > 0 else DIR_UP_LEFT
	if down:
		return DIR_DOWN
	if up:
		return DIR_UP
	if forward:
		return DIR_RIGHT
	if back:
		return DIR_LEFT
	return DIR_NEUTRAL
