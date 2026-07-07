## KOF-style 1v1 match director.
##
## Stages B-E built the engine layer by layer (entity, hit system, input,
## power gauge). Stage F adds the round/match flow: best-of-3 with intro,
## FIGHT, KO/time-over, round-over and match-over states, plus the AI
## opponent. The scene composes Player + Enemy + Camera2D + HUD + EffectSpawner
## + HitSystem + PlayerController + AiController.
class_name KofMatch
extends Node2D

enum RoundState { INTRO, FIGHT, KO, TIME_OVER, ROUND_OVER, MATCH_OVER }

const ROUNDS_TO_WIN := 2
const ROUND_TIME := 60.0

@onready var player: KofFighter = $Player
@onready var enemy: KofFighter = $Enemy
@onready var effect_spawner: EffectSpawner = $EffectSpawner
@onready var hit_system: HitSystem = $HitSystem
@onready var player_controller: PlayerController = $PlayerController
@onready var ai: AiController = $AiController
@onready var player_health: ProgressBar = %PlayerHealth
@onready var enemy_health: ProgressBar = %EnemyHealth
@onready var player_power: ProgressBar = get_node_or_null("UI/HealthBar/PlayerSide/PlayerPowerGauge")
@onready var enemy_power: ProgressBar = get_node_or_null("UI/HealthBar/EnemySide/EnemyPowerGauge")
@onready var player_stock: Label = get_node_or_null("UI/HealthBar/PlayerSide/PlayerStock")
@onready var combo_label: Label = get_node_or_null("UI/ComboLabel")
@onready var timer_label: Label = get_node_or_null("UI/TimerLabel")
@onready var announce_label: Label = get_node_or_null("UI/AnnounceLabel")
@onready var player_shadow: Line2D = get_node_or_null("PlayerShadow")
@onready var enemy_shadow: Line2D = get_node_or_null("EnemyShadow")

var state: int = RoundState.INTRO
var state_timer: float = 1.6
var time_left: float = ROUND_TIME
var player_round_wins: int = 0
var enemy_round_wins: int = 0


func _ready() -> void:
	player.character = CharacterData.build_hero()
	player.is_player = true
	enemy.character = CharacterData.build_hero()
	enemy.is_player = false
	hit_system.setup(effect_spawner)
	player_controller.setup(player)
	ai.setup(enemy, player)
	_start_round()


func _process(delta: float) -> void:
	_update_state(delta)
	if state == RoundState.FIGHT:
		_sync_fighter_facing()
		player_controller.update_controller(delta)
		ai.update_ai(delta)
	_resolve_combat()
	_check_ko()
	_sync_stage_shadows()
	_sync_hud()


# --- Round / match state machine -------------------------------------------

func _start_round() -> void:
	state = RoundState.INTRO
	state_timer = 1.6
	time_left = ROUND_TIME
	# Reset both fighters to full health on the round line.
	player.health = KofFighter.MAX_HEALTH
	enemy.health = KofFighter.MAX_HEALTH
	player.dead = false
	enemy.dead = false
	player.global_position = Vector2(420.0, KofFighter.FLOOR_Y)
	enemy.global_position = Vector2(720.0, KofFighter.FLOOR_Y)
	player.play_move("idle")
	enemy.play_move("idle")
	player.face_toward(enemy.global_position.x)
	enemy.face_toward(player.global_position.x)
	_announce("Round Start")


func _update_state(delta: float) -> void:
	state_timer -= delta
	match state:
		RoundState.INTRO:
			if state_timer <= 0.0:
				state = RoundState.FIGHT
				_announce("FIGHT!")
		RoundState.FIGHT:
			time_left = maxf(0.0, time_left - delta)
			if time_left <= 0.0:
				state = RoundState.TIME_OVER
				state_timer = 2.0
				_announce("Time Over")
		RoundState.KO, RoundState.TIME_OVER:
			if state_timer <= 0.0:
				_end_round()
		RoundState.ROUND_OVER:
			if state_timer <= 0.0:
				if player_round_wins >= ROUNDS_TO_WIN or enemy_round_wins >= ROUNDS_TO_WIN:
					state = RoundState.MATCH_OVER
					state_timer = 4.0
					_announce("You Win!" if player_round_wins > enemy_round_wins else "You Lose!")
				else:
					_start_round()
		RoundState.MATCH_OVER:
			if state_timer <= 0.0:
				# Restart the whole match on the next-to-last tick.
				player_round_wins = 0
				enemy_round_wins = 0
				_start_round()


func _check_ko() -> void:
	if state != RoundState.FIGHT:
		return
	if not player.is_alive() or not enemy.is_alive():
		state = RoundState.KO
		state_timer = 2.4
		_announce("K.O.")


func _end_round() -> void:
	state = RoundState.ROUND_OVER
	state_timer = 2.0
	# Award the round: higher health wins on time over; the survivor wins on KO.
	if player.is_alive() and not enemy.is_alive():
		player_round_wins += 1
	elif enemy.is_alive() and not player.is_alive():
		enemy_round_wins += 1
	elif player.health > enemy.health:
		player_round_wins += 1
	elif enemy.health > player.health:
		enemy_round_wins += 1


# --- Combat & HUD ----------------------------------------------------------

func _sync_fighter_facing() -> void:
	player.face_toward(enemy.global_position.x)
	enemy.face_toward(player.global_position.x)


func _resolve_combat() -> void:
	if player.interpreter.is_finished() or player.current_move_id in ["idle", "walk_forward", "walk_backward", "crouch", "jump"]:
		hit_system.clear_landed(player)
	if enemy.interpreter.is_finished() or enemy.current_move_id in ["idle", "walk_forward", "walk_backward", "crouch", "jump"]:
		hit_system.clear_landed(enemy)
	hit_system.resolve_hits(player, enemy)
	hit_system.resolve_hits(enemy, player)
	if player.can_act() and hit_system.combo_attacker == enemy:
		hit_system.reset_combo()
	if enemy.can_act() and hit_system.combo_attacker == player:
		hit_system.reset_combo()


func _sync_hud() -> void:
	if player_health != null:
		player_health.value = float(player.health) / float(KofFighter.MAX_HEALTH) * 100.0
	if enemy_health != null:
		enemy_health.value = float(enemy.health) / float(KofFighter.MAX_HEALTH) * 100.0
	if player_power != null and player.power != null:
		player_power.value = player.power.gauge_ratio() * 100.0
	if enemy_power != null and enemy.power != null:
		enemy_power.value = enemy.power.gauge_ratio() * 100.0
	if player_stock != null and player.power != null:
		player_stock.text = "MAX" if player.power.is_max() else ("Stock x%d" % player.power_stock)
	if combo_label != null:
		if hit_system.combo_count >= 2:
			combo_label.text = "%d Hits!" % hit_system.combo_count
			combo_label.visible = true
		else:
			combo_label.visible = false
	if timer_label != null:
		timer_label.text = "%d" % int(ceil(time_left))


func _sync_stage_shadows() -> void:
	if player_shadow != null:
		player_shadow.global_position = Vector2(player.global_position.x, KofFighter.FLOOR_Y + 2.0)
		player_shadow.scale.x = clampf(1.0 - absf(player.global_position.y - KofFighter.FLOOR_Y) / 260.0, 0.45, 1.0)
	if enemy_shadow != null:
		enemy_shadow.global_position = Vector2(enemy.global_position.x, KofFighter.FLOOR_Y + 2.0)
		enemy_shadow.scale.x = clampf(1.0 - absf(enemy.global_position.y - KofFighter.FLOOR_Y) / 260.0, 0.45, 1.0)


func _announce(text: String) -> void:
	if announce_label != null:
		announce_label.text = text
		announce_label.visible = true
		var tween := create_tween()
		tween.tween_property(announce_label, "modulate:a", 1.0, 0.05)
		tween.tween_interval(0.9)
		tween.tween_property(announce_label, "modulate:a", 0.0, 0.4)
