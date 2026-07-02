class_name GuandanRules
extends RefCounted

const CardModelLib := preload("res://games/guandan/scripts/card_model.gd")

enum HandType { INVALID, SINGLE, PAIR, TRIPLE, TRIPLE_WITH_PAIR, STRAIGHT, PAIRS_RUN, TRIPLES_RUN, BOMB, STRAIGHT_FLUSH, JOKER_BOMB }

static func analyze(cards: Array, level_rank: String) -> Dictionary:
	var sorted := CardModelLib.sort_cards(cards, level_rank)
	var size := sorted.size()
	if size == 0:
		return invalid(sorted)
	if is_joker_bomb(sorted):
		return hand(HandType.JOKER_BOMB, sorted, 4, 99, true)
	if is_straight_flush(sorted, level_rank):
		return hand(HandType.STRAIGHT_FLUSH, sorted, size, highest_sequence_strength(sorted), true)
	var counts := count_by_rank(sorted)
	if counts.size() == 1:
		var strength := CardModelLib.rank_strength(str(sorted[0]["rank"]), level_rank)
		if size == 1:
			return hand(HandType.SINGLE, sorted, 1, strength, false)
		if size == 2:
			return hand(HandType.PAIR, sorted, 2, strength, false)
		if size == 3:
			return hand(HandType.TRIPLE, sorted, 3, strength, false)
		return hand(HandType.BOMB, sorted, size, strength, true)
	if size == 5 and has_group_sizes(counts, [2, 3]):
		return hand(HandType.TRIPLE_WITH_PAIR, sorted, 5, grouped_strength(counts, 3, level_rank), false)
	if is_straight(sorted, level_rank):
		return hand(HandType.STRAIGHT, sorted, size, highest_sequence_strength(sorted), false)
	if is_pairs_run(sorted, level_rank):
		return hand(HandType.PAIRS_RUN, sorted, size, highest_sequence_strength(sorted), false)
	if is_triples_run(sorted, level_rank):
		return hand(HandType.TRIPLES_RUN, sorted, size, highest_sequence_strength(sorted), false)
	return invalid(sorted)

static func invalid(cards: Array) -> Dictionary:
	return {"type": HandType.INVALID, "cards": cards, "length": cards.size(), "main_strength": -1, "is_bomb": false}

static func hand(hand_type: HandType, cards: Array, length: int, main_strength: int, is_bomb: bool) -> Dictionary:
	return {"type": hand_type, "cards": cards, "length": length, "main_strength": main_strength, "is_bomb": is_bomb}

static func count_by_rank(cards: Array) -> Dictionary:
	var counts := {}
	for card in cards:
		var rank := str(card["rank"])
		counts[rank] = counts.get(rank, 0) + 1
	return counts

static func has_group_sizes(counts: Dictionary, sizes: Array[int]) -> bool:
	var found: Array[int] = []
	for rank in counts:
		found.append(counts[rank])
	found.sort()
	return found == sizes

static func grouped_strength(counts: Dictionary, group_size: int, level_rank: String) -> int:
	for rank in counts:
		if counts[rank] == group_size:
			return CardModelLib.rank_strength(str(rank), level_rank)
	return -1

static func is_joker_bomb(cards: Array) -> bool:
	if cards.size() != 4:
		return false
	for card in cards:
		if card["rank"] != "BJ" and card["rank"] != "RJ":
			return false
	return true

static func is_straight(cards: Array, level_rank: String) -> bool:
	if level_rank == "":
		return false
	if cards.size() < 5:
		return false
	return sequence_counts_are(cards, 1)

static func is_pairs_run(cards: Array, level_rank: String) -> bool:
	if level_rank == "":
		return false
	if cards.size() < 6 or cards.size() % 2 != 0:
		return false
	return sequence_counts_are(cards, 2)

static func is_triples_run(cards: Array, level_rank: String) -> bool:
	if level_rank == "":
		return false
	if cards.size() < 6 or cards.size() % 3 != 0:
		return false
	return sequence_counts_are(cards, 3)

static func is_straight_flush(cards: Array, level_rank: String) -> bool:
	if cards.size() < 5:
		return false
	var suit: String = str(cards[0]["suit"])
	for card in cards:
		if card["suit"] != suit:
			return false
	return is_straight(cards, level_rank)

static func sequence_counts_are(cards: Array, required_count: int) -> bool:
	var counts := count_by_rank(cards)
	var strengths: Array[int] = []
	for rank in counts:
		if counts[rank] != required_count:
			return false
		if rank == "BJ" or rank == "RJ":
			return false
		strengths.append(CardModelLib.natural_sequence_strength(str(rank)))
	strengths.sort()
	for i in range(1, strengths.size()):
		if strengths[i] != strengths[i - 1] + 1:
			return false
	return true

static func highest_sequence_strength(cards: Array) -> int:
	var high := -1
	for card in cards:
		high = max(high, CardModelLib.natural_sequence_strength(str(card["rank"])))
	return high

static func can_play(selection: Array, last_play: Dictionary, level_rank: String) -> bool:
	var candidate := analyze(selection, level_rank)
	if candidate["type"] == HandType.INVALID:
		return false
	if last_play.is_empty():
		return true
	return beats(candidate, last_play, level_rank)

static func beats(candidate: Dictionary, current: Dictionary, level_rank: String) -> bool:
	if level_rank == "":
		return false
	if candidate.type == HandType.INVALID:
		return false
	if current.is_empty() or current.type == HandType.INVALID:
		return true
	if candidate.type == HandType.JOKER_BOMB:
		return current.type != HandType.JOKER_BOMB
	if current.type == HandType.JOKER_BOMB:
		return false
	if candidate.type == HandType.STRAIGHT_FLUSH and current.type == HandType.BOMB:
		return current.length <= 5
	if candidate.type == HandType.BOMB and current.type == HandType.STRAIGHT_FLUSH:
		return candidate.length >= 6
	if candidate.is_bomb and current.is_bomb:
		var candidate_bomb := bomb_strength(candidate)
		var current_bomb := bomb_strength(current)
		if candidate_bomb == current_bomb:
			return candidate.main_strength > current.main_strength
		return candidate_bomb > current_bomb
	if candidate.is_bomb and not current.is_bomb:
		return true
	if not candidate.is_bomb and current.is_bomb:
		return false
	if not comparable_shape(candidate, current):
		return false
	return candidate.main_strength > current.main_strength

static func comparable_shape(candidate: Dictionary, current: Dictionary) -> bool:
	return candidate.type == current.type and candidate.length == current.length

static func bomb_strength(hand_data: Dictionary) -> int:
	if hand_data.type == HandType.JOKER_BOMB:
		return 100
	if hand_data.type == HandType.STRAIGHT_FLUSH:
		return 6
	if hand_data.type == HandType.BOMB:
		return int(hand_data.length)
	return 0

static func find_hint(hand: Array, last_play: Dictionary, level_rank: String) -> Array:
	if hand.is_empty() or level_rank == "":
		return []
	var candidates := candidate_combinations(hand)
	var best: Array = []
	var best_data := {}
	for candidate in candidates:
		var data := analyze(candidate, level_rank)
		if data.type == HandType.INVALID:
			continue
		var legal := last_play.is_empty() or beats(data, last_play, level_rank)
		if not legal:
			continue
		if best.is_empty() or is_lower_choice(data, best_data):
			best = candidate
			best_data = data
	return best

static func is_lower_choice(candidate: Dictionary, current: Dictionary) -> bool:
	if candidate.is_bomb != current.is_bomb:
		return not candidate.is_bomb
	if candidate.length != current.length:
		return candidate.length < current.length
	return candidate.main_strength < current.main_strength

static func candidate_combinations(hand_cards: Array) -> Array:
	var sorted := CardModelLib.sort_cards(hand_cards, "2")
	var combos: Array = []
	var n := sorted.size()
	for i in range(n):
		combos.append([sorted[i]])
	for i in range(n):
		for j in range(i + 1, n):
			combos.append([sorted[i], sorted[j]])
	for i in range(n):
		for j in range(i + 1, n):
			for k in range(j + 1, n):
				combos.append([sorted[i], sorted[j], sorted[k]])
	for i in range(n):
		for j in range(i + 1, n):
			for k in range(j + 1, n):
				for l in range(k + 1, n):
					combos.append([sorted[i], sorted[j], sorted[k], sorted[l]])
	for i in range(n):
		for j in range(i + 1, n):
			for k in range(j + 1, n):
				for l in range(k + 1, n):
					for m in range(l + 1, n):
						combos.append([sorted[i], sorted[j], sorted[k], sorted[l], sorted[m]])
	return combos
