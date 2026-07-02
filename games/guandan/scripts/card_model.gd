class_name CardModel
extends RefCounted

const SUITS := ["S", "H", "C", "D"]
const RANKS := ["2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K", "A"]

static func build_deck() -> Array[Dictionary]:
	return []

static func rank_strength(rank: String, level_rank: String) -> int:
	return 0

static func sort_cards(cards: Array, level_rank: String) -> Array:
	return cards.duplicate()

static func card_label(card: Dictionary) -> String:
	return str(card.get("rank", ""))
