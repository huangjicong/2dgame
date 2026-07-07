from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[1]


def read(path: str) -> str:
    return (ROOT / path).read_text(encoding="utf-8")


class StaticProjectTests(unittest.TestCase):
    def test_project_declares_main_scene(self) -> None:
        project = read("project.godot")

        self.assertIn('config/name="2D Game Collection"', project)
        self.assertIn('run/main_scene="res://games/kof_fighter/scenes/Main.tscn"', project)

    def test_project_points_to_kof_fighter_main_scene(self) -> None:
        project = read("project.godot")

        self.assertIn('run/main_scene="res://games/kof_fighter/scenes/Main.tscn"', project)

    def test_guandan_scene_and_scripts_exist(self) -> None:
        scene = read("games/guandan/scenes/Main.tscn")

        self.assertIn("res://games/guandan/scripts/main.gd", scene)
        self.assertIn("TableFelt", scene)
        self.assertIn("BottomHandLayer", scene)
        self.assertIn("CenterPlayLayer", scene)
        self.assertIn("PlayButton", scene)
        self.assertIn("PassButton", scene)
        self.assertIn("HintButton", scene)
        self.assertIn("RestartButton", scene)

        self.assertTrue((ROOT / "games/guandan/scripts/card_model.gd").exists())
        self.assertTrue((ROOT / "games/guandan/scripts/guandan_rules.gd").exists())
        self.assertTrue((ROOT / "games/guandan/scripts/ai_player.gd").exists())

    def test_guandan_card_model_api_exists(self) -> None:
        script = read("games/guandan/scripts/card_model.gd")

        self.assertIn("class_name CardModel", script)
        self.assertIn("const SUITS", script)
        self.assertIn("const RANKS", script)
        self.assertIn("static func build_deck() -> Array[Dictionary]", script)
        self.assertIn("static func rank_strength(rank: String, level_rank: String) -> int", script)
        self.assertIn("static func sort_cards(cards: Array, level_rank: String) -> Array", script)
        self.assertIn("static func card_label(card: Dictionary) -> String", script)

    def test_guandan_rules_api_exists(self) -> None:
        script = read("games/guandan/scripts/guandan_rules.gd")

        self.assertIn("class_name GuandanRules", script)
        self.assertIn("enum HandType", script)
        self.assertIn("static func analyze(cards: Array, level_rank: String) -> Dictionary", script)
        self.assertIn("static func can_play(selection: Array, last_play: Dictionary, level_rank: String) -> bool", script)
        self.assertIn("static func beats(candidate: Dictionary, current: Dictionary, level_rank: String) -> bool", script)
        self.assertIn("static func find_hint(hand: Array, last_play: Dictionary, level_rank: String) -> Array", script)

    def test_guandan_card_model_builds_two_decks(self) -> None:
        script = read("games/guandan/scripts/card_model.gd")

        self.assertIn('const JOKERS := ["BJ", "RJ"]', script)
        self.assertIn("for deck_index in range(2):", script)
        self.assertIn('deck.append({"suit": suit, "rank": rank, "deck": deck_index})', script)
        self.assertIn('deck.append({"suit": "J", "rank": joker, "deck": deck_index})', script)
        self.assertIn("return sorted", script)

    def test_guandan_card_model_uses_real_suit_symbols(self) -> None:
        script = read("games/guandan/scripts/card_model.gd")

        self.assertIn('"S": "♠"', script)
        self.assertIn('"H": "♥"', script)
        self.assertIn('"C": "♣"', script)
        self.assertIn('"D": "♦"', script)

    def test_guandan_rules_recognizes_core_hands(self) -> None:
        script = read("games/guandan/scripts/guandan_rules.gd")

        self.assertIn("static func is_straight(cards: Array, level_rank: String) -> bool", script)
        self.assertIn("static func is_pairs_run(cards: Array, level_rank: String) -> bool", script)
        self.assertIn("static func is_triples_run(cards: Array, level_rank: String) -> bool", script)
        self.assertIn("static func is_straight_flush(cards: Array, level_rank: String) -> bool", script)
        self.assertIn("static func count_by_rank(cards: Array) -> Dictionary", script)
        self.assertIn("HandType.TRIPLE_WITH_PAIR", script)
        self.assertIn("HandType.JOKER_BOMB", script)

    def test_guandan_rules_contains_comparison_and_hint_logic(self) -> None:
        script = read("games/guandan/scripts/guandan_rules.gd")

        self.assertIn("static func comparable_shape(candidate: Dictionary, current: Dictionary) -> bool", script)
        self.assertIn("static func bomb_strength(hand_data: Dictionary) -> int", script)
        self.assertIn("candidate.type == HandType.JOKER_BOMB", script)
        self.assertIn("candidate.type == HandType.STRAIGHT_FLUSH", script)
        self.assertIn("current.type == HandType.STRAIGHT_FLUSH", script)
        self.assertIn("candidate.main_strength > current.main_strength", script)
        self.assertIn("static func candidate_combinations(hand_cards: Array) -> Array", script)

    def test_guandan_ai_prefers_hints_and_avoids_bombs(self) -> None:
        script = read("games/guandan/scripts/ai_player.gd")

        self.assertIn("class_name AIPlayer", script)
        self.assertIn("static func choose_play(hand: Array, last_play: Dictionary, level_rank: String) -> Array", script)
        self.assertIn("GuandanRules.find_hint(hand, last_play, level_rank)", script)
        self.assertIn("static func choose_opening(hand: Array, level_rank: String) -> Array", script)

    def test_guandan_main_script_contains_game_loop(self) -> None:
        script = read("games/guandan/scripts/main.gd")

        self.assertIn("enum GameState { DEALING, PLAYER_TURN, AI_TURN, TRICK_CLEAR, ROUND_OVER }", script)
        self.assertIn("func deal_new_round() -> void", script)
        self.assertIn("func advance_turn() -> void", script)
        self.assertIn("func play_selected_cards() -> void", script)
        self.assertIn("func pass_turn() -> void", script)
        self.assertIn("func apply_hint() -> void", script)
        self.assertIn("func run_ai_turn() -> void", script)
        self.assertIn("func finish_player_if_empty(player_index: int) -> void", script)

    def test_guandan_scene_has_four_seats_and_action_hud(self) -> None:
        scene = read("games/guandan/scenes/Main.tscn")

        for node_name in [
            "BottomSeat", "TopSeat", "LeftSeat", "RightSeat",
            "BottomHandLayer", "TopHandLayer", "LeftHandLayer", "RightHandLayer",
            "BottomPlayLayer", "TopPlayLayer", "LeftPlayLayer", "RightPlayLayer",
            "LevelLabel", "TurnLabel", "TeamLabel", "ResultPanel", "ResultLabel"
        ]:
            self.assertIn(node_name, scene)

    def test_guandan_main_script_manages_turns_and_ui(self) -> None:
        script = read("games/guandan/scripts/main.gd")

        for text in [
            "var players: Array[Dictionary]",
            "var current_player_index := 0",
            "var current_level_rank := \"2\"",
            "var last_play := {}",
            "var last_play_player_index := -1",
            "var passed_player_indices: Array[int]",
            "var finished_order: Array[int]",
            "var selected_card_indices: Array[int]",
            "var table_plays: Array[Dictionary]",
            "func create_players() -> void",
            "func render_table() -> void",
            "func render_bottom_hand() -> void",
            "func render_player_plays() -> void",
            "func render_play_area(layer: Node2D, play_data: Dictionary, start: Vector2) -> void",
            "func clear_table_plays() -> void",
            "func toggle_card_selection(card_index: int) -> void",
            "func commit_play(player_index: int, cards: Array) -> void",
            "func remove_cards_from_hand(player_index: int, cards: Array) -> void",
            "func check_round_over() -> bool",
            "func show_round_result() -> void"
        ]:
            self.assertIn(text, script)

    def test_guandan_has_feedback_and_card_style_hooks(self) -> None:
        scene = read("games/guandan/scenes/Main.tscn")
        script = read("games/guandan/scripts/main.gd")

        self.assertIn("FeedbackLabel", scene)
        self.assertIn("func show_feedback(message: String) -> void", script)
        self.assertIn("func make_card_node(card: Dictionary, card_index: int) -> Control", script)
        self.assertIn("func make_card_back(count: int) -> Control", script)
        self.assertIn("classic online card room", script)

    def test_guandan_card_faces_stack_rank_above_suit(self) -> None:
        script = read("games/guandan/scripts/main.gd")

        self.assertIn("func make_card_face(card: Dictionary) -> Control", script)
        self.assertIn("var rank_label := make_card_text_label(str(card[\"rank\"]), card)", script)
        self.assertIn("rank_label.position = Vector2(5, 3)", script)
        self.assertIn("var suit_label := make_card_text_label(CardModelLib.suit_symbol(card), card)", script)
        self.assertIn("suit_label.position = Vector2(5, 24)", script)
        self.assertIn("label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT", script)
        self.assertIn("label.vertical_alignment = VERTICAL_ALIGNMENT_TOP", script)
        self.assertIn("button.text = \"\"", script)

    def test_main_scene_references_required_scripts_and_overlays(self) -> None:
        scene = read("games/star_typing_adventure/scenes/Main.tscn")

        self.assertIn("res://games/star_typing_adventure/scripts/main.gd", scene)
        self.assertIn("StartPanel", scene)
        self.assertIn("ResultsPanel", scene)
        self.assertIn("PlayField", scene)

    def test_falling_word_scene_references_script(self) -> None:
        scene = read("games/star_typing_adventure/scenes/FallingWord.tscn")

        self.assertIn("res://games/star_typing_adventure/scripts/falling_word.gd", scene)
        self.assertIn("WordLabel", scene)
        self.assertIn("StarShape", scene)

    def test_word_bank_exposes_difficulty_helpers(self) -> None:
        script = read("games/star_typing_adventure/scripts/word_bank.gd")

        self.assertIn("static func pick_target(score: int) -> String", script)
        self.assertIn("static func pick_letter() -> String", script)
        self.assertIn("static func get_spawn_interval(score: int) -> float", script)
        self.assertIn("static func get_fall_speed(score: int) -> float", script)
        self.assertIn("static func get_max_targets(score: int) -> int", script)
        self.assertIn("LETTERS", script)
        self.assertIn("SHORT_WORDS", script)
        self.assertIn("COMMON_WORDS", script)

    def test_falling_word_exposes_matching_and_resolution_api(self) -> None:
        script = read("games/star_typing_adventure/scripts/falling_word.gd")

        self.assertIn("class_name FallingWord", script)
        self.assertIn("signal collected(node: FallingWord)", script)
        self.assertIn("signal missed(node: FallingWord)", script)
        self.assertIn("func setup(target_text: String, fall_speed: float, play_bottom: float) -> void", script)
        self.assertIn("func matches_prefix(input_text: String) -> bool", script)
        self.assertIn("func is_complete_match(input_text: String) -> bool", script)
        self.assertIn("func collect() -> void", script)

    def test_main_script_contains_gameplay_loop(self) -> None:
        script = read("games/star_typing_adventure/scripts/main.gd")

        self.assertIn("enum GameState { START, PLAYING, RESULTS }", script)
        self.assertIn("enum PracticeMode { LETTERS, MIXED }", script)
        self.assertIn("func _unhandled_input(event: InputEvent) -> void", script)
        self.assertIn("func spawn_target() -> void", script)
        self.assertIn("func evaluate_input() -> void", script)
        self.assertIn("func finish_round() -> void", script)
        self.assertIn("func play_success_sound() -> void", script)
        self.assertIn("func build_celebration_stream() -> AudioStreamWAV", script)
        self.assertIn("WordBank.pick_target(score)", script)
        self.assertIn("WordBank.pick_letter()", script)

    def test_main_scene_has_mode_buttons_and_audio_player(self) -> None:
        scene = read("games/star_typing_adventure/scenes/Main.tscn")

        self.assertIn("LettersButton", scene)
        self.assertIn("WordsButton", scene)
        self.assertIn("Letters", scene)
        self.assertIn("Words", scene)
        self.assertIn("SuccessAudioPlayer", scene)

    def test_shared_root_exists_for_future_games(self) -> None:
        self.assertTrue((ROOT / "shared/scenes/.gitkeep").exists())
        self.assertTrue((ROOT / "shared/scripts/.gitkeep").exists())
        self.assertTrue((ROOT / "shared/assets/.gitkeep").exists())

    def test_number_munch_runner_scene_and_scripts_exist(self) -> None:
        main_scene = read("games/number_munch_runner/scenes/Main.tscn")
        item_scene = read("games/number_munch_runner/scenes/NumberItem.tscn")

        self.assertIn("res://games/number_munch_runner/scripts/main.gd", main_scene)
        self.assertIn("StartPanel", main_scene)
        self.assertIn("ResultsPanel", main_scene)
        self.assertIn("PlayerBody", main_scene)
        self.assertIn("LaneLayer", main_scene)
        self.assertIn("RoadSurface", main_scene)
        self.assertIn("LaneLeftEdge", main_scene)
        self.assertIn("LaneRightEdge", main_scene)
        self.assertIn("LaneCenterLeft", main_scene)
        self.assertIn("LaneCenterRight", main_scene)
        self.assertIn("res://games/number_munch_runner/scripts/number_item.gd", item_scene)
        self.assertIn("ValueLabel", item_scene)

    def test_number_munch_runner_main_script_contains_runner_loop(self) -> None:
        script = read("games/number_munch_runner/scripts/main.gd")

        self.assertIn("enum GameState { START, PLAYING, RESULTS }", script)
        self.assertIn("func _unhandled_input(event: InputEvent) -> void", script)
        self.assertIn("func move_player(direction: int) -> void", script)
        self.assertIn("func spawn_item() -> void", script)
        self.assertIn("func resolve_item(item: Node2D) -> void", script)
        self.assertIn("const LANE_PATHS: Array[Array]", script)
        self.assertIn("item.advance(delta, LANE_PATHS)", script)
        self.assertIn("player_value += item.value", script)
        self.assertIn("hearts -= 1", script)

    def test_number_item_script_contains_pseudo_3d_motion(self) -> None:
        script = read("games/number_munch_runner/scripts/number_item.gd")

        self.assertIn("func setup(item_value: int, item_lane: int, item_speed: float) -> void", script)
        self.assertIn("func advance(delta: float, lane_paths: Array[Array]) -> bool", script)
        self.assertIn("func is_ready_to_resolve() -> bool", script)
        self.assertIn("var path: Array = lane_paths[lane]", script)
        self.assertIn("position = start.lerp(end, eased)", script)
        self.assertIn("scale = Vector2.ONE * visual_scale", script)

    def test_mini_football_scene_and_script_exist(self) -> None:
        scene = read("games/mini_football/scenes/Main.tscn")

        self.assertIn("res://games/mini_football/scripts/main.gd", scene)
        self.assertIn("Pitch", scene)
        self.assertIn("CenterLine", scene)
        self.assertIn("PlayerBody", scene)
        self.assertIn("OpponentBody", scene)
        self.assertIn("Ball", scene)
        self.assertIn("LeftGoalMouth", scene)
        self.assertIn("RightGoalMouth", scene)
        self.assertIn("ScoreLabel", scene)
        self.assertIn("TimerLabel", scene)
        self.assertIn("StatusLabel", scene)
        self.assertIn("ResultPanel", scene)

    def test_mini_football_main_script_contains_match_loop(self) -> None:
        script = read("games/mini_football/scripts/main.gd")

        for text in [
            "enum MatchState { READY, PLAYING, GOAL_PAUSE, FINISHED }",
            "const MATCH_DURATION := 90.0",
            "const WINNING_SCORE := 3",
            "func start_match() -> void",
            "func reset_after_goal(scoring_side: int) -> void",
            "func finish_match() -> void",
            "func update_match(delta: float) -> void",
            "func update_player(delta: float) -> void",
            "func update_opponent(delta: float) -> void",
            "func update_ball(delta: float) -> void",
            "func shoot_ball(direction: Vector2, power: float) -> void",
            "func check_goal() -> int",
            "func update_hud() -> void",
            "Input.is_key_pressed(KEY_W)",
            "Input.is_key_pressed(KEY_A)",
            "Input.is_key_pressed(KEY_S)",
            "Input.is_key_pressed(KEY_D)",
            "event.keycode == KEY_SPACE",
            "event.keycode == KEY_R",
        ]:
            self.assertIn(text, script)

    def test_mini_football_player_two_controls_and_ball_physics_hooks_exist(self) -> None:
        script = read("games/mini_football/scripts/main.gd")

        for text in [
            "var player_score := 0",
            "var opponent_score := 0",
            "var match_time_left := MATCH_DURATION",
            "var ball_velocity := Vector2.ZERO",
            "var opponent_tackle_cooldown := 0.0",
            "var last_opponent_direction := Vector2.LEFT",
            "const PLAYER_GOAL := Vector2(116.0, 324.0)",
            "const OPPONENT_GOAL := Vector2(1036.0, 324.0)",
            "const BALL_FRICTION := 0.985",
            "const DRIBBLE_DISTANCE := 62.0",
            "const PLAYER_SHOOT_POWER := 820.0",
            "const OPPONENT_SHOOT_POWER := 700.0",
            "Input.is_key_pressed(KEY_UP)",
            "Input.is_key_pressed(KEY_LEFT)",
            "Input.is_key_pressed(KEY_DOWN)",
            "Input.is_key_pressed(KEY_RIGHT)",
            "event.keycode == KEY_ENTER",
            "event.keycode == KEY_SLASH",
            "func try_opponent_tackle() -> void",
            "shoot_ball_from(opponent_center(), direction, OPPONENT_SHOOT_POWER)",
            "ball_velocity *= pow(BALL_FRICTION, delta * 60.0)",
            "player_score += 1",
            "opponent_score += 1",
        ]:
            self.assertIn(text, script)

    def test_mini_football_contains_manual_tackle(self) -> None:
        script = read("games/mini_football/scripts/main.gd")

        for text in [
            "const TACKLE_DISTANCE := 78.0",
            "const TACKLE_COOLDOWN := 0.45",
            "var tackle_cooldown := 0.0",
            "event.keycode == KEY_E",
            "func try_tackle() -> void",
            "func shoot_ball_from(shooter_center: Vector2, direction: Vector2, power: float) -> void",
            "player_center().distance_to(opponent_center()) <= TACKLE_DISTANCE",
            "player_center().distance_to(ball_center()) <= TACKLE_DISTANCE",
            "ball.position = clamp_ball_position(player_center() + last_player_direction * 44.0)",
            "ball_velocity = last_player_direction * 260.0",
            "status_label.text = \"Tackle won!\"",
            "P1 WASD/E/Space | P2 Arrows///Enter | R restart",
        ]:
            self.assertIn(text, script)

    def test_mini_football_scene_copy_describes_local_1v1(self) -> None:
        scene = read("games/mini_football/scenes/Main.tscn")
        script = read("games/mini_football/scripts/main.gd")

        for text in [
            "P1 0 : 0 P2",
            "Local 1V1",
            "First to 3 goals wins.",
        ]:
            self.assertIn(text, scene)
        for text in [
            'score_label.text = "P1 %d : %d P2" % [player_score, opponent_score]',
            'result_score_label.text = "P1 %d : %d P2" % [player_score, opponent_score]',
            'status_label.text = "P2 scores. Next kickoff."',
            'result_title_label.text = "P1 Wins!"',
            'result_title_label.text = "P2 Wins!"',
        ]:
            self.assertIn(text, script)

    def test_mini_football_contains_player_collision_detection(self) -> None:
        script = read("games/mini_football/scripts/main.gd")

        for text in [
            "const ACTOR_COLLISION_RADIUS := 30.0",
            "const CONTACT_BALL_RELEASE_SPEED := 180.0",
            "resolve_actor_collision()",
            "func resolve_actor_collision() -> void",
            "var delta_between_players := opponent_center() - player_center()",
            "var minimum_distance := ACTOR_COLLISION_RADIUS * 2.0",
            "var overlap := minimum_distance - distance",
            "player_body.position -= push",
            "opponent_body.position += push",
            "player_body.position = clamp_actor_position(player_body.position)",
            "opponent_body.position = clamp_actor_position(opponent_body.position)",
            "func release_ball_on_contact(collision_direction: Vector2) -> void",
            "player_center().distance_to(ball_center()) <= DRIBBLE_DISTANCE",
            "opponent_center().distance_to(ball_center()) <= DRIBBLE_DISTANCE",
            "ball_velocity = collision_direction * CONTACT_BALL_RELEASE_SPEED",
        ]:
            self.assertIn(text, script)

    def test_mini_football_contains_sound_effects(self) -> None:
        scene = read("games/mini_football/scenes/Main.tscn")
        script = read("games/mini_football/scripts/main.gd")

        self.assertIn("SfxPlayer", scene)
        for text in [
            "@onready var sfx_player: AudioStreamPlayer = %SfxPlayer",
            "var shoot_stream: AudioStreamWAV",
            "var tackle_stream: AudioStreamWAV",
            "var goal_stream: AudioStreamWAV",
            "var finish_stream: AudioStreamWAV",
            "var button_stream: AudioStreamWAV",
            "func setup_audio() -> void",
            "shoot_stream = build_tone_stream(150.0, 0.12, 0.32)",
            "tackle_stream = build_tone_stream(320.0, 0.09, 0.28)",
            "goal_stream = build_rising_stream()",
            "finish_stream = build_finish_stream()",
            "button_stream = build_tone_stream(620.0, 0.06, 0.18)",
            "func play_sfx(stream: AudioStreamWAV) -> void",
            "func build_tone_stream(frequency: float, duration: float, volume: float) -> AudioStreamWAV",
            "func build_rising_stream() -> AudioStreamWAV",
            "func build_finish_stream() -> AudioStreamWAV",
            "play_sfx(shoot_stream)",
            "play_sfx(tackle_stream)",
            "play_sfx(goal_stream)",
            "play_sfx(finish_stream)",
            "play_sfx(button_stream)",
        ]:
            self.assertIn(text, script)

    def test_mini_football_contains_penalty_shootout_mode(self) -> None:
        scene = read("games/mini_football/scenes/Main.tscn")
        script = read("games/mini_football/scripts/main.gd")

        for text in [
            "MatchButton",
            "PenaltyButton",
            "1V1 Match",
            "Penalty Shootout",
            "PowerBar",
            "GoalkeeperBody",
        ]:
            self.assertIn(text, scene)
        for text in [
            "enum GameMode { MATCH, PENALTY }",
            "enum PenaltyState { AIMING, BALL_MOVING, ROUND_PAUSE, SHOOTOUT_OVER }",
            "const PENALTY_SHOTS := 5",
            "const PENALTY_POWER_MIN := 520.0",
            "const PENALTY_POWER_MAX := 980.0",
            "const PENALTY_BALL_START := Vector2(564.0, 486.0)",
            "const GOALKEEPER_START := Vector2(540.0, 112.0)",
            "var game_mode: GameMode = GameMode.MATCH",
            "var penalty_state: PenaltyState = PenaltyState.AIMING",
            "var penalty_score := 0",
            "var penalty_shots_taken := 0",
            "var penalty_power := 0.0",
            "var penalty_power_direction := 1.0",
            "var penalty_aim := 0.0",
            "var goalkeeper_target := GOALKEEPER_START",
            "func start_penalty_shootout() -> void",
            "func update_penalty(delta: float) -> void",
            "func update_penalty_aim() -> void",
            "func take_penalty_shot() -> void",
            "func resolve_penalty_shot() -> void",
            "func reset_penalty_round() -> void",
            "func finish_penalty_shootout() -> void",
            "Input.is_key_pressed(KEY_A)",
            "Input.is_key_pressed(KEY_D)",
            "Input.is_key_pressed(KEY_LEFT)",
            "Input.is_key_pressed(KEY_RIGHT)",
            "event.keycode == KEY_SPACE and game_mode == GameMode.PENALTY",
            "goalkeeper_target = GOALKEEPER_START + Vector2(keeper_guess * 130.0, 0.0)",
            "penalty_score += 1",
            "penalty_shots_taken += 1",
            "penalty_shots_taken >= PENALTY_SHOTS",
            "power_bar.value = penalty_power * 100.0",
        ]:
            self.assertIn(text, script)

    def test_mini_football_ball_is_round_and_rolls(self) -> None:
        scene = read("games/mini_football/scenes/Main.tscn")
        main_script = read("games/mini_football/scripts/main.gd")
        ball_script = read("games/mini_football/scripts/soccer_ball.gd")

        self.assertIn("res://games/mini_football/scripts/soccer_ball.gd", scene)
        self.assertIn('[node name="Ball" type="Node2D" parent="."]', scene)
        self.assertIn("@onready var ball: Node2D = %Ball", main_script)
        self.assertIn('ball.call("set_roll_from_velocity", ball_velocity, delta)', main_script)
        self.assertIn('func ball_radius() -> float:', main_script)
        for text in [
            "class_name SoccerBall",
            "extends Node2D",
            "var visual_radius := 14.0",
            "var roll_angle := 0.0",
            "func set_roll_from_velocity(velocity: Vector2, delta: float) -> void",
            "roll_angle += velocity.length() * delta / maxf(visual_radius, 1.0)",
            "rotation = roll_angle",
            "func _draw() -> void",
            "draw_circle(Vector2.ZERO, visual_radius, Color(0.96, 0.96, 0.9, 1.0))",
            "draw_circle(Vector2.ZERO, visual_radius * 0.34, Color(0.05, 0.05, 0.06, 1.0))",
            "draw_arc(Vector2.ZERO, visual_radius * 0.72",
        ]:
            self.assertIn(text, ball_script)

    def test_stickman_brawler_asset_source_is_documented(self) -> None:
        asset_note = read("games/stickman_brawler/assets/ASSET_SOURCE.md")

        self.assertIn("Animated Stick Figure Character 2D Free CC0", asset_note)
        self.assertIn("https://opengameart.org/content/animated-stick-figure-character-2d-free-cc0", asset_note)
        self.assertIn("CC0", asset_note)
        self.assertTrue((ROOT / "games/stickman_brawler/assets/stickman_placeholder.svg").exists())

    def test_stickman_brawler_background_and_sfx_sources_are_documented(self) -> None:
        asset_note = read("games/stickman_brawler/assets/ASSET_SOURCE.md")

        self.assertIn("2D City backgrounds", asset_note)
        self.assertIn("https://opengameart.org/content/2d-city-backgrounds", asset_note)
        self.assertIn("music/punch/qubodupPunch01.ogg", asset_note)
        self.assertIn("https://opengameart.org/content/punch", asset_note)
        self.assertIn("Swish - bamboo stick weapon swhoshes", asset_note)
        self.assertIn("https://opengameart.org/content/swish-bamboo-stick-weapon-swhoshes", asset_note)
        self.assertIn("music/swish/swosh-01.ogg", asset_note)
        self.assertTrue((ROOT / "games/stickman_brawler/assets/stage/cartoon_city/backgrnd.png").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/stage/cartoon_city/backgrnd_480x600.png").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/stage/cartoon_city/backgrnd-2.png").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/music/punch/qubodupPunch01.ogg").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/music/punch/qubodupPunch02.ogg").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/music/punch/qubodupPunch03.ogg").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/music/swish/swosh-01.ogg").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/music/swish/swosh-02.ogg").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/music/swish/swosh-03.ogg").exists())

    def test_stickman_brawler_music_source_is_documented(self) -> None:
        asset_note = read("games/stickman_brawler/assets/ASSET_SOURCE.md")

        self.assertIn("Fast fight / battle music (looped)", asset_note)
        self.assertIn("https://opengameart.org/content/fast-fight-battle-music-looped", asset_note)
        self.assertIn("fight_looped.wav", asset_note)
        self.assertIn("fight_looped.ogg", asset_note)
        self.assertIn("Short Loops Background Music Pack", asset_note)
        self.assertIn("https://opengameart.org/content/short-loops-background-music-pack", asset_note)
        self.assertIn("swinging_sweet.ogg", asset_note)
        self.assertIn("Beat 'Em Up Jazz Club", asset_note)
        self.assertIn("https://opengameart.org/content/beat-em-up-jazz-club", asset_note)
        self.assertIn("beatemup_jazz_club.ogg", asset_note)
        self.assertTrue((ROOT / "games/stickman_brawler/assets/music/fight_looped.wav").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/music/fight_looped.wav.import").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/music/fight_looped.ogg").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/music/fight_looped.ogg.import").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/music/swinging_sweet.ogg").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/music/swinging_sweet.ogg.import").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/music/beatemup_jazz_club.ogg").exists())
        self.assertTrue((ROOT / "games/stickman_brawler/assets/music/beatemup_jazz_club.ogg.import").exists())

    def test_stickman_fighter_exposes_combat_api(self) -> None:
        script = read("games/stickman_brawler/scripts/fighter.gd")

        for text in [
            "class_name StickmanFighter",
            "signal damaged(amount: int)",
            "signal died(fighter: StickmanFighter)",
            "signal attack_started(attack_name: String, range_value: float, attack_origin_value: Vector2, facing_value: float)",
            "signal attack_finished(attack_name: String)",
            "const ANIMATIONS",
            "func setup_fighter(is_player_controlled: bool, max_health_value: int, move_speed_value: float, damage_multiplier_value: float) -> void",
            "func request_move(direction: float) -> void",
            "func request_jump() -> void",
            "func request_light_attack() -> void",
            "func request_heavy_attack() -> void",
            "func receive_hit(amount: int, knockback: Vector2, knockdown_probability: float = 0.0) -> void",
            "func is_alive() -> bool",
            "func can_accept_input() -> bool",
            "func set_facing_from_target(target_x: float) -> void",
            "func apply_attack_to(target: StickmanFighter) -> void"
        ]:
            self.assertIn(text, script)

    def test_stickman_fighter_drives_visible_pose_animation(self) -> None:
        fighter_script = read("games/stickman_brawler/scripts/fighter.gd")
        pose_script = read("games/stickman_brawler/scripts/pose_animator.gd")
        scene = read("games/stickman_brawler/scenes/Main.tscn")

        self.assertIn("res://games/stickman_brawler/scripts/pose_animator.gd", scene)
        self.assertIn('[node name="PoseAnimator" type="Node2D" parent="Player"]', scene)
        for text in [
            "@onready var pose_animator: StickmanPoseAnimator = get_node_or_null(\"PoseAnimator\")",
            "pose_animator.set_pose(animation_key, facing, velocity, attack_timer)",
            "class_name StickmanPoseAnimator",
            "func set_pose(pose_name: String, facing: float, velocity: Vector2, attack_time_left: float) -> void",
            "func apply_run_pose(time: float) -> void",
            "func apply_light_attack_pose(progress: float) -> void",
            "func apply_heavy_attack_pose(progress: float) -> void",
            "func apply_air_attack_pose(progress: float) -> void",
            "func apply_hurt_pose() -> void",
            "func apply_death_pose() -> void",
        ]:
            self.assertIn(text, fighter_script + pose_script)

    def test_stickman_fighter_uses_open_game_art_png_frames(self) -> None:
        script = read("games/stickman_brawler/scripts/fighter.gd")

        expected_frames = [
            "fighter_Idle_0001.png",
            "fighter_run_0017.png",
            "fighter_jump_0043.png",
            "fighter_hit_0048.png",
            "fighter_death_0052.png",
            "fighter_combo_0064.png",
            "fighter_air_attack_0062.png",
        ]
        for frame in expected_frames:
            self.assertTrue((ROOT / "games/stickman_brawler/assets/fighter" / frame).exists())

        for text in [
            "const SPRITE_FRAME_DIR := \"res://games/stickman_brawler/assets/fighter/\"",
            "const SPRITE_ANIMATION_FRAMES",
            "func load_sprite_pack() -> void",
            "func build_animation(frames: SpriteFrames, animation_name: String, frame_names: Array, speed: float, loops: bool) -> void",
            "SPRITE_ANIMATION_FRAMES[\"idle\"]",
            "SPRITE_ANIMATION_FRAMES[\"run\"]",
            "SPRITE_ANIMATION_FRAMES[\"attack_light\"]",
            "SPRITE_ANIMATION_FRAMES[\"attack_heavy\"]",
            "SPRITE_ANIMATION_FRAMES[\"attack_air\"]",
            "SPRITE_ANIMATION_FRAMES[\"hurt\"]",
            "SPRITE_ANIMATION_FRAMES[\"death\"]",
            "sprite.sprite_frames = frames",
            "sprite.visible = true",
            "pose_animator.visible = false",
            "Image.load_from_file(ProjectSettings.globalize_path(SPRITE_FRAME_DIR + frame_name))",
            "ImageTexture.create_from_image(image)",
        ]:
            self.assertIn(text, script)

    def test_stickman_combat_has_knockback_knockdown_and_facing(self) -> None:
        fighter_script = read("games/stickman_brawler/scripts/fighter.gd")
        ai_script = read("games/stickman_brawler/scripts/enemy_ai.gd")

        for text in [
            "signal knocked_down(fighter: StickmanFighter)",
            "const KNOCKDOWN_RECOVERY_DURATION := 1.15",
            "var knockdown_timer := 0.0",
            "var knockdown_chance := 0.0",
            "var knockdown_recovery_velocity := Vector2.ZERO",
            "var last_input_direction := 1.0",
            "func request_light_attack() -> void",
            "face_attack_direction()",
            "get_weapon_attack_stat(\"light_damage\", 14)",
            "get_weapon_attack_stat(\"light_range\", 76.0)",
            "get_weapon_attack_stat(\"light_knockback\", Vector2(360.0, -70.0))",
            "get_weapon_attack_stat(\"heavy_damage\", 24)",
            "get_weapon_attack_stat(\"heavy_range\", 92.0)",
            "get_weapon_attack_stat(\"heavy_knockback\", Vector2(620.0, -115.0))",
            "get_weapon_attack_stat(\"air_damage\", 18)",
            "get_weapon_attack_stat(\"air_range\", 72.0)",
            "get_weapon_attack_stat(\"air_knockback\", Vector2(440.0, 130.0))",
            "func receive_hit(amount: int, knockback: Vector2, knockdown_probability: float = 0.0) -> void",
            "if health > 0 and randf() < knockdown_probability:",
            "enter_launch(knockback)",
            "func enter_knockdown(knockback: Vector2) -> void",
            "func enter_launch(knockback: Vector2) -> void:",
            "func recover_from_knockdown() -> void",
            "func is_knocked_down() -> bool",
            "func face_attack_direction() -> void",
            "target.receive_hit(roundi(float(attack_damage) * damage_multiplier), attack_knockback, knockdown_chance)",
        ]:
            self.assertIn(text, fighter_script)

        for text in [
            "enum AIState { IDLE, CHASE, ATTACK, STUNNED, KNOCKED_DOWN, DEAD }",
            "if fighter.is_knocked_down():",
            "state = AIState.KNOCKED_DOWN",
        ]:
            self.assertIn(text, ai_script)

    def test_stickman_knockdown_launches_and_wall_bounces(self) -> None:
        script = read("games/stickman_brawler/scripts/fighter.gd")

        for text in [
            "const LAUNCH_GRAVITY_SCALE := 0.86",
            "const WALL_BOUNCE_DAMPING := 0.58",
            "const WALL_BOUNCE_MIN_SPEED := 160.0",
            "var launched := false",
            "var launch_velocity := Vector2.ZERO",
            "func enter_launch(knockback: Vector2) -> void:",
            "launched = true",
            "launch_velocity = Vector2(knockback.x, minf(knockback.y, -420.0))",
            "hit_stun_timer = KNOCKDOWN_RECOVERY_DURATION",
            "func update_launch(delta: float) -> void:",
            "launch_velocity.y += GRAVITY * LAUNCH_GRAVITY_SCALE * delta",
            "velocity = launch_velocity",
            "apply_wall_bounce()",
            "if is_on_floorish() and launch_velocity.y >= 0.0:",
            "enter_knockdown(Vector2(launch_velocity.x, 0.0))",
            "func apply_wall_bounce() -> void:",
            "if global_position.x <= FLOOR_STAGE_LEFT or global_position.x >= FLOOR_STAGE_RIGHT:",
            "launch_velocity.x = -launch_velocity.x * WALL_BOUNCE_DAMPING",
            "if absf(launch_velocity.x) < WALL_BOUNCE_MIN_SPEED:",
            "launch_velocity.x = 0.0",
            "elif health > 0 and randf() < knockdown_probability:",
            "enter_launch(knockback)",
        ]:
            self.assertIn(text, script)

    def test_stickman_knockdown_state_blocks_extra_damage(self) -> None:
        script = read("games/stickman_brawler/scripts/fighter.gd")

        for text in [
            "if dead or invulnerable_timer > 0.0 or launched or is_knocked_down():",
            "invulnerable_timer = maxf(invulnerable_timer, KNOCKDOWN_RECOVERY_DURATION)",
            "invulnerable_timer = maxf(invulnerable_timer, 0.35)",
        ]:
            self.assertIn(text, script)

    def test_stickman_enemy_ground_attacks_only_hit_player_near_landing(self) -> None:
        script = read("games/stickman_brawler/scripts/fighter.gd")

        for text in [
            "const AIRBORNE_GROUND_ATTACK_HIT_MARGIN := 95.0",
            "if not is_player and target.is_player and current_attack_name != \"attack_air\" and not can_ground_attack_hit_target(target):",
            "return",
            "func can_ground_attack_hit_target(target: StickmanFighter) -> bool:",
            "if target.is_on_floorish():",
            "return true",
            "if target.velocity.y < 0.0:",
            "return false",
            "return target.global_position.y >= FLOOR_Y - AIRBORNE_GROUND_ATTACK_HIT_MARGIN",
        ]:
            self.assertIn(text, script)

    def test_stickman_player_has_double_jump_and_no_hit_stun_on_damage(self) -> None:
        script = read("games/stickman_brawler/scripts/fighter.gd")

        for text in [
            "const PLAYER_MAX_JUMPS := 2",
            "const ENEMY_MAX_JUMPS := 1",
            "var jumps_remaining := PLAYER_MAX_JUMPS",
            "var was_floorish := true",
            "func max_jump_count() -> int:",
            "return PLAYER_MAX_JUMPS if is_player else ENEMY_MAX_JUMPS",
            "jumps_remaining = max_jump_count()",
            "if can_accept_input() and jumps_remaining > 0:",
            "jumps_remaining -= 1",
            "was_floorish = false",
            "if is_player:",
            "hit_stun_timer = 0.0",
            "else:",
            "hit_stun_timer = HIT_STUN_DURATION",
        ]:
            self.assertIn(text, script)

    def test_stickman_player_attack_startup_can_turn(self) -> None:
        fighter_script = read("games/stickman_brawler/scripts/fighter.gd")
        main_script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            "func request_attack_turn(direction: float) -> void:",
            "if not attack_can_turn():",
            "facing = signf(direction)",
            "last_input_direction = facing",
            "apply_facing()",
            "func attack_can_turn() -> bool:",
            "return attack_timer > 0.0 and not attack_has_landed",
        ]:
            self.assertIn(text, fighter_script)
        self.assertIn("player.request_attack_turn(direction)", main_script)

    def test_stickman_player_has_dash_roll_stamina_and_iframes(self) -> None:
        fighter_script = read("games/stickman_brawler/scripts/fighter.gd")
        main_script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            "const PLAYER_MAX_STAMINA := 100.0",
            "const DASH_STAMINA_COST := 34.0",
            "const STAMINA_REGEN_RATE := 42.0",
            "const DASH_SPEED := 760.0",
            "const DASH_DURATION := 0.18",
            "const DASH_INVULNERABLE_DURATION := 0.26",
            "var stamina := PLAYER_MAX_STAMINA",
            "var dash_timer := 0.0",
            "func request_dash(direction: float) -> void:",
            "if not is_player or not can_start_dash():",
            "stamina -= DASH_STAMINA_COST",
            "dash_timer = DASH_DURATION",
            "invulnerable_timer = maxf(invulnerable_timer, DASH_INVULNERABLE_DURATION)",
            "velocity.x = dash_direction * DASH_SPEED",
            "func can_start_dash() -> bool:",
            "return is_alive() and not is_knocked_down() and attack_timer <= 0.0 and dash_timer <= 0.0 and stamina >= DASH_STAMINA_COST",
            "func update_stamina(delta: float) -> void:",
            "stamina = minf(PLAYER_MAX_STAMINA, stamina + STAMINA_REGEN_RATE * delta)",
            "if dash_timer > 0.0:",
            "dash_timer = maxf(0.0, dash_timer - delta)",
        ]:
            self.assertIn(text, fighter_script)
        for text in [
            "var dash_pressed := Input.is_key_pressed(KEY_L) or Input.is_key_pressed(KEY_SHIFT)",
            "if dash_pressed:",
            "player.request_dash(direction)",
        ]:
            self.assertIn(text, main_script)

    def test_stickman_player_attacks_can_hit_multiple_targets(self) -> None:
        script = read("games/stickman_brawler/scripts/fighter.gd")

        for text in [
            "var attack_max_targets := 1",
            "var attack_hit_targets: Array[StickmanFighter] = []",
            "get_weapon_attack_stat(\"light_targets\", 2)",
            "get_weapon_attack_stat(\"heavy_targets\", 3)",
            "get_weapon_attack_stat(\"air_targets\", 2)",
            "func start_attack(attack_name: String, damage_value: int, range_value: float, duration: float, active_duration: float, knockback: Vector2, knockdown_probability: float, max_targets: int) -> void",
            "attack_max_targets = max_targets",
            "attack_hit_targets.clear()",
            "attack_hit_targets.has(target)",
            "attack_hit_targets.size() >= attack_max_targets",
            "attack_hit_targets.append(target)",
        ]:
            self.assertIn(text, script)

    def test_stickman_fighter_has_weapon_stats_and_durability(self) -> None:
        script = read("games/stickman_brawler/scripts/fighter.gd")

        for text in [
            "const WEAPON_STATS := {",
            "\"staff\": {",
            "\"dagger\": {",
            "\"hammer\": {",
            "var equipped_weapon := \"\"",
            "var weapon_durability := 0",
            "func equip_weapon(weapon_type: String) -> void:",
            "if not WEAPON_STATS.has(weapon_type):",
            "equipped_weapon = weapon_type",
            "weapon_durability = int(WEAPON_STATS[weapon_type][\"durability\"])",
            "func clear_weapon() -> void:",
            "equipped_weapon = \"\"",
            "weapon_durability = 0",
            "func get_weapon_attack_stat(stat_name: String, fallback: Variant) -> Variant:",
            "return WEAPON_STATS[equipped_weapon].get(stat_name, fallback)",
            "func spend_weapon_durability() -> void:",
            "weapon_durability -= 1",
            "if weapon_durability <= 0:",
            "clear_weapon()",
            "get_weapon_attack_stat(\"light_damage\", 14)",
            "get_weapon_attack_stat(\"heavy_damage\", 24)",
            "get_weapon_attack_stat(\"air_damage\", 18)",
            "spend_weapon_durability()",
        ]:
            self.assertIn(text, script)

    def test_stickman_equipped_weapon_has_held_visual(self) -> None:
        script = read("games/stickman_brawler/scripts/fighter.gd")

        for text in [
            "var weapon_visual: Node2D",
            "update_weapon_visual()",
            "func update_weapon_visual() -> void:",
            "if weapon_visual != null:",
            "weapon_visual.queue_free()",
            "weapon_visual = Node2D.new()",
            "weapon_visual.name = \"HeldWeapon\"",
            "weapon_visual.position = Vector2(26.0, -42.0)",
            "add_child(weapon_visual)",
            "func add_held_weapon_shape(weapon_type: String) -> void:",
            "var line := Line2D.new()",
            "line.name = \"HeldWeaponShape\"",
            "match weapon_type:",
            "\"dagger\":",
            "\"hammer\":",
            "weapon_visual.add_child(line)",
        ]:
            self.assertIn(text, script)

    def test_stickman_weapon_visual_swings_during_attacks(self) -> None:
        script = read("games/stickman_brawler/scripts/fighter.gd")

        for text in [
            "update_weapon_swing()",
            "func update_weapon_swing() -> void:",
            "if weapon_visual == null:",
            "if equipped_weapon == \"\" or attack_timer <= 0.0:",
            "weapon_visual.rotation = 0.0",
            "var swing_progress := 1.0 - clampf(attack_timer / 0.5, 0.0, 1.0)",
            "weapon_visual.rotation = lerpf(-0.85, 0.7, swing_progress)",
        ]:
            self.assertIn(text, script)

    def test_stickman_enemy_ai_exposes_decision_api(self) -> None:
        script = read("games/stickman_brawler/scripts/enemy_ai.gd")

        for text in [
            "class_name StickmanEnemyAI",
            "enum AIState { IDLE, CHASE, ATTACK, STUNNED, KNOCKED_DOWN, DEAD }",
            "func setup(controlled_fighter: StickmanFighter, player_fighter: StickmanFighter, elite_enemy: bool, boss_enemy: bool = false) -> void",
            "func set_active(value: bool) -> void",
            "func update_ai(delta: float) -> void",
            "fighter.request_move(direction)",
            "fighter.request_light_attack()",
            "fighter.request_heavy_attack()",
            "fighter.set_facing_from_target(player.global_position.x)"
        ]:
            self.assertIn(text, script)

    def test_stickman_enemy_ai_has_jump_backstep_and_turn_taking(self) -> None:
        ai_script = read("games/stickman_brawler/scripts/enemy_ai.gd")
        main_script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            "var has_attack_slot := false",
            "var reposition_timer := 0.0",
            "func set_attack_slot(value: bool) -> void:",
            "has_attack_slot = value",
            "reposition_timer = maxf(0.0, reposition_timer - delta)",
            "if distance <= range and not has_attack_slot:",
            "request_backstep()",
            "func request_backstep() -> void:",
            "var away := signf(fighter.global_position.x - player.global_position.x)",
            "fighter.request_move(away)",
            "reposition_timer = 0.35",
            "func maybe_jump_while_chasing(distance: float) -> void:",
            "if distance < 180.0 and fighter.is_on_floorish() and randf() < 0.025:",
            "fighter.request_jump()",
        ]:
            self.assertIn(text, ai_script)
        for text in [
            "var attack_slot_enemy: StickmanFighter",
            "update_enemy_attack_slot()",
            "func update_enemy_attack_slot() -> void:",
            "attack_slot_enemy = null",
            "var ai := enemy.get_node_or_null(\"EnemyAI\")",
            "ai.set_attack_slot(enemy == attack_slot_enemy)",
        ]:
            self.assertIn(text, main_script)

    def test_stickman_final_wave_has_boss_upgrade(self) -> None:
        ai_script = read("games/stickman_brawler/scripts/enemy_ai.gd")
        main_script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            "\"boss\": true",
            "active_enemies.append(spawn_enemy(spawn_position, bool(wave[\"elite\"]), bool(wave.get(\"boss\", false))))",
            "func spawn_enemy(spawn_position: Vector2, elite_enemy: bool, boss_enemy: bool = false) -> StickmanFighter:",
            "enemy.name = \"Boss\" if boss_enemy else \"EliteEnemy\" if elite_enemy else \"Enemy\"",
            "enemy.scale = Vector2(1.36, 1.36) if boss_enemy else Vector2(1.18, 1.18) if elite_enemy else Vector2.ONE",
            "enemy.setup_fighter(false, 260 if boss_enemy else 125 if elite_enemy else 55, 245.0 if boss_enemy else 265.0 if elite_enemy else 235.0, 1.45 if boss_enemy else 1.25 if elite_enemy else 0.8)",
            "ai.setup(enemy, player, elite_enemy, boss_enemy)",
            "feedback_label.text = \"Boss incoming\" if bool(wave.get(\"boss\", false)) else \"Wave %d\" % (current_wave_index + 1)",
        ]:
            self.assertIn(text, main_script)
        for text in [
            "const BOSS_ATTACK_RANGE := 132.0",
            "const BOSS_COOLDOWN := 0.72",
            "var is_boss := false",
            "func setup(controlled_fighter: StickmanFighter, player_fighter: StickmanFighter, elite_enemy: bool, boss_enemy: bool = false) -> void:",
            "is_boss = boss_enemy",
            "var range := BOSS_ATTACK_RANGE if is_boss else ELITE_ATTACK_RANGE if is_elite else STANDARD_ATTACK_RANGE",
            "attack_cooldown = BOSS_COOLDOWN if is_boss else ELITE_COOLDOWN if is_elite else STANDARD_COOLDOWN",
            "if is_boss and randf() > 0.28:",
            "fighter.request_heavy_attack()",
        ]:
            self.assertIn(text, ai_script)

    def test_stickman_brawler_shows_boss_health_bar(self) -> None:
        scene = read("games/stickman_brawler/scenes/Main.tscn")
        script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            '[node name="BossLabel" type="Label" parent="UI/HUD"]',
            '[node name="BossHealthBar" type="ProgressBar" parent="UI/HUD"]',
            "visible = false",
            "text = \"Boss\"",
        ]:
            self.assertIn(text, scene)
        for text in [
            "@onready var boss_label: Label = %BossLabel",
            "@onready var boss_health_bar: ProgressBar = %BossHealthBar",
            "var boss_enemy_ref: StickmanFighter",
            "if boss_enemy:",
            "boss_enemy_ref = enemy",
            "if fighter == boss_enemy_ref:",
            "boss_enemy_ref = null",
            "func update_boss_health_hud() -> void:",
            "var boss_visible := boss_enemy_ref != null and boss_enemy_ref.is_alive()",
            "boss_label.visible = boss_visible",
            "boss_health_bar.visible = boss_visible",
            "boss_health_bar.max_value = boss_enemy_ref.max_health",
            "boss_health_bar.value = boss_enemy_ref.health",
            "update_boss_health_hud()",
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_uses_distinct_hud_bar_colors(self) -> None:
        scene = read("games/stickman_brawler/scenes/Main.tscn")

        for text in [
            '[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_player_health_fill"]',
            "bg_color = Color(0.22, 0.78, 0.32, 1)",
            '[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_rage_fill"]',
            "bg_color = Color(1, 0.74, 0.18, 1)",
            '[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_boss_health_fill"]',
            "bg_color = Color(0.9, 0.16, 0.12, 1)",
            'theme_override_styles/fill = SubResource("StyleBoxFlat_player_health_fill")',
            'theme_override_styles/fill = SubResource("StyleBoxFlat_rage_fill")',
            'theme_override_styles/fill = SubResource("StyleBoxFlat_boss_health_fill")',
        ]:
            self.assertIn(text, scene)

    def test_stickman_brawler_scene_and_main_flow_exist(self) -> None:
        scene = read("games/stickman_brawler/scenes/Main.tscn")
        script = read("games/stickman_brawler/scripts/main.gd")

        self.assertIn("res://games/stickman_brawler/scripts/main.gd", scene)
        self.assertIn("Player", scene)
        self.assertIn("EnemyContainer", scene)
        self.assertIn("HealthBar", scene)
        self.assertIn("ProgressLabel", scene)
        self.assertIn("ResultPanel", scene)

        for text in [
            "enum GameState { MENU, READY, PLAYING, PAUSED, WAVE_CLEAR, VICTORY, DEFEAT }",
            "const WAVES",
            "func start_game() -> void",
            "func spawn_wave() -> void",
            "func spawn_enemy(spawn_position: Vector2, elite_enemy: bool, boss_enemy: bool = false) -> StickmanFighter",
            "func update_zone_lock() -> void",
            "func finish_game(victory: bool) -> void",
            "func restart_game() -> void",
            "func handle_player_input() -> void",
            "func _on_enemy_died(fighter: StickmanFighter) -> void"
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_has_menu_and_pause_flow(self) -> None:
        scene = read("games/stickman_brawler/scenes/Main.tscn")
        script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            '[node name="MenuPanel" type="PanelContainer" parent="UI"]',
            '[node name="PausePanel" type="PanelContainer" parent="UI"]',
            'text = "STICKMAN BRAWLER"',
            'text = "PAUSED"',
        ]:
            self.assertIn(text, scene)
        for text in [
            "enum GameState { MENU, READY, PLAYING, PAUSED, WAVE_CLEAR, VICTORY, DEFEAT }",
            "@onready var menu_panel: Control = %MenuPanel",
            "@onready var pause_panel: Control = %PausePanel",
            "func show_main_menu() -> void:",
            "state = GameState.MENU",
            "menu_panel.visible = true",
            "pause_panel.visible = false",
            "func toggle_pause() -> void:",
            "set_paused(state != GameState.PAUSED)",
            "func set_paused(value: bool) -> void:",
            "state = GameState.PAUSED if value else GameState.PLAYING",
            "get_tree().paused = value",
            "if event.keycode == KEY_ENTER and state == GameState.MENU:",
            "start_game()",
            "if event.keycode == KEY_ESCAPE and (state == GameState.PLAYING or state == GameState.PAUSED):",
            "toggle_pause()",
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_has_health_bottle_pickups(self) -> None:
        script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            "const HEALTH_PICKUP_AMOUNT := 32",
            "const PICKUP_COLLECT_RADIUS := 52.0",
            "var active_pickups: Array[Node2D] = []",
            "\"pickups\": [Vector2(",
            "spawn_wave_pickups(wave)",
            "func spawn_wave_pickups(wave: Dictionary) -> void:",
            "for pickup_position in wave.get(\"pickups\", []):",
            "active_pickups.append(spawn_health_pickup(pickup_position))",
            "func spawn_health_pickup(world_position: Vector2) -> Node2D:",
            "pickup.name = \"HealthBottle\"",
            "func update_pickups() -> void:",
            "if player.global_position.distance_to(pickup.global_position) <= PICKUP_COLLECT_RADIUS:",
            "collect_health_pickup(pickup)",
            "func collect_health_pickup(pickup: Node2D) -> void:",
            "player.health = mini(player.max_health, player.health + HEALTH_PICKUP_AMOUNT)",
            "active_pickups.erase(pickup)",
            "pickup.queue_free()",
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_has_rage_meter_and_special_attack(self) -> None:
        scene = read("games/stickman_brawler/scenes/Main.tscn")
        script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            '[node name="StaminaBar" type="ProgressBar" parent="UI/HUD"]',
            '[node name="RageBar" type="ProgressBar" parent="UI/HUD"]',
        ]:
            self.assertIn(text, scene)
        for text in [
            "const PLAYER_MAX_RAGE := 100.0",
            "const RAGE_GAIN_PER_DAMAGE := 1.15",
            "const SPECIAL_ATTACK_RADIUS := 185.0",
            "const SPECIAL_ATTACK_DAMAGE := 38",
            "@onready var stamina_bar: ProgressBar = %StaminaBar",
            "@onready var rage_bar: ProgressBar = %RageBar",
            "var player_rage := 0.0",
            "player_rage = 0.0",
            "func gain_rage(amount: int) -> void:",
            "player_rage = minf(PLAYER_MAX_RAGE, player_rage + float(amount) * RAGE_GAIN_PER_DAMAGE)",
            "func can_use_special_attack() -> bool:",
            "return state == GameState.PLAYING and player_rage >= PLAYER_MAX_RAGE and player.is_alive()",
            "func try_special_attack() -> void:",
            "if not can_use_special_attack():",
            "apply_special_attack()",
            "func apply_special_attack() -> void:",
            "player_rage = 0.0",
            "if enemy.global_position.distance_to(player.global_position) <= SPECIAL_ATTACK_RADIUS:",
            "enemy.receive_hit(SPECIAL_ATTACK_DAMAGE, Vector2(760.0 * signf(enemy.global_position.x - player.global_position.x), -260.0), 0.85)",
            "apply_screen_shake(14.0, 0.22)",
            "if Input.is_key_pressed(KEY_U):",
            "try_special_attack()",
            "stamina_bar.value = player.stamina",
            "rage_bar.value = player_rage",
            "gain_rage(amount)",
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_has_weapon_pickups_and_hud(self) -> None:
        scene = read("games/stickman_brawler/scenes/Main.tscn")
        script = read("games/stickman_brawler/scripts/main.gd")

        self.assertIn('[node name="WeaponLabel" type="Label" parent="UI/HUD"]', scene)
        for text in [
            "const WEAPON_PICKUP_COLLECT_RADIUS := 56.0",
            "var active_weapon_pickups: Array[Node2D] = []",
            "\"weapon_pickups\": [{ \"type\": \"staff\", \"position\": Vector2(",
            "\"weapon_pickups\": [{ \"type\": \"dagger\", \"position\": Vector2(",
            "\"weapon_pickups\": [{ \"type\": \"hammer\", \"position\": Vector2(",
            "@onready var weapon_label: Label = %WeaponLabel",
            "spawn_wave_weapon_pickups(wave)",
            "update_weapon_pickups()",
            "clear_weapon_pickups()",
            "func spawn_wave_weapon_pickups(wave: Dictionary) -> void:",
            "for pickup_data in wave.get(\"weapon_pickups\", []):",
            "active_weapon_pickups.append(spawn_weapon_pickup(str(pickup_data[\"type\"]), pickup_data[\"position\"]))",
            "func spawn_weapon_pickup(weapon_type: String, world_position: Vector2) -> Node2D:",
            "pickup.name = \"WeaponPickup\"",
            "pickup.set_meta(\"weapon_type\", weapon_type)",
            "func update_weapon_pickups() -> void:",
            "if player.global_position.distance_to(pickup.global_position) <= WEAPON_PICKUP_COLLECT_RADIUS:",
            "collect_weapon_pickup(pickup)",
            "func collect_weapon_pickup(pickup: Node2D) -> void:",
            "var weapon_type := str(pickup.get_meta(\"weapon_type\"))",
            "player.equip_weapon(weapon_type)",
            "active_weapon_pickups.erase(pickup)",
            "pickup.queue_free()",
            "func clear_weapon_pickups() -> void:",
            "weapon_label.text = \"Weapon: Fists\" if player.equipped_weapon == \"\" else \"Weapon: %s %d\" % [String(StickmanFighter.WEAPON_STATS[player.equipped_weapon][\"display_name\"]), player.weapon_durability]",
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_has_hit_feedback_hooks(self) -> None:
        script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            "var hit_stop_timer := 0.0",
            "func apply_hit_stop(duration: float) -> void",
            "func _on_enemy_damaged(amount: int) -> void",
            "func _on_enemy_knocked_down(fighter: StickmanFighter) -> void",
            "enemy.damaged.connect(_on_enemy_damaged)",
            "enemy.knocked_down.connect(_on_enemy_knocked_down)",
            "Engine.time_scale = 0.18",
            "Engine.time_scale = 1.0",
            "register_player_hit(amount)",
            "feedback_label.text = \"Knockdown\"",
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_has_screen_shake_sparks_and_damage_numbers(self) -> None:
        script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            "const HIT_SPARK_LIFETIME := 0.18",
            "const DAMAGE_NUMBER_LIFETIME := 0.55",
            "var shake_timer := 0.0",
            "var shake_strength := 0.0",
            "var camera_base_position := Vector2.ZERO",
            "update_screen_shake(delta)",
            "func apply_screen_shake(strength: float, duration: float) -> void:",
            "shake_strength = maxf(shake_strength, strength)",
            "shake_timer = maxf(shake_timer, duration)",
            "func update_screen_shake(delta: float) -> void:",
            "camera.offset = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))",
            "camera.offset = Vector2.ZERO",
            "func spawn_hit_spark(world_position: Vector2) -> void:",
            "spark.name = \"HitSpark\"",
            "spark.queue_redraw()",
            "func spawn_damage_number(amount: int, world_position: Vector2) -> void:",
            "label.name = \"DamageNumber\"",
            "label.text = \"-%d\" % amount",
            "create_tween()",
            "spawn_hit_spark(player.global_position.lerp(attack_slot_enemy.global_position, 0.5) if attack_slot_enemy != null else player.global_position)",
            "spawn_damage_number(amount, attack_slot_enemy.global_position if attack_slot_enemy != null else player.global_position)",
            "apply_screen_shake(5.0, 0.12)",
            "apply_screen_shake(9.0, 0.18)",
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_shows_attack_range_preview(self) -> None:
        fighter_script = read("games/stickman_brawler/scripts/fighter.gd")
        main_script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            "signal attack_started(attack_name: String, range_value: float, attack_origin_value: Vector2, facing_value: float)",
            "attack_started.emit(attack_name, attack_range, attack_origin, facing)",
        ]:
            self.assertIn(text, fighter_script)
        for text in [
            "player.attack_started.connect(_on_player_attack_started)",
            "enemy.attack_started.connect(_on_enemy_attack_started.bind(enemy))",
            "func _on_player_attack_started(attack_name: String, range_value: float, attack_origin_value: Vector2, facing_value: float) -> void:",
            "func _on_enemy_attack_started(attack_name: String, range_value: float, attack_origin_value: Vector2, facing_value: float, enemy: StickmanFighter) -> void:",
            "spawn_attack_range_preview(player, attack_name, range_value, attack_origin_value, facing_value, false)",
            "spawn_attack_range_preview(enemy, attack_name, range_value, attack_origin_value, facing_value, true)",
            "func spawn_attack_range_preview(source: StickmanFighter, attack_name: String, range_value: float, attack_origin_value: Vector2, facing_value: float, enemy_preview: bool = false) -> void:",
            "preview.name = \"AttackRangePreview\"",
            "preview.name = \"EnemyAttackRangePreview\" if enemy_preview else \"AttackRangePreview\"",
            "var center := source.global_position + Vector2(attack_origin_value.x * facing_value, attack_origin_value.y)",
            "preview.polygon = PackedVector2Array([",
            "outline.name = \"AttackRangeOutline\"",
            "outline.name = \"EnemyAttackRangeOutline\" if enemy_preview else \"AttackRangeOutline\"",
            "preview.color = Color(1.0, 0.2, 0.12, 0.22) if enemy_preview else Color(1.0, 0.82, 0.24, 0.24)",
            "tween.tween_property(preview, \"modulate:a\", 0.0, 0.16)",
            "func spawn_special_range_preview() -> void:",
            "preview.name = \"SpecialRangePreview\"",
            "for index in range(32):",
            "SPECIAL_ATTACK_RADIUS",
            "spawn_special_range_preview()",
        ]:
            self.assertIn(text, main_script)

    def test_stickman_brawler_has_combo_timer_and_damage_multiplier(self) -> None:
        script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            "const COMBO_WINDOW := 1.25",
            "const COMBO_DAMAGE_STEP := 0.08",
            "const MAX_COMBO_DAMAGE_MULTIPLIER := 1.6",
            "var combo_timer := 0.0",
            "func register_player_hit(amount: int) -> void:",
            "combo_count += 1",
            "combo_timer = COMBO_WINDOW",
            "player.damage_multiplier = get_combo_damage_multiplier()",
            "func get_combo_damage_multiplier() -> float:",
            "return minf(MAX_COMBO_DAMAGE_MULTIPLIER, 1.0 + float(maxi(combo_count - 1, 0)) * COMBO_DAMAGE_STEP)",
            "func reset_combo() -> void:",
            "combo_count = 0",
            "combo_timer = 0.0",
            "player.damage_multiplier = 1.0",
            "combo_timer = maxf(0.0, combo_timer - delta)",
            "if combo_timer <= 0.0:",
            "reset_combo()",
            "register_player_hit(amount)",
            "feedback_label.text = \"Combo x%d  -%d\" % [combo_count, amount]",
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_uses_open_game_art_stage_background(self) -> None:
        scene = read("games/stickman_brawler/scenes/Main.tscn")
        script = read("games/stickman_brawler/scripts/main.gd")

        self.assertIn('[node name="OpenGameArtStage" type="Node2D" parent="."]', scene)
        for text in [
            "const STAGE_ASSET_DIR := \"res://games/stickman_brawler/assets/stage/\"",
            "@onready var stage_art: Node2D = %OpenGameArtStage",
            "func setup_stage_art(stage_theme: String = \"cartoon_city\") -> void:",
            "func add_stage_sprite(asset_name: String, position_value: Vector2, scale_value: Vector2, z_index_value: int) -> Sprite2D:",
            "var image := Image.load_from_file(ProjectSettings.globalize_path(STAGE_ASSET_DIR + asset_name))",
            "if image == null:",
            "ImageTexture.create_from_image(image)",
            "add_stage_sprite(\"cartoon_city/backgrnd_480x600.png\", Vector2(0.0, 48.0), Vector2(4.0, 4.0), -30)",
            "add_stage_sprite(\"cartoon_city/backgrnd.png\", Vector2(800.0, 104.0), Vector2(7.0, 7.0), -25)",
            "add_stage_sprite(\"cartoon_city/backgrnd-2.png\", Vector2(1560.0, 96.0), Vector2(4.4, 4.4), -25)",
            "add_playable_ground_layer()",
            "setup_stage_art()",
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_uses_streets_of_fight_for_later_waves(self) -> None:
        script = read("games/stickman_brawler/scripts/main.gd")
        asset_note = read("games/stickman_brawler/assets/ASSET_SOURCE.md")

        for text in [
            "\"stage_theme\": \"cartoon_city\"",
            "\"stage_theme\": \"streets_day\"",
            "\"stage_theme\": \"streets_night\"",
            "func setup_stage_art(stage_theme: String = \"cartoon_city\") -> void:",
            "match stage_theme:",
            "\"streets_day\":",
            "add_streets_of_fight_stage(false)",
            "\"streets_night\":",
            "add_streets_of_fight_stage(true)",
            "func add_streets_of_fight_stage(night_variant: bool) -> void:",
            "add_stage_sprite(\"back.png\", Vector2(0.0, 80.0), Vector2(3.4, 3.4), -30)",
            "add_stage_sprite(\"fore.png\", Vector2(0.0, 288.0), Vector2(3.4, 3.4), -20)",
            "func apply_wave_stage_theme(wave: Dictionary) -> void:",
            "setup_stage_art(str(wave.get(\"stage_theme\", \"cartoon_city\")))",
            "apply_wave_stage_theme(wave)",
        ]:
            self.assertIn(text, script)
        for text in [
            "Streets of Fight",
            "stage/back.png",
            "stage/fore.png",
            "Usage: Later wave stage themes.",
        ]:
            self.assertIn(text, asset_note)

    def test_stickman_brawler_has_clear_ground_readability_layer(self) -> None:
        script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            "const PLAYABLE_GROUND_Y := 500.0",
            "func add_playable_ground_layer() -> void:",
            "ground.name = \"PlayableGround\"",
            "ground.polygon = PackedVector2Array([Vector2(0.0, PLAYABLE_GROUND_Y), Vector2(2400.0, PLAYABLE_GROUND_Y), Vector2(2400.0, 648.0), Vector2(0.0, 648.0)])",
            "ground.color = Color(0.56, 0.46, 0.34, 1.0)",
            "ground.z_index = -9",
            "edge.name = \"PlayableGroundEdge\"",
            "edge.points = PackedVector2Array([Vector2(0.0, PLAYABLE_GROUND_Y), Vector2(2400.0, PLAYABLE_GROUND_Y)])",
            "edge.width = 8.0",
            "edge.default_color = Color(0.18, 0.13, 0.09, 1.0)",
            "for x in range(0, 2401, 160):",
            "detail.default_color = Color(0.42, 0.34, 0.25, 0.55)",
            "stage_art.add_child(ground)",
            "stage_art.add_child(edge)",
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_plays_punch_sfx_on_hits(self) -> None:
        scene = read("games/stickman_brawler/scenes/Main.tscn")
        script = read("games/stickman_brawler/scripts/main.gd")

        self.assertIn('[node name="HitAudioPlayer" type="AudioStreamPlayer" parent="."]', scene)
        for text in [
            "const PUNCH_SFX_PATHS := [",
            "\"res://games/stickman_brawler/assets/music/punch/qubodupPunch01.ogg\"",
            "\"res://games/stickman_brawler/assets/music/punch/qubodupPunch02.ogg\"",
            "\"res://games/stickman_brawler/assets/music/punch/qubodupPunch03.ogg\"",
            "@onready var hit_audio_player: AudioStreamPlayer = %HitAudioPlayer",
            "var punch_sfx_streams: Array[AudioStream] = []",
            "func setup_hit_sfx() -> void:",
            "var stream := ResourceLoader.load(path)",
            "punch_sfx_streams.append(stream)",
            "func play_hit_sfx() -> void:",
            "hit_audio_player.stream = punch_sfx_streams.pick_random()",
            "hit_audio_player.volume_db = -1.0",
            "hit_audio_player.play()",
            "play_hit_sfx()",
            "setup_hit_sfx()",
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_plays_attack_sfx_on_attack_start(self) -> None:
        scene = read("games/stickman_brawler/scenes/Main.tscn")
        script = read("games/stickman_brawler/scripts/main.gd")

        self.assertIn('[node name="AttackAudioPlayer" type="AudioStreamPlayer" parent="."]', scene)
        for text in [
            "const ATTACK_SFX_PATHS := [",
            "\"res://games/stickman_brawler/assets/music/swish/swosh-01.ogg\"",
            "\"res://games/stickman_brawler/assets/music/swish/swosh-02.ogg\"",
            "\"res://games/stickman_brawler/assets/music/swish/swosh-03.ogg\"",
            "@onready var attack_audio_player: AudioStreamPlayer = %AttackAudioPlayer",
            "var attack_sfx_streams: Array[AudioStream] = []",
            "func setup_attack_sfx() -> void:",
            "attack_sfx_streams.append(stream)",
            "func play_attack_sfx(attack_name: String) -> void:",
            "attack_audio_player.stream = attack_sfx_streams.pick_random()",
            "attack_audio_player.play()",
            "func _on_player_attack_started(attack_name: String, range_value: float, attack_origin_value: Vector2, facing_value: float) -> void:",
            "play_attack_sfx(attack_name)",
            "player.attack_started.connect(_on_player_attack_started)",
            "setup_attack_sfx()",
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_player_has_three_lives(self) -> None:
        script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            "const PLAYER_MAX_LIVES := 3",
            "var player_lives := PLAYER_MAX_LIVES",
            "player_lives = PLAYER_MAX_LIVES",
            "func handle_player_life_lost() -> void:",
            "player_lives -= 1",
            "if player_lives <= 0:",
            "finish_game(false)",
            "revive_player()",
            "func revive_player() -> void:",
            "player.setup_fighter(true, 120, 360.0, 1.0)",
            "player.global_position = Vector2(clampf(player.global_position.x, explore_left + 80.0, explore_right - 120.0), PLAYER_START.y)",
            "feedback_label.text = \"Lives %d\" % player_lives",
            "progress_label.text = \"Lives %d  Wave %d / %d  KOs %d\"",
            "handle_player_life_lost()",
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_keeps_bgm_available_but_disabled(self) -> None:
        scene = read("games/stickman_brawler/scenes/Main.tscn")
        script = read("games/stickman_brawler/scripts/main.gd")

        self.assertIn('[node name="MusicPlayer" type="AudioStreamPlayer" parent="."]', scene)
        self.assertNotIn('bus = &"Music"', scene)
        for text in [
            "const BATTLE_MUSIC_PATH := \"res://games/stickman_brawler/assets/music/swinging_sweet.ogg\"",
            "@onready var music_player: AudioStreamPlayer = %MusicPlayer",
            "func setup_music() -> void:",
            "music_player.stop()",
            "music_player.stream = null",
            "music_player.volume_db = -80.0",
            "func play_music_if_available() -> void:",
            "return",
            "setup_music()",
            "play_music_if_available()",
        ]:
            self.assertIn(text, script)

    def test_stickman_brawler_allows_larger_explore_space_during_waves(self) -> None:
        script = read("games/stickman_brawler/scripts/main.gd")

        for text in [
            "\"explore_left\": STAGE_LEFT",
            "\"explore_right\": 980.0",
            "\"progress_gate\": 760.0",
            "\"explore_left\": 360.0",
            "\"explore_right\": 1530.0",
            "\"progress_gate\": 1360.0",
            "\"explore_left\": 920.0",
            "\"explore_right\": STAGE_RIGHT",
            "\"progress_gate\": 1930.0",
            "var explore_left := STAGE_LEFT",
            "var explore_right := STAGE_RIGHT",
            "var progress_gate := STAGE_RIGHT",
            "explore_left = float(wave[\"explore_left\"])",
            "explore_right = float(wave[\"explore_right\"])",
            "progress_gate = float(wave[\"progress_gate\"])",
            "var right_limit := explore_right",
            "if not active_enemies.is_empty():",
            "right_limit = minf(explore_right, progress_gate)",
            "player.global_position.x = clampf(player.global_position.x, explore_left, right_limit)",
        ]:
            self.assertIn(text, script)

    # ------------------------------------------------------------------
    # kof_fighter: KOF'97-style 1v1 fighting game (data-driven engine)
    # ------------------------------------------------------------------

    def test_kof_fighter_files_exist(self) -> None:
        for path in [
            "games/kof_fighter/scripts/hit_box.gd",
            "games/kof_fighter/scripts/frame_data.gd",
            "games/kof_fighter/scripts/move_data.gd",
            "games/kof_fighter/scripts/move_interpreter.gd",
            "games/kof_fighter/scripts/character_data.gd",
        ]:
            self.assertTrue((ROOT / path).exists(), f"missing {path}")

    def test_kof_fighter_hit_box_defines_type_tagged_rect(self) -> None:
        script = read("games/kof_fighter/scripts/hit_box.gd")

        self.assertIn("class_name HitBox", script)
        self.assertIn("extends Resource", script)
        self.assertIn("enum BoxType { BODY, ATTACK, THROW, CLASH }", script)
        self.assertIn("@export var box_type: int", script)
        self.assertIn("@export var rect: Rect2", script)

    def test_kof_fighter_frame_data_mirrors_kof_mov_record(self) -> None:
        script = read("games/kof_fighter/scripts/frame_data.gd")

        self.assertIn("class_name FrameData", script)
        self.assertIn("@export var span_ticks: int", script)
        self.assertIn("@export var hitboxes: Array[HitBox]", script)
        self.assertIn("@export var velocity_delta: Vector2", script)
        self.assertIn("@export var sound_id: int", script)
        self.assertIn("@export var spawn_effect: int", script)
        # Cancel flags bitfield (recovery flags): CANCEL_SPECIAL/SUPER/NORMAL
        self.assertIn("const CANCEL_NORMAL", script)
        self.assertIn("const CANCEL_SPECIAL", script)
        self.assertIn("const CANCEL_SUPER", script)
        self.assertIn("@export var cancel_flags: int", script)

    def test_kof_fighter_move_data_defines_ordered_frames(self) -> None:
        script = read("games/kof_fighter/scripts/move_data.gd")

        self.assertIn("class_name MoveData", script)
        self.assertIn("@export var frames: Array[FrameData]", script)
        self.assertIn("@export var loop: bool", script)
        self.assertIn("@export var motion: Array[int]", script)
        self.assertIn("@export var button: String", script)
        self.assertIn("@export var damage: int", script)
        self.assertIn("@export var knockback: Vector2", script)
        # MoveKind enum distinguishing normal/special/super
        self.assertIn("enum MoveKind { NORMAL, SPECIAL, SUPER }", script)
        self.assertIn("@export var kind: int", script)

    def test_kof_fighter_move_interpreter_advances_in_ticks(self) -> None:
        script = read("games/kof_fighter/scripts/move_interpreter.gd")

        self.assertIn("class_name MoveInterpreter", script)
        self.assertIn("extends RefCounted", script)
        # Core tick advance: burn hitstop first, then span_ticks, then read next frame
        self.assertIn("var hitstop_ticks: int", script)
        self.assertIn("var current_frame_index: int", script)
        self.assertIn("var span_remaining: int", script)
        self.assertIn("func play(move: MoveData) -> void:", script)
        self.assertIn("func advance_tick() -> void:", script)
        self.assertIn("func get_current_frame() -> FrameData:", script)
        self.assertIn("func get_active_hitboxes() -> Array[HitBox]:", script)
        self.assertIn("func is_finished() -> bool:", script)
        self.assertIn("func apply_hitstop(ticks: int) -> void:", script)

    def test_kof_fighter_move_interpreter_handles_hitstop_and_loop(self) -> None:
        script = read("games/kof_fighter/scripts/move_interpreter.gd")
        # Hitstop gates frame advance (KOF FreezeDelayTime behavior)
        self.assertIn("if hitstop_ticks > 0:", script)
        # Looping moves reset to first frame instead of finishing
        self.assertIn("current_frame_index = 0", script)

    def test_kof_fighter_character_data_maps_move_ids(self) -> None:
        script = read("games/kof_fighter/scripts/character_data.gd")

        self.assertIn("class_name CharacterData", script)
        self.assertIn("extends Resource", script)
        self.assertIn("@export var display_name: String", script)
        self.assertIn("@export var moves: Dictionary", script)
        self.assertIn("func get_move(move_id: String) -> MoveData:", script)
        self.assertIn("func get_move_ids() -> Array:", script)
        # Standard move ids a hero must define
        for move_id in ['"idle"', '"walk_forward"', '"jump"', '"stand_lp"', '"crouch"', '"hit_stun"']:
            self.assertIn(move_id, script)

    # --- Stage B: fighter entity + procedural pose + physics ---

    def test_kof_fighter_stage_b_files_exist(self) -> None:
        for path in [
            "games/kof_fighter/scripts/fighter.gd",
            "games/kof_fighter/scripts/pose_animator.gd",
            "games/kof_fighter/scenes/Main.tscn",
        ]:
            self.assertTrue((ROOT / path).exists(), f"missing {path}")

    def test_kof_fighter_pose_animator_draws_skeleton(self) -> None:
        script = read("games/kof_fighter/scripts/pose_animator.gd")

        self.assertIn("class_name KofPoseAnimator", script)
        self.assertIn("extends Node2D", script)
        # Skeleton built from line segments (head + body limbs)
        self.assertIn("set_pose", script)
        self.assertIn("apply_idle_pose", script)
        self.assertIn("apply_walk_pose", script)
        self.assertIn("apply_jump_pose", script)
        self.assertIn("apply_attack_pose", script)
        self.assertIn("apply_hit_pose", script)

    def test_kof_fighter_fighter_holds_interpreter_and_drives_ticks(self) -> None:
        script = read("games/kof_fighter/scripts/fighter.gd")

        self.assertIn("class_name KofFighter", script)
        self.assertIn("extends CharacterBody2D", script)
        # Tick-driven physics (KOF SpanTime/FreezeDelay are tick counters)
        self.assertIn("const TICK_RATE", script)
        # Holds a MoveInterpreter (KOF pattern: object drives an ACT bytecode)
        self.assertIn("var interpreter: MoveInterpreter", script)
        # Power gauge + health + facing state
        self.assertIn("var health: int", script)
        self.assertIn("var facing: int", script)
        self.assertIn("var power_gauge", script)
        # State = move_id (writing a new id resets the interpreter, KOF ActCode)
        self.assertIn("var current_move_id: String", script)
        self.assertIn("func play_move(move_id: String) -> void:", script)
        # Gravity + facing flip
        self.assertIn("const GRAVITY", script)
        self.assertIn("func apply_facing() -> void:", script)

    def test_kof_fighter_main_scene_has_two_fighters_and_hud(self) -> None:
        scene = read("games/kof_fighter/scenes/Main.tscn")

        self.assertIn("res://games/kof_fighter/scripts/main.gd", scene)
        # Two fighters + a HUD with health bars
        self.assertIn("Player", scene)
        self.assertIn("Enemy", scene)
        self.assertIn("HealthBar", scene)
        self.assertIn("Camera2D", scene)

    # --- Stage C: collision / hit / hitstop / combo ---

    def test_kof_fighter_stage_c_files_exist(self) -> None:
        for path in [
            "games/kof_fighter/scripts/hit_system.gd",
            "games/kof_fighter/scripts/effect_spawner.gd",
        ]:
            self.assertTrue((ROOT / path).exists(), f"missing {path}")

    def test_kof_fighter_hit_system_resolves_attack_vs_body_boxes(self) -> None:
        script = read("games/kof_fighter/scripts/hit_system.gd")

        self.assertIn("class_name HitSystem", script)
        # AABB overlap test between an attacker attack box and a defender body box
        self.assertIn("func resolve_hits(attacker: KofFighter, defender: KofFighter) -> bool:", script)
        self.assertIn("func boxes_overlap(a: Rect2, b: Rect2) -> bool:", script)
        # Tracks landed hits per move to prevent multi-hit on the same target
        self.assertIn("var landed_targets", script)
        # Records combo counter
        self.assertIn("combo_count", script)

    def test_kof_fighter_effect_spawner_factory_table(self) -> None:
        script = read("games/kof_fighter/scripts/effect_spawner.gd")

        self.assertIn("class_name EffectSpawner", script)
        self.assertIn("extends Node2D", script)
        # Effect id table (KOF ExtendEffectRoutineTable): hit spark / block spark /
        # screen shake / power max
        self.assertIn("enum EffectId", script)
        self.assertIn("func spawn(effect_id: int, position: Vector2, facing: int) -> void:", script)
        for member in ["HIT_SPARK", "BLOCK_SPARK", "SCREEN_SHAKE", "POWER_MAX"]:
            self.assertIn(member, script)

    # --- Stage D: command input parsing (motion + charge) ---

    def test_kof_fighter_stage_d_files_exist(self) -> None:
        for path in [
            "games/kof_fighter/scripts/input_parser.gd",
            "games/kof_fighter/scripts/player_controller.gd",
        ]:
            self.assertTrue((ROOT / path).exists(), f"missing {path}")

    def test_kof_fighter_input_parser_matches_motion_subsequence(self) -> None:
        script = read("games/kof_fighter/scripts/input_parser.gd")

        self.assertIn("class_name InputParser", script)
        self.assertIn("extends RefCounted", script)
        # Numpad notation constants for direction parsing
        for const in ["DIR_DOWN", "DIR_DOWN_FORWARD", "DIR_FORWARD", "DIR_UP_FORWARD", "DIR_UP"]:
            self.assertIn(const, script)
        # Rolling history buffer + subsequence matching against a motion
        self.assertIn("var history", script)
        self.assertIn("func feed(direction: int) -> void:", script)
        self.assertIn("func matches_motion(motion: Array[int]) -> bool:", script)
        # Charge moves: hold a direction for N ticks
        self.assertIn("var charge_ticks", script)
        self.assertIn("func update_charge(delta: float) -> void:", script)

    def test_kof_fighter_core_feel_fixes_are_present(self) -> None:
        input_parser = read("games/kof_fighter/scripts/input_parser.gd")
        player_controller = read("games/kof_fighter/scripts/player_controller.gd")
        ai_controller = read("games/kof_fighter/scripts/ai_controller.gd")
        fighter = read("games/kof_fighter/scripts/fighter.gd")
        hit_system = read("games/kof_fighter/scripts/hit_system.gd")

        # Motions should be lenient enough for keyboard/dpad play and normalize
        # forward/back directions before matching.
        self.assertIn("static func normalize_direction(direction: int, facing: int) -> int:", input_parser)
        self.assertIn("const MOTION_GAP_TOLERANCE", input_parser)
        self.assertIn("var gap := 0", input_parser)
        self.assertIn("return normalize_direction(raw_direction, facing)", input_parser)

        # Controllers should only express intent; KofFighter owns movement.
        self.assertIn("func set_walk_intent(direction: int) -> void:", fighter)
        self.assertIn("walk_intent", fighter)
        self.assertNotIn("fighter.global_position.x +=", player_controller)
        self.assertNotIn("fighter.global_position.x -=", player_controller)
        self.assertNotIn("fighter.global_position.x +=", ai_controller)
        self.assertNotIn("fighter.global_position.x -=", ai_controller)

        # Left-facing hitboxes must mirror around the fighter origin.
        self.assertIn("origin.x - local.position.x - local.size.x", hit_system)

    def test_kof_fighter_has_buffering_lockout_and_stronger_feedback(self) -> None:
        fighter = read("games/kof_fighter/scripts/fighter.gd")
        player_controller = read("games/kof_fighter/scripts/player_controller.gd")
        hit_system = read("games/kof_fighter/scripts/hit_system.gd")
        effect_spawner = read("games/kof_fighter/scripts/effect_spawner.gd")

        self.assertIn("const INPUT_BUFFER_TICKS", fighter)
        self.assertIn("var buffered_move_id", fighter)
        self.assertIn("func buffer_move(move_id: String) -> void:", fighter)
        self.assertIn("func _consume_buffered_move() -> void:", fighter)
        self.assertIn("var attack_lock_ticks", fighter)
        self.assertIn("func is_attack_move(move_id: String) -> bool:", fighter)
        self.assertIn("candidate.power_cost > 0 and not spend_stock(candidate.power_cost)", fighter)
        self.assertIn("fighter.buffer_move", player_controller)
        self.assertNotIn("fighter.spend_stock(1)", player_controller)
        self.assertNotIn("fighter.spend_stock(1)", read("games/kof_fighter/scripts/ai_controller.gd"))
        self.assertIn("EffectSpawner.EffectId.SCREEN_SHAKE", hit_system)
        self.assertIn("EffectSpawner.EffectId.BLOCK_SPARK", hit_system)
        self.assertIn("func _spawn_flash", effect_spawner)

    def test_kof_fighter_move_content_is_expanded_for_real_footsies(self) -> None:
        character = read("games/kof_fighter/scripts/character_data.gd")
        player_controller = read("games/kof_fighter/scripts/player_controller.gd")
        ai_controller = read("games/kof_fighter/scripts/ai_controller.gd")
        pose = read("games/kof_fighter/scripts/pose_animator.gd")

        for move_id in [
            '"stand_hp"', '"crouch_lp"', '"crouch_hp"', '"crouch_hk"', '"jump_hp"',
            '"dash_forward"', '"back_dash"',
        ]:
            self.assertIn(move_id, character)

        for builder in [
            "_make_stand_hp", "_make_crouch_lp", "_make_crouch_hp", "_make_crouch_hk",
            "_make_jump_hp", "_make_dash_forward", "_make_back_dash",
        ]:
            self.assertIn(f"static func {builder}() -> MoveData:", character)

        self.assertIn("var heavy_punch := Input.is_key_pressed(KEY_U)", player_controller)
        self.assertIn("var heavy_kick := Input.is_key_pressed(KEY_I)", player_controller)
        self.assertIn('fighter.buffer_move("stand_hp")', player_controller)
        self.assertIn('fighter.buffer_move("crouch_hp")', player_controller)
        self.assertIn('fighter.buffer_move("crouch_hk")', player_controller)
        self.assertIn('"stand_hp"', ai_controller)
        self.assertIn("apply_heavy_attack_pose", pose)
        self.assertIn("apply_sweep_pose", pose)
        self.assertIn("apply_dash_pose", pose)

    def test_kof_fighter_visual_readability_upgrades_exist(self) -> None:
        scene = read("games/kof_fighter/scenes/Main.tscn")
        pose = read("games/kof_fighter/scripts/pose_animator.gd")
        effects = read("games/kof_fighter/scripts/effect_spawner.gd")

        for node_name in ["SkyBand", "BackBuildings", "FloorGradient", "PlayerShadow", "EnemyShadow"]:
            self.assertIn(node_name, scene)

        self.assertIn("var shadow: Line2D", pose)
        self.assertIn("func _build_shadow() -> void:", pose)
        self.assertIn("func apply_super_pose", pose)
        self.assertIn("func apply_knockdown_pose", pose)
        self.assertIn("func _spawn_impact_ring", effects)
        self.assertIn("func _spawn_power_aura", effects)

    def test_kof_fighter_guard_system_defines_attack_levels_and_guard_states(self) -> None:
        move_data = read("games/kof_fighter/scripts/move_data.gd")
        character = read("games/kof_fighter/scripts/character_data.gd")
        fighter = read("games/kof_fighter/scripts/fighter.gd")

        self.assertIn("enum AttackLevel { MID, HIGH, LOW, AIR }", move_data)
        self.assertIn("@export var attack_level: int", move_data)
        self.assertIn("move.attack_level = MoveData.AttackLevel.HIGH", character)
        self.assertIn("move.attack_level = MoveData.AttackLevel.LOW", character)
        self.assertIn("move.attack_level = MoveData.AttackLevel.AIR", character)

        self.assertIn("enum GuardState { NONE, STAND, CROUCH }", fighter)
        self.assertIn("const BLOCKSTUN_TICKS", fighter)
        self.assertIn("var guard_state: int", fighter)
        self.assertIn("var blockstun_ticks", fighter)
        self.assertIn("func set_guard_state(state: int) -> void:", fighter)
        self.assertIn("func can_block(move: MoveData, attacker: KofFighter) -> bool:", fighter)
        self.assertIn("func receive_block(move: MoveData, attacker: KofFighter) -> void:", fighter)

    def test_kof_fighter_hit_system_resolves_block_before_damage(self) -> None:
        hit_system = read("games/kof_fighter/scripts/hit_system.gd")
        effect_spawner = read("games/kof_fighter/scripts/effect_spawner.gd")

        self.assertIn("if defender.can_block(move, attacker):", hit_system)
        self.assertIn("_apply_block(attacker, defender, move, contact)", hit_system)
        self.assertIn("func _apply_block(attacker: KofFighter, defender: KofFighter, move: MoveData, contact: Vector2) -> void:", hit_system)
        self.assertIn("defender.receive_block(move, attacker)", hit_system)
        self.assertIn("attacker.gain_power(2)", hit_system)
        self.assertIn("EffectSpawner.EffectId.BLOCK_SPARK", hit_system)
        self.assertIn("BlockFlash", effect_spawner)

    def test_kof_fighter_controllers_use_real_guard_intent(self) -> None:
        player_controller = read("games/kof_fighter/scripts/player_controller.gd")
        ai_controller = read("games/kof_fighter/scripts/ai_controller.gd")
        pose = read("games/kof_fighter/scripts/pose_animator.gd")

        self.assertIn("var holding_back", player_controller)
        self.assertIn("fighter.set_guard_state(KofFighter.GuardState.CROUCH)", player_controller)
        self.assertIn("fighter.set_guard_state(KofFighter.GuardState.STAND)", player_controller)
        self.assertIn("fighter.set_guard_state(KofFighter.GuardState.NONE)", player_controller)
        self.assertIn("func _choose_guard_state() -> int:", ai_controller)
        self.assertIn("fighter.set_guard_state(_choose_guard_state())", ai_controller)
        self.assertIn("apply_block_pose", pose)

    def test_kof_fighter_uses_requested_keyboard_layout(self) -> None:
        controller = read("games/kof_fighter/scripts/player_controller.gd")
        character = read("games/kof_fighter/scripts/character_data.gd")
        fighter = read("games/kof_fighter/scripts/fighter.gd")

        for key in ["KEY_A", "KEY_D", "KEY_W", "KEY_S", "KEY_J", "KEY_K", "KEY_U", "KEY_I"]:
            self.assertIn(key, controller)
        self.assertIn("var light_punch", controller)
        self.assertIn("var light_kick", controller)
        self.assertIn("var heavy_punch", controller)
        self.assertIn("var heavy_kick", controller)
        self.assertIn('fighter.buffer_move("stand_lk")', controller)
        self.assertIn('fighter.buffer_move("stand_hk")', controller)
        self.assertIn('fighter.buffer_move("crouch_lk")', controller)
        self.assertIn('fighter.buffer_move("jump_hk")', controller)

        for move_id in ['"stand_lk"', '"stand_hk"', '"crouch_lk"', '"crouch_hp"', '"jump_lk"', '"jump_hk"']:
            self.assertIn(move_id, character)
        for move_id in ['"stand_lk"', '"stand_hk"', '"crouch_lk"', '"crouch_hp"', '"jump_lk"', '"jump_hk"']:
            self.assertIn(move_id, fighter)

    def test_kof_fighter_heavy_buttons_do_not_fall_back_to_light_moves(self) -> None:
        controller = read("games/kof_fighter/scripts/player_controller.gd")
        pose = read("games/kof_fighter/scripts/pose_animator.gd")
        character = read("games/kof_fighter/scripts/character_data.gd")

        self.assertIn("if heavy_punch_pressed:", controller)
        self.assertIn('fighter.buffer_move("stand_hp")', controller)
        self.assertIn('fighter.buffer_move("crouch_hp")', controller)
        self.assertNotIn("elif down:\n\t\t\tfighter.buffer_move(\"crouch_lp\")", controller)
        self.assertIn("if heavy_kick_pressed:", controller)
        self.assertIn('fighter.buffer_move("stand_hk")', controller)
        self.assertIn('fighter.buffer_move("crouch_hk")', controller)
        self.assertIn('"stand_hp", "crouch_hp", "jump_hp", "stand_hk", "jump_hk", "hadouken_super"', pose)
        self.assertIn('"stand_lk", "crouch_lk", "jump_lk", "shoryuken"', pose)
        self.assertIn("FrameData.make(6)", character)
        self.assertIn("FrameData.make(12, [], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL)", character)
        self.assertIn("FrameData.make(7)", character)
        self.assertIn("FrameData.make(16, [], Vector2.ZERO, -1, -1, FrameData.CANCEL_NORMAL)", character)

    def test_kof_fighter_heavy_normals_have_large_distinct_attack_poses(self) -> None:
        pose = read("games/kof_fighter/scripts/pose_animator.gd")

        self.assertIn("func uses_vector_pose_for_attack(move_id: String) -> bool:", pose)
        self.assertIn('"stand_lp", "crouch_lp", "stand_lk", "crouch_lk"', pose)
        self.assertIn('"stand_hp", "crouch_hp", "jump_hp"', pose)
        self.assertIn('"stand_hk", "jump_hk"', pose)
        self.assertIn("sprite.visible = not uses_vector_pose_for_attack(move_id)", pose)
        self.assertIn("body.visible = uses_vector_pose_for_attack(move_id)", pose)
        self.assertIn("var heavy_reach := sin(progress * PI)", pose)
        self.assertIn("Vector2(46 + heavy_reach * 82.0, -56)", pose)
        self.assertIn("var heavy_kick := sin(progress * PI)", pose)
        self.assertIn("Vector2(54 + heavy_kick * 92.0, -54)", pose)
        self.assertIn("func apply_light_kick_pose(progress: float) -> void:", pose)
        self.assertIn("32 + kick * 36.0", pose)

    def test_kof_fighter_has_readable_background_and_fighter_colors(self) -> None:
        scene = read("games/kof_fighter/scenes/Main.tscn")
        pose = read("games/kof_fighter/scripts/pose_animator.gd")

        self.assertIn("Color(0.62, 0.78, 0.95, 1)", scene)
        self.assertIn("Color(0.82, 0.84, 0.78, 1)", scene)
        self.assertIn("skeleton_color = Color(0.05, 0.28, 0.95, 1)", scene)
        self.assertIn("skeleton_color = Color(0.9, 0.12, 0.12, 1)", scene)
        self.assertIn("@export var skeleton_color", pose)
        self.assertIn("@export var accent_color", pose)
        self.assertIn("body.default_color = skeleton_color", pose)
        self.assertIn("head.default_color = skeleton_color", pose)

    def test_kof_fighter_uses_opengameart_stickman_duel_sprites(self) -> None:
        scene = read("games/kof_fighter/scenes/Main.tscn")
        pose = read("games/kof_fighter/scripts/pose_animator.gd")
        asset_note = read("games/kof_fighter/assets/ASSET_SOURCE.md")

        for filename in [
            "fighter_Idle_0001.png",
            "fighter_run_0017.png",
            "fighter_jump_0043.png",
            "fighter_hit_0048.png",
            "fighter_combo_0064.png",
            "fighter_air_attack_0062.png",
        ]:
            self.assertTrue((ROOT / "games/kof_fighter/assets/fighters/stickman" / filename).exists())
            self.assertIn(filename, asset_note)

        self.assertIn('sprite_frame_dir = "res://games/kof_fighter/assets/fighters/stickman/"', scene)
        self.assertNotIn("blue_ninja", scene)
        self.assertNotIn("red_ninja", scene)
        self.assertNotIn("Platformer or Fighter sprites", asset_note)
        self.assertNotIn("blue_ninja.png", asset_note)
        self.assertNotIn("red_ninja.png", asset_note)

        self.assertIn('@export var sprite_frame_dir := ""', pose)
        self.assertIn("const SPRITE_ANIMATION_FRAMES", pose)
        self.assertIn("var sprite: Sprite2D", pose)
        self.assertIn("func _build_sprite() -> void:", pose)
        self.assertIn("func load_sprite_pack() -> void:", pose)
        self.assertIn("Image.load_from_file(ProjectSettings.globalize_path(sprite_frame_dir + frame_name))", pose)
        self.assertIn("body.visible = not sprite.visible", pose)
        self.assertIn("Animated Stick Figure Character 2D Free CC0", asset_note)
        self.assertIn("https://opengameart.org/content/animated-stick-figure-character-2d-free-cc0", asset_note)
        self.assertIn("CC0", asset_note)

    def test_kof_fighter_jump_and_hit_recovery_are_playable(self) -> None:
        fighter = read("games/kof_fighter/scripts/fighter.gd")
        character = read("games/kof_fighter/scripts/character_data.gd")

        self.assertIn('if move_id == "jump":', fighter)
        self.assertIn("velocity.y = JUMP_VELOCITY", fighter)
        self.assertIn("func _recover_from_finished_reaction() -> void:", fighter)
        self.assertIn('current_move_id in ["hit_stun", "knockdown"] and interpreter.is_finished()', fighter)
        self.assertIn('play_move("idle")', fighter)
        self.assertIn('current_move_id == "knockdown" and not dead', fighter)
        self.assertIn("FrameData.make(10, [], Vector2(0.0, 0.0))", character)

    def test_kof_fighter_motion_parser_accepts_held_directions_for_specials(self) -> None:
        parser = read("games/kof_fighter/scripts/input_parser.gd")
        controller = read("games/kof_fighter/scripts/player_controller.gd")

        self.assertIn("func _compressed_motion_history() -> Array[int]:", parser)
        self.assertIn("var compressed := _compressed_motion_history()", parser)
        self.assertIn("if direction == DIR_NEUTRAL:", parser)
        self.assertIn("if out.is_empty() or out.back() != direction:", parser)
        self.assertIn("var gap := 0", parser)
        self.assertIn("gap > MOTION_GAP_TOLERANCE", parser)

        self.assertIn("parser.matches_motion([2, 3, 6])", controller)
        self.assertIn("parser.matches_motion([6, 2, 3])", controller)
        self.assertIn("parser.matches_motion([4, 1, 2, 3, 6])", controller)

    def test_kof_fighter_mashed_buttons_buffer_and_finished_attacks_recover(self) -> None:
        controller = read("games/kof_fighter/scripts/player_controller.gd")
        fighter = read("games/kof_fighter/scripts/fighter.gd")

        self.assertIn("func _buffer_attack_input(", controller)
        self.assertIn("var attack_buffered := _buffer_attack_input", controller)
        self.assertIn("if attack_buffered:", controller)
        self.assertIn("return true", controller)
        self.assertIn('fighter.buffer_move("stand_hk")', controller)

        self.assertIn("func _recover_from_finished_action() -> void:", fighter)
        self.assertIn("if is_attack_move(current_move_id) and interpreter.is_finished()", fighter)
        self.assertIn("attack_lock_ticks <= 0", fighter)
        self.assertIn('play_move("idle")', fighter)

    def test_kof_fighter_facing_flip_is_visual_only(self) -> None:
        fighter = read("games/kof_fighter/scripts/fighter.gd")
        pose = read("games/kof_fighter/scripts/pose_animator.gd")

        self.assertIn("func apply_facing() -> void:", fighter)
        self.assertIn("scale.x = 1.0", fighter)
        self.assertNotIn("scale.x = absf(scale.x) * float(facing)", fighter)
        self.assertNotIn("get_parent().scale.x", pose)
        self.assertIn("var visual_root: Node2D", pose)
        self.assertIn("visual_root.scale.x = absf(visual_root.scale.x) * signf(float(facing))", pose)
        self.assertIn("sprite.flip_h = facing < 0", pose)

    def test_kof_fighter_match_updates_both_facing_each_fight_tick(self) -> None:
        script = read("games/kof_fighter/scripts/main.gd")

        self.assertIn("func _sync_fighter_facing() -> void:", script)
        self.assertIn("_sync_fighter_facing()", script)
        self.assertIn("player.face_toward(enemy.global_position.x)", script)
        self.assertIn("enemy.face_toward(player.global_position.x)", script)
        self.assertLess(
            script.index("_sync_fighter_facing()"),
            script.index("player_controller.update_controller(delta)"),
        )

    def test_kof_fighter_player_controller_dispatches_to_fighter(self) -> None:
        script = read("games/kof_fighter/scripts/player_controller.gd")

        self.assertIn("class_name PlayerController", script)
        self.assertIn("extends Node", script)
        # Holds a fighter + input parser, polls Input each tick
        self.assertIn("var fighter: KofFighter", script)
        self.assertIn("var parser: InputParser", script)
        self.assertIn("func setup(target: KofFighter) -> void:", script)
        self.assertIn("func update_controller(delta: float) -> void:", script)
        # Maps motion + button to a move id and calls fighter.request_move
        self.assertIn("fighter.request_move", script)
        # Maps special move motions (qcf = hadouken, dp = shoryuken)
        self.assertIn('"hadouken"', script)
        self.assertIn('"shoryuken"', script)

    # --- Stage E: power gauge + super + MAX mode ---

    def test_kof_fighter_power_gauge_resource_exists(self) -> None:
        self.assertTrue((ROOT / "games/kof_fighter/scripts/power_gauge.gd").exists())

    def test_kof_fighter_power_gauge_tracks_stocks_and_max(self) -> None:
        script = read("games/kof_fighter/scripts/power_gauge.gd")

        self.assertIn("class_name PowerGauge", script)
        self.assertIn("extends Resource", script)
        # 0..MAX_POWER bar plus a 0..3 stock counter
        self.assertIn("const MAX_POWER", script)
        self.assertIn("const MAX_STOCK", script)
        self.assertIn("var gauge: int", script)
        self.assertIn("var stock: int", script)
        # Gain converts gauge into stock; spend consumes stock for supers
        self.assertIn("func gain(amount: int) -> void:", script)
        self.assertIn("func spend(count: int) -> bool:", script)
        self.assertIn("func is_max() -> bool:", script)

    def test_kof_fighter_fighter_uses_power_gauge_for_supers(self) -> None:
        script = read("games/kof_fighter/scripts/fighter.gd")
        # Fighter exposes the gauge to controllers/HUD
        self.assertIn("var power: PowerGauge", script)
        # Supers cost stock; the fighter checks before allowing them
        self.assertIn("power.spend", script)

    def test_kof_fighter_main_scene_shows_power_gauge(self) -> None:
        scene = read("games/kof_fighter/scenes/Main.tscn")
        self.assertIn("PowerGauge", scene)

    # --- Stage F: AI opponent + round/match flow ---

    def test_kof_fighter_stage_f_files_exist(self) -> None:
        for path in [
            "games/kof_fighter/scripts/ai_controller.gd",
        ]:
            self.assertTrue((ROOT / path).exists(), f"missing {path}")

    def test_kof_fighter_ai_controller_uses_state_machine(self) -> None:
        script = read("games/kof_fighter/scripts/ai_controller.gd")

        self.assertIn("class_name AiController", script)
        self.assertIn("extends Node", script)
        # KOF-pattern: AI is a behavior that writes move ids into the fighter
        self.assertIn("var fighter: KofFighter", script)
        self.assertIn("var target: KofFighter", script)
        self.assertIn("enum AIState", script)
        # States covering approach / poke / attack / retreat / defend
        for state in ["APPROACH", "ATTACK", "RETREAT", "DEFEND"]:
            self.assertIn(state, script)
        self.assertIn("func setup(self_fighter: KofFighter, foe: KofFighter) -> void:", script)
        self.assertIn("func update_ai(delta: float) -> void:", script)

    def test_kof_fighter_main_directs_rounds_and_match(self) -> None:
        script = read("games/kof_fighter/scripts/main.gd")

        # Round-state machine (intro/fight/KO/time-over/round-over/match-over)
        self.assertIn("enum RoundState", script)
        for state in ["INTRO", "FIGHT", "KO", "MATCH_OVER"]:
            self.assertIn(state, script)
        # Best-of-3 (first to 2 round wins)
        self.assertIn("ROUNDS_TO_WIN", script)
        self.assertIn("var player_round_wins", script)
        self.assertIn("var enemy_round_wins", script)
        # Round timer
        self.assertIn("ROUND_TIME", script)
        self.assertIn("var time_left", script)
        # AI controller is driven from the match
        self.assertIn("var ai: AiController", script)
        self.assertIn("ai.update_ai", script)

    def test_kof_fighter_main_scene_runs_as_main_scene(self) -> None:
        # The match must be runnable: project.godot's main_scene points at it.
        project = read("project.godot")
        self.assertIn('run/main_scene="res://games/kof_fighter/scenes/Main.tscn"', project)


if __name__ == "__main__":
    unittest.main()
