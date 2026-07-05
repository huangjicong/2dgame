## KOF-style 1v1 match director.
##
## Stage B: places two fighters on a stage and keeps their HUD health bars in
## sync with fighter.health. Later stages add round/time/AI/input wiring. The
## scene composes Player + Enemy (KofFighter) + Camera2D + a HUD.
class_name KofMatch
extends Node2D

@onready var player: KofFighter = $Player
@onready var enemy: KofFighter = $Enemy
@onready var player_health: ProgressBar = %PlayerHealth
@onready var enemy_health: ProgressBar = %EnemyHealth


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
	_sync_hud()


func _process(_delta: float) -> void:
	_sync_hud()


func _sync_hud() -> void:
	if player_health != null:
		player_health.value = float(player.health) / float(KofFighter.MAX_HEALTH) * 100.0
	if enemy_health != null:
		enemy_health.value = float(enemy.health) / float(KofFighter.MAX_HEALTH) * 100.0
