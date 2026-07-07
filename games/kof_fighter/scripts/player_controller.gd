## Player input controller.
##
## Polls Input each tick, feeds direction state into the InputParser, and on a
## button press tries each special move's motion definition (newest-first
## priority). If nothing matches it falls back to normals/locomotion. The
## controller writes fighter.request_move(id); the fighter consumes it inside
## its own tick so input is processed deterministically by the simulation.
class_name PlayerController
extends Node

var fighter: KofFighter
var parser: InputParser
var previous_light_punch := false
var previous_light_kick := false
var previous_heavy_punch := false
var previous_heavy_kick := false

# Move table: id -> {motion: Array[int], button: String, charge_ticks: int}.
# Motions are in numpad notation relative to facing +1 (the parser flips).
const SPECIALS := {
	# Quarter-circle forward + P (down, down-forward, forward)
	"hadouken": {"motion": [2, 3, 6], "button": "P"},
	# Dragon punch (forward, down, down-forward) + P
	"shoryuken": {"motion": [6, 2, 3], "button": "P"},
	# Half-circle back + forward + P (super)
	"super Hadouken": {"motion": [4, 1, 2, 3, 6], "button": "P"},
}


func setup(target: KofFighter) -> void:
	fighter = target
	parser = InputParser.new()


func update_controller(delta: float) -> void:
	if fighter == null or not fighter.is_player:
		return
	var left := Input.is_key_pressed(KEY_A)
	var right := Input.is_key_pressed(KEY_D)
	var up := Input.is_key_pressed(KEY_W)
	var down := Input.is_key_pressed(KEY_S)
	var light_punch := Input.is_key_pressed(KEY_J)
	var light_kick := Input.is_key_pressed(KEY_K)
	var heavy_punch := Input.is_key_pressed(KEY_U)
	var heavy_kick := Input.is_key_pressed(KEY_I)
	var light_punch_pressed := light_punch and not previous_light_punch
	var light_kick_pressed := light_kick and not previous_light_kick
	var heavy_punch_pressed := heavy_punch and not previous_heavy_punch
	var heavy_kick_pressed := heavy_kick and not previous_heavy_kick
	previous_light_punch = light_punch
	previous_light_kick = light_kick
	previous_heavy_punch = heavy_punch
	previous_heavy_kick = heavy_kick
	var punch_pressed := light_punch_pressed or heavy_punch_pressed
	var jump_btn := up
	var holding_back := (left and fighter.facing > 0) or (right and fighter.facing < 0)

	var direction := InputParser.direction_from_axes(left, right, up, down, fighter.facing)
	parser.feed(direction)
	parser.update_charge(delta)
	if holding_back and down:
		fighter.set_guard_state(KofFighter.GuardState.CROUCH)
	elif holding_back:
		fighter.set_guard_state(KofFighter.GuardState.STAND)
	else:
		fighter.set_guard_state(KofFighter.GuardState.NONE)

	var attack_buffered := _buffer_attack_input(
		down,
		punch_pressed,
		light_punch_pressed,
		light_kick_pressed,
		heavy_punch_pressed,
		heavy_kick_pressed,
	)
	if attack_buffered:
		return

	if not fighter.can_act():
		return

	# 2) Locomotion: walk, crouch, jump.
	if jump_btn:
		fighter.request_move("jump")
		return
	if down:
		fighter.request_move("crouch")
		return
	if direction == InputParser.DIR_FORWARD or direction == InputParser.DIR_RIGHT:
		fighter.request_move("walk_forward")
		fighter.set_walk_intent(1)
		return
	if direction == InputParser.DIR_LEFT:
		fighter.request_move("walk_backward")
		fighter.set_walk_intent(-1)
		return

	# 3) Light punch as a single-button normal fallback.
	if light_punch_pressed:
		if down:
			fighter.buffer_move("crouch_lp")
		elif not fighter.is_on_floorish_ai():
			fighter.buffer_move("jump_hp")
		else:
			fighter.buffer_move("stand_lp")
		return

	# 4) Idle.
	fighter.request_move("idle")


func _buffer_attack_input(
		down: bool,
		punch_pressed: bool,
		light_punch_pressed: bool,
		light_kick_pressed: bool,
		heavy_punch_pressed: bool,
		heavy_kick_pressed: bool,
) -> bool:
	# Try specials first. Attack inputs are buffered even during recovery so
	# button mashing cannot strand the player in an ended action.
	if punch_pressed:
		if _try_specials("P"):
			return true
	if heavy_punch_pressed:
		if not fighter.is_on_floorish_ai():
			fighter.buffer_move("jump_hp")
		elif down:
			fighter.buffer_move("crouch_hp")
		else:
			fighter.buffer_move("stand_hp")
		return true
	if heavy_kick_pressed:
		if not fighter.is_on_floorish_ai():
			fighter.buffer_move("jump_hk")
		elif down:
			fighter.buffer_move("crouch_hk")
		else:
			fighter.buffer_move("stand_hk")
		return true
	if light_kick_pressed:
		if down:
			fighter.buffer_move("crouch_lk")
		elif not fighter.is_on_floorish_ai():
			fighter.buffer_move("jump_lk")
		else:
			fighter.buffer_move("stand_lk")
		return true
	if light_punch_pressed:
		if down:
			fighter.buffer_move("crouch_lp")
		elif not fighter.is_on_floorish_ai():
			fighter.buffer_move("jump_hp")
		else:
			fighter.buffer_move("stand_lp")
		return true
	return false


func _try_specials(button: String) -> bool:
	# Super first (longest motion), then specials. The fighter will reject the
	# request if it lacks the power stock.
	# Super (half-circle back -> forward + P)
	if parser.matches_motion([4, 1, 2, 3, 6]) and fighter.power_stock >= 1:
		fighter.buffer_move("hadouken_super")
		return true
	if parser.matches_motion([6, 2, 3]):
		fighter.buffer_move("shoryuken")
		return true
	if parser.matches_motion([2, 3, 6]):
		fighter.buffer_move("hadouken")
		return true
	return false
