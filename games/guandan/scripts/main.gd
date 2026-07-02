extends Node2D

enum GameState { DEALING, PLAYER_TURN, AI_TURN, TRICK_CLEAR, ROUND_OVER }

const CardModelLib := preload("res://games/guandan/scripts/card_model.gd")
const GuandanRulesLib := preload("res://games/guandan/scripts/guandan_rules.gd")
const AIPlayerLib := preload("res://games/guandan/scripts/ai_player.gd")
const TABLE_STYLE_NOTE := "classic online card room"
const CARD_SIZE := Vector2(54, 76)
const CARD_SPACING := 30.0
const PLAYER_INDEX := 0
const TEAM_US := 0
const TEAM_THEM := 1

@onready var bottom_hand_layer: Node2D = $BottomHandLayer
@onready var top_hand_layer: Node2D = $TopHandLayer
@onready var left_hand_layer: Node2D = $LeftHandLayer
@onready var right_hand_layer: Node2D = $RightHandLayer
@onready var center_play_layer: Node2D = $CenterPlayLayer
@onready var bottom_play_layer: Node2D = $BottomPlayLayer
@onready var top_play_layer: Node2D = $TopPlayLayer
@onready var left_play_layer: Node2D = $LeftPlayLayer
@onready var right_play_layer: Node2D = $RightPlayLayer
@onready var level_label: Label = $HUD/LevelLabel
@onready var turn_label: Label = $HUD/TurnLabel
@onready var team_label: Label = $HUD/TeamLabel
@onready var feedback_label: Label = $FeedbackLabel
@onready var result_panel: PanelContainer = $ResultPanel
@onready var result_label: Label = $ResultPanel/ResultLabel
@onready var play_button: Button = $ActionBar/PlayButton
@onready var pass_button: Button = $ActionBar/PassButton
@onready var hint_button: Button = $ActionBar/HintButton

var state: GameState = GameState.DEALING
var players: Array[Dictionary] = []
var current_player_index := 0
var current_level_rank := "2"
var last_play := {}
var last_play_player_index := -1
var passed_player_indices: Array[int] = []
var finished_order: Array[int] = []
var selected_card_indices: Array[int] = []
var table_plays: Array[Dictionary] = []
var center_caption := ""

func _ready() -> void:
	randomize()
	deal_new_round()

func create_players() -> void:
	players = [
		{"name": "You", "team": TEAM_US, "seat": "bottom", "hand": [], "finished_place": 0},
		{"name": "West", "team": TEAM_THEM, "seat": "left", "hand": [], "finished_place": 0},
		{"name": "North", "team": TEAM_US, "seat": "top", "hand": [], "finished_place": 0},
		{"name": "East", "team": TEAM_THEM, "seat": "right", "hand": [], "finished_place": 0}
	]

func deal_new_round() -> void:
	state = GameState.DEALING
	create_players()
	var deck: Array = CardModelLib.build_deck()
	deck.shuffle()
	for i in range(deck.size()):
		players[i % 4]["hand"].append(deck[i])
	for i in range(players.size()):
		players[i]["hand"] = CardModelLib.sort_cards(players[i]["hand"], current_level_rank)
	current_player_index = PLAYER_INDEX
	last_play = {}
	last_play_player_index = -1
	passed_player_indices.clear()
	finished_order.clear()
	selected_card_indices.clear()
	clear_table_plays()
	center_caption = "New deal. You lead."
	result_panel.visible = false
	state = GameState.PLAYER_TURN
	show_feedback("Select cards, then Play.")
	render_table()

func advance_turn() -> void:
	if check_round_over():
		return
	var next_index := current_player_index
	for step in range(1, players.size() + 1):
		next_index = (current_player_index + step) % players.size()
		if not is_player_finished(next_index):
			break
	current_player_index = next_index
	selected_card_indices.clear()
	state = GameState.PLAYER_TURN if current_player_index == PLAYER_INDEX else GameState.AI_TURN
	render_table()
	if state == GameState.AI_TURN:
		call_deferred("run_ai_turn")

func play_selected_cards() -> void:
	if state != GameState.PLAYER_TURN:
		return
	var hand: Array = players[PLAYER_INDEX]["hand"]
	var selection: Array = []
	for card_index in selected_card_indices:
		if card_index >= 0 and card_index < hand.size():
			selection.append(hand[card_index])
	if not GuandanRulesLib.can_play(selection, last_play, current_level_rank):
		show_feedback("Invalid selection.")
		return
	commit_play(PLAYER_INDEX, selection)

func pass_turn() -> void:
	if state != GameState.PLAYER_TURN:
		return
	if last_play.is_empty():
		show_feedback("You cannot pass while leading.")
		return
	if current_player_index == last_play_player_index:
		show_feedback("You are leading this trick.")
		return
	if not passed_player_indices.has(current_player_index):
		passed_player_indices.append(current_player_index)
	table_plays[current_player_index] = {"cards": [], "caption": "Pass", "passed": true}
	show_feedback("%s passes." % players[current_player_index]["name"])
	resolve_pass_or_advance()

func apply_hint() -> void:
	if state != GameState.PLAYER_TURN:
		return
	var hint: Array = AIPlayerLib.choose_play(players[PLAYER_INDEX]["hand"], last_play, current_level_rank)
	selected_card_indices.clear()
	for hint_card in hint:
		var index := find_card_index(players[PLAYER_INDEX]["hand"], hint_card)
		if index >= 0:
			selected_card_indices.append(index)
	if selected_card_indices.is_empty():
		show_feedback("No legal hint.")
	else:
		show_feedback("Hint selected.")
	render_table()

func run_ai_turn() -> void:
	if state != GameState.AI_TURN or current_player_index == PLAYER_INDEX:
		return
	var player := players[current_player_index]
	var choice: Array = AIPlayerLib.choose_play(player["hand"], last_play, current_level_rank)
	if choice.is_empty():
		if not passed_player_indices.has(current_player_index):
			passed_player_indices.append(current_player_index)
		table_plays[current_player_index] = {"cards": [], "caption": "Pass", "passed": true}
		show_feedback("%s passes." % player["name"])
		resolve_pass_or_advance()
		return
	commit_play(current_player_index, choice)

func commit_play(player_index: int, cards: Array) -> void:
	var analysis: Dictionary = GuandanRulesLib.analyze(cards, current_level_rank)
	if analysis.type == GuandanRulesLib.HandType.INVALID:
		show_feedback("That hand is not recognized.")
		return
	last_play = analysis
	last_play_player_index = player_index
	passed_player_indices.clear()
	center_caption = "%s played %d card(s)." % [players[player_index]["name"], cards.size()]
	table_plays[player_index] = {"cards": cards.duplicate(), "caption": center_caption, "passed": false}
	remove_cards_from_hand(player_index, cards)
	finish_player_if_empty(player_index)
	selected_card_indices.clear()
	show_feedback(center_caption)
	if not check_round_over():
		advance_turn()

func remove_cards_from_hand(player_index: int, cards: Array) -> void:
	var hand: Array = players[player_index]["hand"]
	for played_card in cards:
		var index := find_card_index(hand, played_card)
		if index >= 0:
			hand.remove_at(index)
	players[player_index]["hand"] = hand

func finish_player_if_empty(player_index: int) -> void:
	if players[player_index]["hand"].is_empty() and int(players[player_index]["finished_place"]) == 0:
		finished_order.append(player_index)
		players[player_index]["finished_place"] = finished_order.size()

func check_round_over() -> bool:
	if state == GameState.ROUND_OVER:
		return true
	if finished_order.size() >= 3:
		for i in range(players.size()):
			finish_player_if_empty(i)
			if not finished_order.has(i):
				finished_order.append(i)
				players[i]["finished_place"] = finished_order.size()
		show_round_result()
		return true
	return false

func show_round_result() -> void:
	state = GameState.ROUND_OVER
	var first := finished_order[0]
	var second := finished_order[1] if finished_order.size() > 1 else -1
	var us_win: bool = players[first]["team"] == TEAM_US and second >= 0 and players[second]["team"] == TEAM_US
	var lines: Array[String] = []
	lines.append("Round over")
	for i in range(finished_order.size()):
		lines.append("%d. %s" % [i + 1, players[finished_order[i]]["name"]])
	lines.append("Your team wins" if us_win else "AI team wins")
	result_label.text = "\n".join(lines)
	result_panel.visible = true
	render_table()

func resolve_pass_or_advance() -> void:
	if trick_should_clear():
		state = GameState.TRICK_CLEAR
		current_player_index = last_play_player_index
		last_play = {}
		last_play_player_index = -1
		passed_player_indices.clear()
		clear_table_plays()
		center_caption = "%s leads next." % players[current_player_index]["name"]
		state = GameState.PLAYER_TURN if current_player_index == PLAYER_INDEX else GameState.AI_TURN
		render_table()
		if state == GameState.AI_TURN:
			call_deferred("run_ai_turn")
		return
	advance_turn()

func trick_should_clear() -> bool:
	if last_play_player_index < 0:
		return false
	for i in range(players.size()):
		if i == last_play_player_index or is_player_finished(i):
			continue
		if not passed_player_indices.has(i):
			return false
	return true

func is_player_finished(player_index: int) -> bool:
	return int(players[player_index]["finished_place"]) > 0

func find_card_index(hand: Array, target: Dictionary) -> int:
	for i in range(hand.size()):
		if same_card(hand[i], target):
			return i
	return -1

func same_card(a: Dictionary, b: Dictionary) -> bool:
	return a["rank"] == b["rank"] and a["suit"] == b["suit"] and a["deck"] == b["deck"]

func render_table() -> void:
	level_label.text = "Level: %s" % current_level_rank
	turn_label.text = "Turn: %s" % players[current_player_index]["name"]
	team_label.text = "Team: You + North"
	play_button.disabled = state != GameState.PLAYER_TURN
	pass_button.disabled = state != GameState.PLAYER_TURN or last_play.is_empty()
	hint_button.disabled = state != GameState.PLAYER_TURN
	clear_children(bottom_hand_layer)
	clear_children(top_hand_layer)
	clear_children(left_hand_layer)
	clear_children(right_hand_layer)
	clear_children(center_play_layer)
	clear_children(bottom_play_layer)
	clear_children(top_play_layer)
	clear_children(left_play_layer)
	clear_children(right_play_layer)
	render_bottom_hand()
	render_ai_hand(top_hand_layer, 2, Vector2(386, 112), true)
	render_ai_hand(left_hand_layer, 1, Vector2(78, 224), false)
	render_ai_hand(right_hand_layer, 3, Vector2(968, 224), false)
	render_center_play()
	render_player_plays()

func render_bottom_hand() -> void:
	var hand: Array = players[PLAYER_INDEX]["hand"]
	var start_x: float = 576.0 - (max(0, hand.size() - 1) * CARD_SPACING + CARD_SIZE.x) / 2.0
	for i in range(hand.size()):
		var card_node := make_card_node(hand[i], i)
		card_node.position = Vector2(start_x + i * CARD_SPACING, 500.0)
		if selected_card_indices.has(i):
			card_node.position.y -= 22.0
		bottom_hand_layer.add_child(card_node)

func render_ai_hand(layer: Node2D, player_index: int, start: Vector2, horizontal: bool) -> void:
	var count: int = players[player_index]["hand"].size()
	var back := make_card_back(count)
	back.position = start
	layer.add_child(back)
	var label := Label.new()
	label.text = "%s  %d cards" % [players[player_index]["name"], count]
	label.position = start + (Vector2(0, -28) if horizontal else Vector2(-16, 86))
	layer.add_child(label)

func render_center_play() -> void:
	var label := Label.new()
	label.text = center_caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(400, 244)
	label.size = Vector2(360, 28)
	center_play_layer.add_child(label)

func render_player_plays() -> void:
	render_play_area(bottom_play_layer, table_plays[0], Vector2(416, 398))
	render_play_area(left_play_layer, table_plays[1], Vector2(190, 286))
	render_play_area(top_play_layer, table_plays[2], Vector2(416, 154))
	render_play_area(right_play_layer, table_plays[3], Vector2(730, 286))

func render_play_area(layer: Node2D, play_data: Dictionary, start: Vector2) -> void:
	var label := Label.new()
	label.text = str(play_data.get("caption", ""))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = start + Vector2(0, -24)
	label.size = Vector2(260, 22)
	layer.add_child(label)
	var cards: Array = play_data.get("cards", [])
	for i in range(cards.size()):
		var card := make_static_card(cards[i])
		card.position = start + Vector2(i * 34, 0)
		layer.add_child(card)

func clear_table_plays() -> void:
	table_plays = [
		{"cards": [], "caption": "", "passed": false},
		{"cards": [], "caption": "", "passed": false},
		{"cards": [], "caption": "", "passed": false},
		{"cards": [], "caption": "", "passed": false}
	]

func make_card_node(card: Dictionary, card_index: int) -> Control:
	var button := Button.new()
	button.custom_minimum_size = CARD_SIZE
	button.size = CARD_SIZE
	button.text = ""
	button.add_theme_stylebox_override("normal", make_card_style(Color(0.96, 0.93, 0.84), Color(0.82, 0.72, 0.52)))
	button.add_theme_stylebox_override("hover", make_card_style(Color(1.0, 0.96, 0.86), Color(0.95, 0.82, 0.42)))
	button.add_theme_stylebox_override("pressed", make_card_style(Color(0.91, 0.88, 0.78), Color(0.95, 0.72, 0.22)))
	button.add_child(make_card_face(card))
	button.pressed.connect(toggle_card_selection.bind(card_index))
	return button

func make_static_card(card: Dictionary) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = CARD_SIZE
	panel.size = CARD_SIZE
	panel.add_theme_stylebox_override("panel", make_card_style(Color(0.96, 0.93, 0.84), Color(0.82, 0.72, 0.52)))
	panel.add_child(make_card_face(card))
	return panel

func make_card_face(card: Dictionary) -> Control:
	var face := Control.new()
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.size = CARD_SIZE
	var rank_label := make_card_text_label(str(card["rank"]), card)
	rank_label.position = Vector2(5, 3)
	var suit_label := make_card_text_label(CardModelLib.suit_symbol(card), card)
	suit_label.position = Vector2(5, 24)
	suit_label.add_theme_font_size_override("font_size", 20)
	face.add_child(rank_label)
	face.add_child(suit_label)
	return face

func make_card_text_label(text: String, card: Dictionary) -> Label:
	var label := Label.new()
	label.text = text
	label.size = Vector2(CARD_SIZE.x - 10, 22)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	label.add_theme_color_override("font_color", Color(0.78, 0.05, 0.05) if CardModelLib.is_red(card) else Color(0.05, 0.05, 0.05))
	label.add_theme_font_size_override("font_size", 18)
	return label

func make_card_back(count: int) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = CARD_SIZE
	panel.size = CARD_SIZE
	panel.add_theme_stylebox_override("panel", make_card_style(Color(0.22, 0.12, 0.48), Color(0.74, 0.62, 0.32)))
	var label := Label.new()
	label.text = "%d" % count
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Color(0.98, 0.90, 0.62))
	panel.add_child(label)
	return panel

func make_card_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 4
	style.content_margin_right = 4
	return style

func toggle_card_selection(card_index: int) -> void:
	if state != GameState.PLAYER_TURN:
		return
	if selected_card_indices.has(card_index):
		selected_card_indices.erase(card_index)
	else:
		selected_card_indices.append(card_index)
	render_table()

func clear_children(node: Node) -> void:
	for child in node.get_children():
		child.queue_free()

func show_feedback(message: String) -> void:
	feedback_label.text = message

func _on_play_button_pressed() -> void:
	play_selected_cards()

func _on_pass_button_pressed() -> void:
	pass_turn()

func _on_hint_button_pressed() -> void:
	apply_hint()

func _on_restart_button_pressed() -> void:
	deal_new_round()
