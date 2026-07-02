class_name AIPlayer
extends RefCounted

const CardModelLib := preload("res://games/guandan/scripts/card_model.gd")
const GuandanRules := preload("res://games/guandan/scripts/guandan_rules.gd")

static func choose_play(hand: Array, last_play: Dictionary, level_rank: String) -> Array:
	if last_play.is_empty():
		return choose_opening(hand, level_rank)
	return GuandanRules.find_hint(hand, last_play, level_rank)

static func choose_opening(hand: Array, level_rank: String) -> Array:
	var sorted := CardModelLib.sort_cards(hand, level_rank)
	for size in [1, 2, 3, 5]:
		var candidates := GuandanRules.candidate_combinations(sorted)
		var best: Array = []
		var best_data := {}
		for candidate in candidates:
			if candidate.size() != size:
				continue
			var data := GuandanRules.analyze(candidate, level_rank)
			if data.type == GuandanRules.HandType.INVALID or data.is_bomb:
				continue
			if best.is_empty() or GuandanRules.is_lower_choice(data, best_data):
				best = candidate
				best_data = data
		if not best.is_empty():
			return best
	return GuandanRules.find_hint(sorted, {}, level_rank)
