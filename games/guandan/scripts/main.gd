extends Node2D

enum GameState { DEALING, PLAYER_TURN, AI_TURN, TRICK_CLEAR, ROUND_OVER }

func _ready() -> void:
	deal_new_round()

func deal_new_round() -> void:
	pass

func advance_turn() -> void:
	pass

func play_selected_cards() -> void:
	pass

func pass_turn() -> void:
	pass

func apply_hint() -> void:
	pass

func run_ai_turn() -> void:
	pass

func finish_player_if_empty(player_index: int) -> void:
	pass

func _on_play_button_pressed() -> void:
	play_selected_cards()

func _on_pass_button_pressed() -> void:
	pass_turn()

func _on_hint_button_pressed() -> void:
	apply_hint()

func _on_restart_button_pressed() -> void:
	deal_new_round()
