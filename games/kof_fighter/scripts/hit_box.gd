## A type-tagged collision rectangle.
##
## KOF objects carry up to 4 boxes per entity (Box0..Box3) and a HitBoxFlag
## bitfield selects which are active each frame (see kof97react Action.s). A
## single box can be reclassified frame-by-frame (body -> attack mid-move),
## which is far more flexible than separate hitbox/hurtbox nodes.
class_name HitBox
extends Resource

enum BoxType { BODY, ATTACK, THROW, CLASH }

@export var box_type: int = BoxType.BODY
@export var rect: Rect2 = Rect2(0.0, 0.0, 0.0, 0.0)
# True when this box should register this frame. Mirrors the HitBoxFlag bit
# that would be set in byte 4 of a KOF Mov record.
@export var active: bool = true


static func make(box_type: int, rect: Rect2, active: bool = true) -> HitBox:
	var box := HitBox.new()
	box.box_type = box_type
	box.rect = rect
	box.active = active
	return box
