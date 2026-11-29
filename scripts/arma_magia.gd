extends ArmaBase

@export var cantidad: int = 1
@export var velocidad_proyectil: float = 320.0


func _init() -> void:
	danio = 9.0
	enfriamiento = 1.0
	alcance = 400.0


func atacar() -> void:
	var objetivos := _objetivos_ordenados()
	if objetivos.is_empty():
		return
	for i in cantidad + cantidad_extra:
		var p := ProyectilMagico.new()
		p.danio = danio_final()
		p.velocidad = velocidad_proyectil
		p.escala = escala_area()
		p.explosivo = es_maestra()
		p.objetivo = objetivos[i % objetivos.size()]
		get_tree().current_scene.add_child(p)
		p.global_position = global_position
		p.direccion = (p.objetivo.global_position - global_position).normalized()


# Los más cercanos primero: con varios proyectiles, cada uno va a un enemigo distinto
func _objetivos_ordenados() -> Array:
	var lista := enemigos_en_alcance()
	lista.sort_custom(func(a, b):
		return global_position.distance_squared_to(a.global_position) < global_position.distance_squared_to(b.global_position))
	return lista
