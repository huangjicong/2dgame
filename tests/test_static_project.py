from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[1]


def read(path: str) -> str:
    return (ROOT / path).read_text(encoding="utf-8")


class StaticProjectTests(unittest.TestCase):
    def test_project_declares_main_scene(self) -> None:
        project = read("project.godot")

        self.assertIn('config/name="Star Typing Adventure"', project)
        self.assertIn('run/main_scene="res://games/star_typing_adventure/scenes/Main.tscn"', project)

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


if __name__ == "__main__":
    unittest.main()
