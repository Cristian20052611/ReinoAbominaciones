class_name Cofre
extends Node2D

var tipo: String = "bronce"

var _jugador: Node2D = null
var _t: float = 0.0
var _abierto: bool = false


# Atajo para crear un cofre desde cualquier script: Cofre.soltar("oro", posicion, get_tree())
static func soltar(tipo_cofre: String, posicion: Vector2, arbol: SceneTree) -> void:
	var c := Cofre.new()
	c.tipo = tipo_cofre
	arbol.current_scene.add_child(c)
	c.global_position = posicion


func _ready() -> void:
	add_to_group("cofres")
	_jugador = get_tree().get_first_node_in_group("jugador")


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if _abierto or not is_instance_valid(_jugador):
		return
	if global_position.distance_to(_jugador.global_position) <= 36.0:
		_abrir()


func _abrir() -> void:
	_abierto = true
	var datos: Dictionary = Juego.COFRES[tipo]
	var lineas: Array = _jugador.recompensa_cofre(tipo)
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null:
		hud.mostrar_recompensa(datos["nombre"], lineas)
	queue_free()


func _draw() -> void:
	var c: Color = Juego.COFRES[tipo]["color"]
	var y := sin(_t * 3.0) * 3.0
	draw_rect(Rect2(-14, -4 + y, 28, 18), c.darkened(0.35))
	draw_rect(Rect2(-14, -12 + y, 28, 10), c)
	draw_rect(Rect2(-3, -6 + y, 6, 8), Color(1, 0.95, 0.6))
	draw_rect(Rect2(-14, -12 + y, 28, 26), Color(0, 0, 0, 0.7), false, 2.0)
