## Per-tick hit resolution.
##
## Each tick the match asks the HitSystem to compare an attacker's active attack
## boxes against a defender's body boxes (KOF Box0..Box3 with type tags). On
## overlap it applies damage/knockback, grants hitstop to both fighters (KOF
## FreezeDelayTime), spawns a spark via EffectSpawner, awards power, and tracks
## the combo counter. landed_targets prevents the same move from hitting the
## same defender twice.
class_name HitSystem
extends Node2D

var effect_spawner: EffectSpawner = null
# move_id (per attacker) -> Array of fighters already hit by the current move.
var landed_targets: Dictionary = {}
# Combo counter for the attacker currently chaining into the defender.
var combo_count: int = 0
var combo_attacker: Object = null


func setup(spawner: EffectSpawner) -> void:
	effect_spawner = spawner


# Returns true if a hit landed this tick.
func resolve_hits(attacker: KofFighter, defender: KofFighter) -> bool:
	if attacker == null or defender == null or not defender.is_alive():
		return false
	if attacker == defender:
		return false
	var attack_boxes := _world_attack_boxes(attacker)
	if attack_boxes.is_empty():
		return false
	var body_boxes := _world_body_boxes(defender)
	if body_boxes.is_empty():
		return false
	# Already hit this defender with the current move -> no repeat.
	if _already_hit(attacker, defender):
		return false
	for arect in attack_boxes:
		for brect in body_boxes:
			if boxes_overlap(arect, brect):
				_apply_hit(attacker, defender, arect.get_center())
				return true
	return false


func boxes_overlap(a: Rect2, b: Rect2) -> bool:
	return a.intersects(b, true)


func reset_combo() -> void:
	combo_count = 0
	combo_attacker = null


func clear_landed(attacker: KofFighter) -> void:
	landed_targets.erase(attacker)


# --- Internals -------------------------------------------------------------

func _apply_hit(attacker: KofFighter, defender: KofFighter, contact: Vector2) -> void:
	var move := attacker.character.get_move(attacker.current_move_id)
	var damage := 5
	var knockback := Vector2(220.0, -60.0)
	if move != null:
		if defender.can_block(move, attacker):
			_apply_block(attacker, defender, move, contact)
			return
		damage = move.damage
		knockback = move.knockback
	knockback.x = absf(knockback.x) * float(attacker.facing)
	# Mark this defender as already hit by the current move.
	_mark_landed(attacker, defender)
	# Hitstop on both sides (KOF FreezeDelayTime): the attacker also freezes,
	# which is what gives fighting games their "impact".
	attacker.interpreter.apply_hitstop(KofFighter.HITSTOP_ON_HIT)
	defender.receive_hit(damage, knockback, attacker)
	# Attacker gains power on hit; combo counter ticks up if same defender.
	attacker.gain_power(6)
	_track_combo(attacker, defender)
	if effect_spawner != null:
		effect_spawner.spawn(EffectSpawner.EffectId.HIT_SPARK, contact, attacker.facing)
		effect_spawner.spawn(EffectSpawner.EffectId.BLOCK_SPARK, contact + Vector2(0.0, -8.0), attacker.facing)
		effect_spawner.spawn(EffectSpawner.EffectId.SCREEN_SHAKE, contact, attacker.facing)


func _apply_block(attacker: KofFighter, defender: KofFighter, move: MoveData, contact: Vector2) -> void:
	_mark_landed(attacker, defender)
	attacker.interpreter.apply_hitstop(KofFighter.HITSTOP_ON_BLOCK)
	defender.receive_block(move, attacker)
	attacker.gain_power(2)
	reset_combo()
	if effect_spawner != null:
		effect_spawner.spawn(EffectSpawner.EffectId.BLOCK_SPARK, contact, attacker.facing)


func _track_combo(attacker: KofFighter, defender: KofFighter) -> void:
	if combo_attacker != attacker:
		combo_attacker = attacker
		combo_count = 1
	else:
		combo_count += 1
	attacker.combo_count = combo_count


func _mark_landed(attacker: KofFighter, defender: KofFighter) -> void:
	if not landed_targets.has(attacker):
		landed_targets[attacker] = []
	(landed_targets[attacker] as Array).append(defender)


func _already_hit(attacker: KofFighter, defender: KofFighter) -> bool:
	if not landed_targets.has(attacker):
		return false
	return (landed_targets[attacker] as Array).has(defender)


func _world_attack_boxes(fighter: KofFighter) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for box in fighter.interpreter.get_active_hitboxes():
		if box.box_type == HitBox.BoxType.ATTACK:
			out.append(_to_world_rect(fighter, box.rect))
	return out


func _world_body_boxes(fighter: KofFighter) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for box in fighter.interpreter.get_active_hitboxes():
		if box.box_type == HitBox.BoxType.BODY:
			out.append(_to_world_rect(fighter, box.rect))
	# Every fighter always has an implicit body capsule for being-hit purposes,
	# even when the current frame declares no body box (e.g. idle). This keeps
	# defense working during moves that forgot to declare a body box.
	if out.is_empty():
		out.append(Rect2(
			fighter.global_position + Vector2(-18.0 * float(fighter.facing), -70.0),
			Vector2(36.0, 70.0),
		))
	return out


func _to_world_rect(fighter: KofFighter, local: Rect2) -> Rect2:
	# Hitboxes are authored in fighter-local space; flip x with facing.
	var origin := fighter.global_position
	var pos := Vector2(
		origin.x + local.position.x * float(fighter.facing),
		origin.y + local.position.y,
	)
	var size := Vector2(local.size.x, local.size.y)
	if fighter.facing < 0:
		# Mirror the rect around the fighter origin on x.
		pos.x = origin.x - local.position.x - local.size.x
		size.x = local.size.x
	return Rect2(pos, size)
