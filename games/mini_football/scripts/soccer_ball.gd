class_name SoccerBall
extends Node2D

var visual_radius := 14.0
var roll_angle := 0.0

func set_roll_from_velocity(velocity: Vector2, delta: float) -> void:
	roll_angle += velocity.length() * delta / maxf(visual_radius, 1.0)
	rotation = roll_angle
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, visual_radius, Color(0.96, 0.96, 0.9, 1.0))
	draw_circle(Vector2.ZERO, visual_radius * 0.34, Color(0.05, 0.05, 0.06, 1.0))
	for i in range(5):
		var angle := TAU * float(i) / 5.0
		var outer := Vector2(cos(angle), sin(angle)) * visual_radius * 0.72
		var side := Vector2(cos(angle + 0.62), sin(angle + 0.62)) * visual_radius * 0.42
		draw_line(outer, side, Color(0.05, 0.05, 0.06, 1.0), 2.0)
	draw_arc(Vector2.ZERO, visual_radius * 0.72, 0.0, TAU, 40, Color(0.05, 0.05, 0.06, 1.0), 1.4)
