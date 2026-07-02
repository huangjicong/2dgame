class_name AIPlayer
extends RefCounted

static func choose_play(hand: Array, last_play: Dictionary, level_rank: String) -> Array:
	return GuandanRules.find_hint(hand, last_play, level_rank)
