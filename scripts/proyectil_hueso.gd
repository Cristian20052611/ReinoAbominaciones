class_name ProyectilHueso
extends Node2D

var danio: float = 10.0
var velocidad: float = 300.0
var escala: float = 1.0
var distancia_max: float = 260.0
var direccion: Vector2 = Vector2.RIGHT
var dueno: Node2D = null

var _volviendo: bool = false
var _recorrido: float = 0.0
var _golpeados: Dictionary = {}


func _process(delta: float) -> void:
	rotation += 12.0 * delta

	if not _volviendo:
		var paso := velocidad * delta
		global_position += direccion * paso
		_recorrido += paso
		if _recorrido >= distancia_max:
			_volviendo = true
			_golpeados.clear()  # en la vuelta puede golpear otra vez
	else:
		if not is_instance_valid(dueno):
			queue_free()
			return
		var hacia := dueno.global_position - global_position
		if hacia.length() <= 16.0:
			queue_free()
			return
		global_position += hacia.normalized() * velocidad * delta

	_golpear()


func _golpear() -> void:
	var radio := 18.0 * escala
	for e in get_tree().get_nodes_in_group("enemigos"):
		if _golpeados.has(e):
			continue
		if global_position.distance_to(e.global_position) <= radio:
			_golpeados[e] = true
			e.recibir_danio(danio)


func _draw() -> void:
	var c := Color(0.95, 0.93, 0.85)
	draw_line(Vector2(-9, 0) * escala, Vector2(9, 0) * escala, c, 4.0 * escala)
	for x in [-9.0, 9.0]:
		for y in [-3.0, 3.0]:
			draw_circle(Vector2(x, y) * escala, 3.0 * escala, c)
