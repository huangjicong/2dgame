## A whole move (KOF "action").
##
## The interpreter walks `frames` in order; when it reaches the end it either
## loops back to frame 0 (loop=true) or signals finish (KOF opcodes FF/FE).
## `motion` + `button` define the command input in numpad notation, e.g.
## [2,3,6] + "P" = quarter-circle forward + punch. `kind` classifies the move
## for the cancel system and the power gauge cost.
class_name MoveData
extends Resource

enum MoveKind { NORMAL, SPECIAL, SUPER }
enum AttackLevel { MID, HIGH, LOW, AIR }

@export var display_name: String = ""
@export var kind: int = MoveKind.NORMAL
@export var frames: Array[FrameData] = []
@export var loop: bool = false
# Numpad-notation motion, e.g. [2,3,6] for down, down-forward, forward. Empty
# for moves triggered by a single button (light punch) or no input (idle).
@export var motion: Array[int] = []
@export var button: String = ""
@export var damage: int = 0
@export var knockback: Vector2 = Vector2.ZERO
@export var attack_level: int = AttackLevel.MID
# Power gauge cost in stock units (supers cost >= 1, everything else 0).
@export var power_cost: int = 0


func total_ticks() -> int:
	var total := 0
	for frame in frames:
		total += frame.span_ticks
	return total
