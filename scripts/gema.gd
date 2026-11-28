class_name Gema
extends Node2D

var valor: int = 1
var _jugador: Node2D = null
var _atraida: bool = false
var _velocidad: float = 0.0


func _ready() -> void:
	_jugador = get_tree().get_first_node_in_group("jugador")


func _process(delta: float) -> void:
	if _jugador == null or not is_instance_valid(_jugador):
		return

	var distancia := global_position.distance_to(_jugador.global_position)
	if distancia <= _jugador.rango_recoleccion:
		_atraida = true

	if _atraida:
		_velocidad = minf(_velocidad + 900.0 * delta, 700.0)
		global_position = global_position.move_toward(_jugador.global_position, _velocidad * delta)
		if distancia <= 14.0:
			_jugador.ganar_xp(valor)
			queue_free()


func _draw() -> void:
	var color := Color(0.3, 0.9, 0.4)  # verde: 1 de experiencia
	if valor >= 25:
		color = Color(0.95, 0.25, 0.25)  # roja
	elif valor >= 5:
		color = Color(0.3, 0.6, 1.0)  # azul
	draw_circle(Vector2.ZERO, 6.0, color)
	draw_circle(Vector2(-1.5, -1.5), 2.0, Color(1, 1, 1, 0.8))
