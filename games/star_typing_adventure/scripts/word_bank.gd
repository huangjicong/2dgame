class_name WordBank
extends RefCounted

const LETTERS: Array[String] = ["a", "s", "d", "f", "j", "k", "l", "m", "r", "t", "p", "n"]
const SHORT_WORDS: Array[String] = ["cat", "dog", "sun", "book", "jump", "fish", "tree", "moon", "red", "blue", "star", "rain", "cake", "duck"]
const COMMON_WORDS: Array[String] = ["apple", "happy", "planet", "little", "garden", "yellow", "school", "friend", "rocket", "summer"]

static func pick_letter() -> String:
	return LETTERS.pick_random()

static func pick_target(score: int) -> String:
	var roll := randf()
	if score < 80:
		return pick_letter()
	if score < 220:
		return SHORT_WORDS.pick_random() if roll < 0.65 else pick_letter()
	if roll < 0.50:
		return SHORT_WORDS.pick_random()
	if roll < 0.85:
		return COMMON_WORDS.pick_random()
	return pick_letter()

static func get_spawn_interval(score: int) -> float:
	return maxf(0.85, 1.65 - float(score) / 450.0)

static func get_fall_speed(score: int) -> float:
	return minf(100.0, 56.0 + float(score) / 14.0)

static func get_max_targets(score: int) -> int:
	if score < 120:
		return 3
	if score < 320:
		return 4
	return 5
