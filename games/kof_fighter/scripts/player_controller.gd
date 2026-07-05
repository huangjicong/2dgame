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
	var left := Input.is_action_pressed("ui_left")
	var right := Input.is_action_pressed("ui_right")
	var up := Input.is_action_pressed("ui_up")
	var down := Input.is_action_pressed("ui_down")
	var punch := Input.is_action_just_pressed("ui_accept")
	var jump_btn := Input.is_action_just_pressed("ui_up")

	var direction := InputParser.direction_from_axes(left, right, up, down, fighter.facing)
	parser.feed(direction)
	parser.update_charge(delta)

	if not fighter.can_act():
		return

	# 1) Try specials if a button was pressed this tick (highest priority).
	if punch:
		if _try_specials("P"):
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
		# Nudge position directly (locomotion not yet velocity-based).
		fighter.global_position.x += fighter.facing * delta * 240.0
		return
	if direction == InputParser.DIR_LEFT:
		fighter.request_move("walk_backward")
		fighter.global_position.x -= fighter.facing * delta * 200.0
		return

	# 3) Light punch as a single-button normal fallback.
	if punch:
		fighter.request_move("stand_lp")
		return

	# 4) Idle.
	fighter.request_move("idle")


func _try_specials(button: String) -> bool:
	# Super first (longest motion), then specials. The fighter will reject the
	# request if it lacks the power stock.
	# Super (half-circle back -> forward + P)
	if parser.matches_motion([4, 1, 2, 3, 6]) and fighter.power_stock >= 1:
		fighter.spend_stock(1)
		fighter.request_move("hadouken_super")
		return true
	if parser.matches_motion([6, 2, 3]):
		fighter.request_move("shoryuken")
		return true
	if parser.matches_motion([2, 3, 6]):
		fighter.request_move("hadouken")
		return true
	return false
