extends Node
class_name StickmanEnemyAI

const StickmanFighter = preload("res://games/stickman_brawler/scripts/fighter.gd")

enum AIState { IDLE, CHASE, ATTACK, STUNNED, KNOCKED_DOWN, DEAD }

const STANDARD_ATTACK_RANGE := 84.0
const ELITE_ATTACK_RANGE := 112.0
const BOSS_ATTACK_RANGE := 132.0
const STANDARD_COOLDOWN := 0.85
const ELITE_COOLDOWN := 0.62
const BOSS_COOLDOWN := 0.72

var fighter: StickmanFighter
var player: StickmanFighter
var is_elite := false
var is_boss := false
var active := false
var has_attack_slot := false
var attack_cooldown := 0.0
var reposition_timer := 0.0
var state: AIState = AIState.IDLE

func setup(controlled_fighter: StickmanFighter, player_fighter: StickmanFighter, elite_enemy: bool, boss_enemy: bool = false) -> void:
	fighter = controlled_fighter
	player = player_fighter
	is_elite = elite_enemy
	is_boss = boss_enemy
	active = false
	has_attack_slot = false
	attack_cooldown = 0.25
	reposition_timer = 0.0
	state = AIState.IDLE

func set_active(value: bool) -> void:
	active = value
	if not active:
		state = AIState.IDLE

func set_attack_slot(value: bool) -> void:
	has_attack_slot = value

func update_ai(delta: float) -> void:
	if fighter == null or player == null:
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	reposition_timer = maxf(0.0, reposition_timer - delta)
	if not fighter.is_alive():
		state = AIState.DEAD
		return
	if fighter.is_knocked_down():
		state = AIState.KNOCKED_DOWN
		fighter.request_move(0.0)
		return
	if not active or not player.is_alive():
		state = AIState.IDLE
		fighter.request_move(0.0)
		return
	if not fighter.can_accept_input():
		state = AIState.STUNNED
		return
	fighter.set_facing_from_target(player.global_position.x)
	var distance := absf(player.global_position.x - fighter.global_position.x)
	var range := BOSS_ATTACK_RANGE if is_boss else ELITE_ATTACK_RANGE if is_elite else STANDARD_ATTACK_RANGE
	if distance > range:
		state = AIState.CHASE
		var direction := signf(player.global_position.x - fighter.global_position.x)
		fighter.request_move(direction)
		maybe_jump_while_chasing(distance)
		return
	if distance <= range and not has_attack_slot:
		state = AIState.CHASE
		request_backstep()
		return
	state = AIState.ATTACK
	fighter.request_move(0.0)
	if attack_cooldown > 0.0:
		return
	attack_cooldown = BOSS_COOLDOWN if is_boss else ELITE_COOLDOWN if is_elite else STANDARD_COOLDOWN
	if is_boss and randf() > 0.28:
		fighter.request_heavy_attack()
	elif is_elite and randf() > 0.45:
		fighter.request_heavy_attack()
	else:
		fighter.request_light_attack()

func request_backstep() -> void:
	if reposition_timer > 0.0:
		return
	var away := signf(fighter.global_position.x - player.global_position.x)
	if absf(away) <= 0.01:
		away = -fighter.facing
	fighter.request_move(away)
	reposition_timer = 0.35

func maybe_jump_while_chasing(distance: float) -> void:
	if distance < 180.0 and fighter.is_on_floorish() and randf() < 0.025:
		fighter.request_jump()
