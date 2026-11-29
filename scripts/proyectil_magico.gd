class_name ProyectilMagico
extends Node2D

var danio: float = 9.0
var velocidad: float = 320.0
var escala: float = 1.0
var explosivo: bool = false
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
			_impactar()
			return

	global_position += direccion * velocidad * delta


func _impactar() -> void:
	var centro := objetivo.global_position
	objetivo.recibir_danio(danio)
	# Maestría: explota y daña a los cercanos
	if explosivo:
		var radio := 80.0 * escala
		for e in get_tree().get_nodes_in_group("enemigos"):
			if e != objetivo and is_instance_valid(e) and centro.distance_to(e.global_position) <= radio:
				e.recibir_danio(danio * 0.6)
		var fx := EfectoCirculo.new()
		fx.radio_max = radio
		fx.color = Color(0.7, 0.4, 1.0)
		get_tree().current_scene.add_child(fx)
		fx.global_position = centro
	queue_free()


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
	if explosivo:
		draw_arc(Vector2.ZERO, 12.0 * escala, 0.0, TAU, 20, Color(1.0, 0.6, 1.0), 2.0)
