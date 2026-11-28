extends Node2D


func _draw() -> void:
	var color := Color(1, 1, 1, 0.15)
	for i in range(-2000, 2001, 100):
		draw_line(Vector2(i, -2000), Vector2(i, 2000), color, 2.0)
		draw_line(Vector2(-2000, i), Vector2(2000, i), color, 2.0)
