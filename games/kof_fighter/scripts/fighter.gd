## A KOF-style fighter entity.
##
## Holds a MoveInterpreter that drives the active MoveData (KOF pattern: object
## + ACT bytecode). State is just current_move_id -- writing a new id via
## play_move() resets the interpreter, exactly like KOF writing a new ActCode.
## All gameplay advances in fixed tick steps inside _physics_process (KOF's
## SpanTime/FreezeDelay are tick counters, not delta-time values).
class_name KofFighter
extends CharacterBody2D

signal damaged(amount: int, from_fighter: KofFighter)
signal KO(fighter: KofFighter)

enum GuardState { NONE, STAND, CROUCH }

const TICK_RATE := 60.0
const GRAVITY := 1500.0
const FLOOR_Y := 480.0
const STAGE_LEFT := 80.0
const STAGE_RIGHT := 1072.0
const WALK_SPEED := 260.0
const JUMP_VELOCITY := -560.0
const MAX_HEALTH := 100
const MAX_POWER := 100
const HITSTOP_ON_HIT := 8     # ticks both attacker and defender freeze
const HITSTOP_ON_BLOCK := 4
const INPUT_BUFFER_TICKS := 8
const BLOCKSTUN_TICKS := 12

@export var character: CharacterData
@export var is_player := false

var interpreter: MoveInterpreter
var animator: KofPoseAnimator
var current_move_id: String = "idle"
var health: int = MAX_HEALTH
var facing: int = 1
var power: PowerGauge
var combo_count: int = 0
var attack_progress: float = 0.0
var dead := false
var input_move_request := ""  # written by controllers, consumed each tick
var buffered_move_id := ""
var buffer_ticks := 0
var attack_lock_ticks := 0
var walk_intent := 0
var guard_state: int = GuardState.NONE
var blockstun_ticks := 0


# Backwards-compatible accessors so existing controllers can keep using
# fighter.power_gauge / fighter.power_stock while the real state lives in the
# PowerGauge resource.
var power_gauge: int:
	get:
		return power.gauge if power != null else 0

var power_stock: int:
	get:
		return power.stock if power != null else 0


func _ready() -> void:
	interpreter = MoveInterpreter.new()
	power = PowerGauge.new()
	if character == null:
		character = CharacterData.build_hero()
	play_move("idle")
	if animator == null:
		animator = get_node_or_null("PoseAnimator")
	apply_facing()


func _physics_process(delta: float) -> void:
	# Drive everything in tick units. One _physics_process tick == 1/TICK_RATE s.
	_tick_timers()
	_consume_input_request()
	_consume_buffered_move()
	interpreter.advance_tick()
	_recover_from_finished_reaction()
	_recover_from_finished_action()
	_apply_walk_intent()
	_apply_frame_velocity(delta)
	_apply_gravity(delta)
	move_and_slide()
	_clamp_to_stage()
	_clamp_to_floor()
	_advance_animation(delta)


# --- State switching (KOF ActCode write) -----------------------------------

func play_move(move_id: String) -> void:
	var move := character.get_move(move_id)
	if move == null:
		return
	current_move_id = move_id
	attack_progress = 0.0
	if is_attack_move(move_id):
		attack_lock_ticks = maxi(attack_lock_ticks, move.total_ticks())
	if move_id == "jump":
		velocity.y = JUMP_VELOCITY
	interpreter.play(move)


func request_move(move_id: String) -> void:
	# Controllers (player/AI) write here; the fighter consumes it next tick so
	# input is processed deterministically inside the simulation step.
	input_move_request = move_id


func buffer_move(move_id: String) -> void:
	buffered_move_id = move_id
	buffer_ticks = INPUT_BUFFER_TICKS


func set_walk_intent(direction: int) -> void:
	walk_intent = clampi(direction, -1, 1)


func set_guard_state(state: int) -> void:
	guard_state = state


# --- Combat hooks (called by HitSystem) ------------------------------------

func receive_hit(damage: int, knockback: Vector2, from_fighter: KofFighter) -> void:
	if dead:
		return
	health = maxi(0, health - damage)
	combo_count = 0
	interpreter.apply_hitstop(HITSTOP_ON_HIT)
	velocity = knockback
	damaged.emit(damage, from_fighter)
	# Gain a little power when hurt (KOF behaviour).
	gain_power(8)
	if health <= 0:
		dead = true
		play_move("knockdown")
		KO.emit(self)
	else:
		play_move("hit_stun")


func can_block(move: MoveData, attacker: KofFighter) -> bool:
	if move == null or attacker == null or dead:
		return false
	if current_move_id in ["hit_stun", "knockdown"]:
		return false
	if guard_state == GuardState.NONE:
		return false
	match move.attack_level:
		MoveData.AttackLevel.LOW:
			return guard_state == GuardState.CROUCH
		MoveData.AttackLevel.AIR:
			return guard_state == GuardState.STAND
		MoveData.AttackLevel.HIGH:
			return guard_state == GuardState.STAND
		MoveData.AttackLevel.MID:
			return guard_state in [GuardState.STAND, GuardState.CROUCH]
	return false


func receive_block(move: MoveData, attacker: KofFighter) -> void:
	blockstun_ticks = BLOCKSTUN_TICKS
	interpreter.apply_hitstop(HITSTOP_ON_BLOCK)
	var push_dir := -1.0 if attacker.global_position.x > global_position.x else 1.0
	velocity = Vector2(push_dir * 180.0, 0.0)
	gain_power(3)


func gain_power(amount: int) -> void:
	if power == null:
		power = PowerGauge.new()
	var was_max := power.is_max()
	power.gain(amount)
	# Aura burst the first time we enter MAX mode.
	if not was_max and power.is_max() and animator != null:
		animator.set_aura_visible(true)


func spend_stock(count: int) -> bool:
	if power == null:
		return false
	var ok := power.spend(count)
	if ok and not power.is_max() and animator != null:
		animator.set_aura_visible(false)
	return ok


func can_act() -> bool:
	# Can accept a new move only when not in hitstop/stun/death and the current
	# move is not locked (supers lock until they finish, normals can cancel).
	if dead:
		return false
	if current_move_id in ["hit_stun", "knockdown"]:
		return false
	if blockstun_ticks > 0:
		return false
	if interpreter.hitstop_ticks > 0:
		return false
	if attack_lock_ticks > 0 and not interpreter.is_finished():
		return false
	return true


func _recover_from_finished_reaction() -> void:
	if current_move_id in ["hit_stun", "knockdown"] and interpreter.is_finished():
		if current_move_id == "knockdown" and not dead:
			global_position.y = FLOOR_Y
		if not dead:
			play_move("idle")


func _recover_from_finished_action() -> void:
	if is_attack_move(current_move_id) and interpreter.is_finished() and attack_lock_ticks <= 0:
		play_move("idle")


func is_alive() -> bool:
	return not dead and health > 0


func is_on_floorish_ai() -> bool:
	# Exposed for the AI's anti-air decision; the player is "airborne" when
	# clearly above the floor line.
	return global_position.y >= FLOOR_Y - 2.0


func is_attack_move(move_id: String) -> bool:
	return move_id in [
		"stand_lp", "stand_hp", "stand_lk", "stand_hk", "crouch_lp", "crouch_hp",
		"crouch_lk", "crouch_hk", "jump_lk", "jump_hp", "jump_hk",
		"hadouken", "shoryuken", "hadouken_super",
	]


# --- Internals -------------------------------------------------------------

func _consume_input_request() -> void:
	if input_move_request == "":
		return
	var requested := input_move_request
	input_move_request = ""
	if is_attack_move(current_move_id) and attack_lock_ticks > 0 and requested in ["idle", "walk_forward", "walk_backward", "crouch"]:
		return
	# Only switch if the move exists; allow cancels when the current frame permits.
	var candidate := character.get_move(requested)
	if candidate == null:
		return
	if not can_act():
		# Check cancel window: can the current frame cancel into this move?
		var current_frame := interpreter.get_current_frame()
		if current_frame != null and current_frame.allows_cancel_to(candidate.kind):
			pass
		else:
			return
	if candidate.power_cost > 0 and not spend_stock(candidate.power_cost):
		return
	play_move(requested)


func _consume_buffered_move() -> void:
	if buffered_move_id == "" or buffer_ticks <= 0:
		return
	if not can_act():
		return
	var requested := buffered_move_id
	buffered_move_id = ""
	buffer_ticks = 0
	request_move(requested)
	_consume_input_request()


func _tick_timers() -> void:
	if buffer_ticks > 0:
		buffer_ticks -= 1
		if buffer_ticks <= 0:
			buffered_move_id = ""
	if attack_lock_ticks > 0 and interpreter.hitstop_ticks <= 0:
		attack_lock_ticks -= 1
	if blockstun_ticks > 0 and interpreter.hitstop_ticks <= 0:
		blockstun_ticks -= 1


func _apply_walk_intent() -> void:
	if walk_intent == 0:
		if current_move_id in ["idle", "walk_forward", "walk_backward", "crouch"] and is_on_floorish_ai():
			velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED)
		return
	if current_move_id in ["walk_forward", "walk_backward", "idle"]:
		velocity.x = float(walk_intent) * float(facing) * WALK_SPEED
	walk_intent = 0


func _apply_frame_velocity(delta: float) -> void:
	var frame := interpreter.get_current_frame()
	if frame == null:
		return
	if frame.velocity_delta != Vector2.ZERO:
		# Per-tick push, scaled by delta to keep it frame-rate independent.
		velocity += Vector2(frame.velocity_delta.x * facing, frame.velocity_delta.y)


func _apply_gravity(delta: float) -> bool:
	# Returns true if we were airborne this tick.
	if global_position.y < FLOOR_Y - 0.5 or velocity.y < 0.0:
		velocity.y += GRAVITY * delta
		return true
	velocity.y = 0.0
	return false


func _clamp_to_stage() -> void:
	global_position.x = clampf(global_position.x, STAGE_LEFT, STAGE_RIGHT)


func _clamp_to_floor() -> void:
	if global_position.y >= FLOOR_Y:
		global_position.y = FLOOR_Y
		velocity.y = 0.0
		# Landed: return to idle if we were jumping.
		if current_move_id == "jump":
			play_move("idle")


func _advance_animation(delta: float) -> void:
	if animator == null:
		return
	# Estimate attack progress for the pose animator (0..1 across the move).
	var move := character.get_move(current_move_id)
	if move != null and not move.loop and move.total_ticks() > 0:
		attack_progress = clampf(
			float(interpreter.current_frame_index) / float(move.frames.size()),
			0.0, 1.0,
		)
	var pose_id := current_move_id
	if blockstun_ticks > 0:
		pose_id = "block_crouch" if guard_state == GuardState.CROUCH else "block_stand"
	animator.set_pose(pose_id, facing, velocity, attack_progress)


func apply_facing() -> void:
	scale.x = 1.0


func face_toward(target_x: float) -> void:
	facing = 1 if target_x >= global_position.x else -1
	apply_facing()
