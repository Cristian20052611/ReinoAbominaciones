class_name ProyectilEnemigo
extends Node2D

var direccion: Vector2 = Vector2.RIGHT
var velocidad: float = 230.0
var danio: int = 8
var _vida: float = 4.0


func _process(delta: float) -> void:
	_vida -= delta
	if _vida <= 0.0:
		queue_free()
		return

	global_position += direccion * velocidad * delta

	var jugador := get_tree().get_first_node_in_group("jugador")
	if jugador != null and global_position.distance_to(jugador.global_position) <= 18.0:
		jugador.recibir_danio(danio)
		queue_free()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 9.0, Color(0.25, 0.7, 0.2))
	draw_circle(Vector2.ZERO, 4.5, Color(0.85, 1.0, 0.55))
