class_name CardModel
extends RefCounted

const SUITS := ["S", "H", "C", "D"]
const RANKS := ["2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K", "A"]
const JOKERS := ["BJ", "RJ"]
const SUIT_SYMBOLS := {"S": "♠", "H": "♥", "C": "♣", "D": "♦", "J": ""}

static func build_deck() -> Array[Dictionary]:
	var deck: Array[Dictionary] = []
	for deck_index in range(2):
		for suit in SUITS:
			for rank in RANKS:
				deck.append({"suit": suit, "rank": rank, "deck": deck_index})
		for joker in JOKERS:
			deck.append({"suit": "J", "rank": joker, "deck": deck_index})
	return deck

static func rank_strength(rank: String, level_rank: String) -> int:
	if rank == "BJ":
		return 16
	if rank == "RJ":
		return 17
	if rank == level_rank:
		return 15
	var base_order := ["2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K", "A"]
	return base_order.find(rank) + 2

static func natural_sequence_strength(rank: String) -> int:
	return RANKS.find(rank) + 2

static func sort_cards(cards: Array, level_rank: String) -> Array:
	var sorted := cards.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_strength := rank_strength(str(a["rank"]), level_rank)
		var b_strength := rank_strength(str(b["rank"]), level_rank)
		if a_strength == b_strength:
			return str(a["suit"]) < str(b["suit"])
		return a_strength < b_strength
	)
	return sorted

static func card_label(card: Dictionary) -> String:
	if card["rank"] == "BJ":
		return "Black Joker"
	if card["rank"] == "RJ":
		return "Red Joker"
	return "%s%s" % [SUIT_SYMBOLS.get(card["suit"], ""), card["rank"]]

static func suit_symbol(card: Dictionary) -> String:
	return SUIT_SYMBOLS.get(card["suit"], "")

static func is_red(card: Dictionary) -> bool:
	return card["suit"] == "H" or card["suit"] == "D" or card["rank"] == "RJ"
