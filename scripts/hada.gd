class_name Hada
extends Node2D

var _jugador: Node2D = null
var _t: float = 0.0
var _vida: float = 90.0  # si no la recoges, se va a los 90 segundos
var _usada: bool = false


func _ready() -> void:
	add_to_group("hadas")
	_jugador = get_tree().get_first_node_in_group("jugador")


func _process(delta: float) -> void:
	_t += delta
	_vida -= delta
	queue_redraw()
	if _vida <= 0.0:
		queue_free()
		return
	if _usada or not is_instance_valid(_jugador):
		return
	if global_position.distance_to(_jugador.global_position) <= 40.0:
		_recoger()


func _recoger() -> void:
	_usada = true
	var lineas: Array = _jugador.recompensa_hada()
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null:
		hud.mostrar_recompensa("¡Un hada te bendice!", lineas)
	queue_free()


func _draw() -> void:
	var y := sin(_t * 2.5) * 5.0
	var aleteo := 1.0 + 0.25 * sin(_t * 18.0)
	draw_circle(Vector2(0, y), 22.0, Color(1.0, 0.9, 0.5, 0.18))
	draw_circle(Vector2(-10, y - 4), 7.0 * aleteo, Color(0.7, 0.9, 1.0, 0.75))
	draw_circle(Vector2(10, y - 4), 7.0 * aleteo, Color(0.7, 0.9, 1.0, 0.75))
	draw_circle(Vector2(0, y), 7.0, Color(1.0, 0.95, 0.6))
	draw_circle(Vector2(0, y), 3.0, Color(1, 1, 1))
