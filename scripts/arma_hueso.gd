extends ArmaBase


func _init() -> void:
	danio = 10.0
	enfriamiento = 1.5
	alcance = 260.0


func atacar() -> void:
	var p := ProyectilHueso.new()
	p.danio = danio_final()
	p.escala = escala_area()
	p.distancia_max = alcance_final()
	p.dueno = get_parent()
	p.direccion = direccion_objetivo()
	get_tree().current_scene.add_child(p)
	p.global_position = global_position
