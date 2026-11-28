extends Node

@export var escena_enemigo: PackedScene
@export var distancia_aparicion: float = 750.0
@export var max_enemigos: int = 300
@export var tiempo: float = 0.0  # segundos de partida (puedes subirlo para probar)

var _reloj: float = 0.0


func _process(delta: float) -> void:
	tiempo += delta
	_reloj += delta

	var minutos := tiempo / 60.0
	var intervalo := maxf(0.35, 0.8 - minutos * 0.03)

	if _reloj >= intervalo:
		_reloj = 0.0
		var cantidad := 1 + int(minutos / 2.0)
		for i in cantidad:
			_generar(minutos)


func _generar(minutos: float) -> void:
	if escena_enemigo == null:
		return
	if get_tree().get_nodes_in_group("enemigos").size() >= max_enemigos:
		return
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		return

	var e = escena_enemigo.instantiate()
	# +5% de vida por cada minuto que pasa
	e.vida = e.vida * (1.0 + 0.05 * minutos)
	get_tree().current_scene.add_child(e)
	# Aparece fuera de la pantalla, en un ángulo al azar alrededor del jugador
	e.global_position = jugador.global_position + Vector2.from_angle(randf() * TAU) * distancia_aparicion
