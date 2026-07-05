## KOF-style 1v1 match director.
##
## Stage B: places two fighters on a stage and keeps their HUD health bars in
## sync with fighter.health. Stage C: drives the HitSystem each tick so attacks
## resolve into damage/hitstop/sparks. Later stages add round/time/AI/input.
##
## The scene composes Player + Enemy (KofFighter) + Camera2D + a HUD +
## EffectSpawner + HitSystem.
class_name KofMatch
extends Node2D

@onready var player: KofFighter = $Player
@onready var enemy: KofFighter = $Enemy
@onready var effect_spawner: EffectSpawner = $EffectSpawner
@onready var hit_system: HitSystem = $HitSystem
@onready var player_controller: PlayerController = $PlayerController
@onready var player_health: ProgressBar = %PlayerHealth
@onready var enemy_health: ProgressBar = %EnemyHealth
@onready var player_power: ProgressBar = get_node_or_null("UI/HealthBar/PlayerSide/PlayerPowerGauge")
@onready var enemy_power: ProgressBar = get_node_or_null("UI/HealthBar/EnemySide/EnemyPowerGauge")
@onready var player_stock: Label = get_node_or_null("UI/HealthBar/PlayerSide/PlayerStock")
@onready var combo_label: Label = get_node_or_null("UI/ComboLabel")


func _ready() -> void:
	player.character = CharacterData.build_hero()
	player.is_player = true
	enemy.character = CharacterData.build_hero()
	enemy.is_player = false
	# Face each other at round start.
	player.global_position = Vector2(420.0, KofFighter.FLOOR_Y)
	enemy.global_position = Vector2(720.0, KofFighter.FLOOR_Y)
	player.face_toward(enemy.global_position.x)
	enemy.face_toward(player.global_position.x)
	hit_system.setup(effect_spawner)
	player_controller.setup(player)
	_sync_hud()


func _process(delta: float) -> void:
	player_controller.update_controller(delta)
	_resolve_combat()
	_sync_hud()


func _resolve_combat() -> void:
	# Resolve attacks both ways; reset landed lists when a move finishes so the
	# next use of the same move can hit again.
	if player.interpreter.is_finished() or player.current_move_id in ["idle", "walk_forward", "crouch", "jump"]:
		hit_system.clear_landed(player)
	if enemy.interpreter.is_finished() or enemy.current_move_id in ["idle", "walk_forward", "crouch", "jump"]:
		hit_system.clear_landed(enemy)
	hit_system.resolve_hits(player, enemy)
	hit_system.resolve_hits(enemy, player)
	# Drop the combo counter when the defender recovers.
	if player.can_act() and hit_system.combo_attacker == enemy:
		hit_system.reset_combo()
	if enemy.can_act() and hit_system.combo_attacker == player:
		hit_system.reset_combo()


func _sync_hud() -> void:
	if player_health != null:
		player_health.value = float(player.health) / float(KofFighter.MAX_HEALTH) * 100.0
	if enemy_health != null:
		enemy_health.value = float(enemy.health) / float(KofFighter.MAX_HEALTH) * 100.0
	# Power gauge bars reflect the gauge fill; stock label shows MAX or count.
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
