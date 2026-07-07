## AI opponent controller.
##
## KOF pattern: a controller is a behavior that decides the next move id and
## writes it into the fighter via request_move(). The player controller does
## this from input; this one does it from a small state machine reacting to
## distance, relative health and power stock. Decisions are noisy (random
## jitter on thresholds) so the AI isn't deterministic.
class_name AiController
extends Node

enum AIState { APPROACH, POKE, ATTACK, RETREAT, DEFEND, ANTI_AIR }

var fighter: KofFighter
var target: KofFighter
var state: int = AIState.APPROACH
var state_timer: float = 0.0
var react_timer: float = 0.0
var aggression: float = 0.6  # 0 = defensive, 1 = reckless


func setup(self_fighter: KofFighter, foe: KofFighter) -> void:
	fighter = self_fighter
	target = foe
	state = AIState.APPROACH
	state_timer = 0.0
	react_timer = 0.0


func update_ai(delta: float) -> void:
	if fighter == null or target == null:
		return
	if not fighter.is_alive():
		return
	# Always face the player.
	fighter.face_toward(target.global_position.x)
	fighter.set_guard_state(KofFighter.GuardState.NONE)
	state_timer -= delta
	react_timer -= delta
	if state_timer <= 0.0:
		_pick_state()
	if react_timer <= 0.0 and fighter.can_act():
		_act(delta)


func _pick_state() -> void:
	# Re-evaluate every 0.4-0.9s so the AI commits to a behavior briefly.
	state_timer = randf_range(0.4, 0.9)
	var dx := absf(target.global_position.x - fighter.global_position.x)
	var low_health := fighter.health < KofFighter.MAX_HEALTH * 0.35
	# If the player is attacking (in an attack move), prefer defend/anti-air.
	if target.is_attack_move(target.current_move_id):
		state = AIState.DEFEND if randf() > 0.4 else AIState.ANTI_AIR
		return
	if dx > 360.0:
		state = AIState.APPROACH
		return
	if dx < 90.0:
		# In range: attack or retreat based on aggression.
		state = AIState.ATTACK if randf() < aggression else AIState.RETREAT
		return
	if dx < 200.0:
		state = AIState.POKE if randf() < 0.7 else AIState.APPROACH
		return
	if low_health and randf() < 0.4:
		state = AIState.RETREAT
		return
	state = AIState.APPROACH


func _act(delta: float) -> void:
	# Throttle reaction so the AI doesn't frame-perfect the player.
	react_timer = randf_range(0.12, 0.28)
	var dx := target.global_position.x - fighter.global_position.x
	var adx := absf(dx)
	match state:
		AIState.APPROACH:
			_walk_toward(delta)
			if adx < 90.0:
				_try_attack()
		AIState.POKE:
			if adx < 160.0 and randf() < 0.5:
				_try_attack()
			else:
				_walk_toward(delta)
		AIState.ATTACK:
			_try_attack()
			if adx < 50.0 and randf() < 0.3:
				fighter.request_move("jump")
		AIState.RETREAT:
			_walk_away(delta)
		AIState.DEFEND:
			fighter.set_guard_state(_choose_guard_state())
			fighter.request_move("crouch")
		AIState.ANTI_AIR:
			if not target.is_on_floorish_ai():
				fighter.request_move("shoryuken")
			else:
				_try_attack()


func _walk_toward(delta: float) -> void:
	if absf(target.global_position.x - fighter.global_position.x) > 8.0:
		fighter.request_move("walk_forward")
		fighter.set_walk_intent(1)
	else:
		fighter.request_move("idle")


func _walk_away(delta: float) -> void:
	fighter.request_move("walk_backward")
	fighter.set_walk_intent(-1)


func _try_attack() -> void:
	# Spend a stock on the super when we have one and are aggressive.
	if fighter.power_stock >= 1 and randf() < 0.3:
		fighter.buffer_move("hadouken_super")
		return
	if randf() < 0.25:
		fighter.buffer_move("hadouken")
		return
	if randf() < 0.35:
		fighter.buffer_move("stand_hp")
	else:
		fighter.buffer_move("stand_lp")


func _choose_guard_state() -> int:
	if target == null or target.character == null:
		return KofFighter.GuardState.STAND
	var move := target.character.get_move(target.current_move_id)
	if move == null:
		return KofFighter.GuardState.STAND
	match move.attack_level:
		MoveData.AttackLevel.LOW:
			return KofFighter.GuardState.CROUCH
		MoveData.AttackLevel.MID:
			return KofFighter.GuardState.CROUCH if randf() < 0.45 else KofFighter.GuardState.STAND
		MoveData.AttackLevel.AIR, MoveData.AttackLevel.HIGH:
			return KofFighter.GuardState.STAND
	return KofFighter.GuardState.STAND
