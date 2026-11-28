class_name ProyectilMagico
extends Node2D

var danio: float = 9.0
var velocidad: float = 320.0
var escala: float = 1.0
var objetivo: Node2D = null
var direccion: Vector2 = Vector2.RIGHT
var _vida: float = 3.0


func _process(delta: float) -> void:
	_vida -= delta
	if _vida <= 0.0:
		queue_free()
		return

	if not is_instance_valid(objetivo):
		objetivo = _buscar_cercano()

	if is_instance_valid(objetivo):
		var deseada := (objetivo.global_position - global_position).normalized()
		direccion = direccion.lerp(deseada, minf(8.0 * delta, 1.0)).normalized()
		if global_position.distance_to(objetivo.global_position) <= 18.0 * escala:
			objetivo.recibir_danio(danio)
			queue_free()
			return

	global_position += direccion * velocidad * delta


func _buscar_cercano() -> Node2D:
	var cercano: Node2D = null
	var mejor := 400.0 * escala
	for e in get_tree().get_nodes_in_group("enemigos"):
		var d := global_position.distance_to(e.global_position)
		if d < mejor:
			mejor = d
			cercano = e
	return cercano


func _draw() -> void:
	draw_circle(Vector2.ZERO, 8.0 * escala, Color(0.6, 0.35, 1.0))
	draw_circle(Vector2.ZERO, 4.0 * escala, Color(1, 1, 1))
