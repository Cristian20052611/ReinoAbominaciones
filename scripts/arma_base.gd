class_name ArmaBase
extends Node2D

@export var nombre_arma: String = "Arma"
@export var danio: float = 12.0
@export var enfriamiento: float = 1.2
@export var alcance: float = 90.0

var nivel: int = 1
var _tiempo: float = 0.0


func _process(delta: float) -> void:
	_tiempo = minf(_tiempo + delta, enfriamiento)
	# Ataca solo cuando está lista Y hay un enemigo al alcance
	if _tiempo >= enfriamiento and enemigo_mas_cercano() != null:
		_tiempo = 0.0
		atacar()


# Cada arma reemplaza esta función con su propio ataque
func atacar() -> void:
	pass


# Multiplicador de alcance y área del jugador (1.0 = sin mejoras)
func escala_area() -> float:
	var jugador := get_parent()
	if "mult_alcance" in jugador:
		return jugador.mult_alcance
	return 1.0


# Alcance real del arma: el base multiplicado por las mejoras
func alcance_final() -> float:
	return alcance * escala_area()


func danio_final() -> float:
	var jugador := get_parent()
	if "bonus_danio" in jugador:
		return danio * (1.0 + jugador.bonus_danio)
	return danio


func enemigos_en_alcance() -> Array:
	var lista: Array = []
	var radio := alcance_final()
	for e in get_tree().get_nodes_in_group("enemigos"):
		if global_position.distance_to(e.global_position) <= radio:
			lista.append(e)
	return lista


func enemigo_mas_cercano() -> Node2D:
	var cercano: Node2D = null
	var mejor := alcance_final()
	for e in get_tree().get_nodes_in_group("enemigos"):
		var d := global_position.distance_to(e.global_position)
		if d <= mejor:
			mejor = d
			cercano = e
	return cercano


# Dirección hacia el enemigo más cercano (si no hay, hacia donde miras)
func direccion_objetivo() -> Vector2:
	var e := enemigo_mas_cercano()
	if e != null:
		return (e.global_position - global_position).normalized()
	return direccion_jugador()


func direccion_jugador() -> Vector2:
	var jugador := get_parent()
	if "ultima_direccion" in jugador:
		return jugador.ultima_direccion
	return Vector2.RIGHT
