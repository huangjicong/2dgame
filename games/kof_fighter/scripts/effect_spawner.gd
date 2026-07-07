## Effect factory table.
##
## Mirrors kof97react's ExtendEffectRoutineTable (Action.s): an index maps each
## effect id (hit spark, block spark, screen shake, power max) to a spawn
## routine in 20_effect.s. The FA opcode in a frame record calls into this
## table. Effects are short-lived pooled Node2D children that free themselves.
class_name EffectSpawner
extends Node2D

enum EffectId { HIT_SPARK, BLOCK_SPARK, SCREEN_SHAKE, POWER_MAX, DUST }


func spawn(effect_id: int, position: Vector2, facing: int) -> void:
	match effect_id:
		EffectId.HIT_SPARK:
			_spawn_spark(position, facing, Color(1.0, 0.85, 0.25, 1.0), 16.0)
			_spawn_impact_ring(position, Color(1.0, 0.92, 0.42, 0.9), 12.0)
			_spawn_flash(position, Color(1.0, 1.0, 1.0, 0.65))
		EffectId.BLOCK_SPARK:
			_spawn_spark(position, facing, Color(0.6, 0.85, 1.0, 1.0), 10.0)
			_spawn_block_flash(position)
			_spawn_flash(position, Color(0.55, 0.85, 1.0, 0.45))
		EffectId.SCREEN_SHAKE:
			_shake_screen(6.0, 14)
		EffectId.POWER_MAX:
			_spawn_power_aura(position)
		EffectId.DUST:
			_spawn_spark(position, facing, Color(0.78, 0.78, 0.72, 1.0), 8.0)


# --- Sparks (hit/block feedback) -------------------------------------------

func _spawn_spark(origin: Vector2, facing: int, color: Color, size: float) -> void:
	var spark := Line2D.new()
	spark.name = "Spark"
	spark.width = 4.0
	spark.default_color = color
	spark.z_index = 20
	# A short star/burst shape, flipped with the attacker.
	var pts := PackedVector2Array([
		Vector2(-size, 0), Vector2(0, -size * 0.6),
		Vector2(size * float(facing), 0), Vector2(0, size * 0.6),
		Vector2(-size, 0),
	])
	spark.points = pts
	spark.global_position = origin
	add_child(spark)
	# Flash + fade + free via a tween (one-shot).
	var tween := create_tween()
	tween.tween_property(spark, "modulate:a", 0.0, 0.18)
	tween.tween_callback(spark.queue_free)


func _spawn_flash(origin: Vector2, color: Color) -> void:
	var flash := Polygon2D.new()
	flash.name = "ImpactFlash"
	flash.color = color
	flash.z_index = 19
	flash.polygon = PackedVector2Array([
		Vector2(-10, -5), Vector2(12, -10), Vector2(18, 5),
		Vector2(4, 14), Vector2(-14, 8),
	])
	flash.global_position = origin
	add_child(flash)
	var tween := create_tween()
	tween.tween_property(flash, "scale", Vector2(1.8, 1.8), 0.12)
	tween.parallel().tween_property(flash, "modulate:a", 0.0, 0.12)
	tween.tween_callback(flash.queue_free)


func _spawn_block_flash(origin: Vector2) -> void:
	var flash := Polygon2D.new()
	flash.name = "BlockFlash"
	flash.color = Color(0.45, 0.8, 1.0, 0.55)
	flash.z_index = 19
	flash.polygon = PackedVector2Array([
		Vector2(-8, -18), Vector2(12, -12), Vector2(16, 12), Vector2(-10, 18),
	])
	flash.global_position = origin
	add_child(flash)
	var tween := create_tween()
	tween.tween_property(flash, "scale", Vector2(1.35, 1.35), 0.14)
	tween.parallel().tween_property(flash, "modulate:a", 0.0, 0.14)
	tween.tween_callback(flash.queue_free)


func _spawn_impact_ring(origin: Vector2, color: Color, radius: float) -> void:
	var ring := Line2D.new()
	ring.name = "ImpactRing"
	ring.width = 2.5
	ring.default_color = color
	ring.z_index = 18
	ring.closed = true
	var pts := PackedVector2Array()
	for i in 16:
		var a := TAU * float(i) / 16.0
		pts.append(Vector2(cos(a), sin(a)) * radius)
	ring.points = pts
	ring.global_position = origin
	add_child(ring)
	var tween := create_tween()
	tween.tween_property(ring, "scale", Vector2(2.4, 2.4), 0.18).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.18)
	tween.tween_callback(ring.queue_free)


# --- Screen shake (impact) -------------------------------------------------

func _shake_screen(amplitude: float, ticks: int) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var original := camera.position
	var tween := create_tween()
	for i in ticks:
		var decay := 1.0 - float(i) / float(ticks)
		var offset := Vector2(randf_range(-amplitude, amplitude), randf_range(-amplitude, amplitude)) * decay
		tween.tween_property(camera, "position", original + offset, 0.016)
	tween.tween_property(camera, "position", original, 0.05)


# --- Power MAX aura burst --------------------------------------------------

func _spawn_power_aura(origin: Vector2) -> void:
	var ring := Line2D.new()
	ring.name = "PowerMaxAura"
	ring.width = 3.0
	ring.default_color = Color(1.0, 0.78, 0.18, 1.0)
	ring.z_index = 18
	ring.closed = true
	var pts := PackedVector2Array()
	var radius := 8.0
	for i in 12:
		var a := TAU * float(i) / 12.0
		pts.append(Vector2(cos(a), sin(a)) * radius)
	ring.points = pts
	ring.global_position = origin
	add_child(ring)
	var tween := create_tween()
	tween.tween_property(ring, "scale", Vector2(3.5, 3.5), 0.3).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.3)
	tween.tween_callback(ring.queue_free)
