class_name GuandanRules
extends RefCounted

enum HandType { INVALID, SINGLE, PAIR, TRIPLE, TRIPLE_WITH_PAIR, STRAIGHT, PAIRS_RUN, TRIPLES_RUN, BOMB, STRAIGHT_FLUSH, JOKER_BOMB }

static func analyze(cards: Array, level_rank: String) -> Dictionary:
	return {"type": HandType.INVALID, "cards": cards}

static func can_play(selection: Array, last_play: Dictionary, level_rank: String) -> bool:
	return false

static func beats(candidate: Dictionary, current: Dictionary, level_rank: String) -> bool:
	return false

static func find_hint(hand: Array, last_play: Dictionary, level_rank: String) -> Array:
	return []
