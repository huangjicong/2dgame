from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[1]


def read(path: str) -> str:
    return (ROOT / path).read_text(encoding="utf-8")


class StaticProjectTests(unittest.TestCase):
    def test_project_declares_main_scene(self) -> None:
        project = read("project.godot")

        self.assertIn('config/name="2D Game Collection"', project)
        self.assertIn('run/main_scene="res://games/guandan/scenes/Main.tscn"', project)

    def test_project_points_to_guandan_main_scene(self) -> None:
        project = read("project.godot")

        self.assertIn('run/main_scene="res://games/guandan/scenes/Main.tscn"', project)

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


if __name__ == "__main__":
    unittest.main()
