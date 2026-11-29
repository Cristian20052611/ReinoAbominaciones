class_name EfectoCirculo
extends Node2D

var radio_max: float = 100.0
var color: Color = Color(1, 1, 1)
var duracion: float = 0.35
var _t: float = 0.0


func _process(delta: float) -> void:
	_t += delta
	if _t >= duracion:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var k := _t / duracion
	var r := radio_max * (0.2 + 0.8 * k)
	draw_circle(Vector2.ZERO, r, Color(color, 0.25 * (1.0 - k)))
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 40, Color(color, 1.0 - k), 4.0)
