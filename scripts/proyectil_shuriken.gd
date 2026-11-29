class_name ProyectilShuriken
extends Node2D

var danio: float = 6.0
var velocidad: float = 420.0
var escala: float = 1.0
var direccion: Vector2 = Vector2.RIGHT
var perfora: bool = false

var _vida: float = 1.4
var _golpeados: Dictionary = {}


func _process(delta: float) -> void:
	_vida -= delta
	if _vida <= 0.0:
		queue_free()
		return

	rotation += 14.0 * delta
	global_position += direccion * velocidad * delta

	var radio := 14.0 * escala
	for e in get_tree().get_nodes_in_group("enemigos"):
		if _golpeados.has(e):
			continue
		if global_position.distance_to(e.global_position) <= radio:
			_golpeados[e] = true
			e.recibir_danio(danio)
			if not perfora:
				queue_free()
				return


func _draw() -> void:
	var pts := PackedVector2Array()
	for i in 8:
		var r := (10.0 if i % 2 == 0 else 4.0) * escala
		pts.append(Vector2.from_angle(PI / 4.0 * i) * r)
	draw_colored_polygon(pts, Color(0.75, 0.8, 0.85))
	draw_circle(Vector2.ZERO, 2.0 * escala, Color(0.2, 0.2, 0.25))
