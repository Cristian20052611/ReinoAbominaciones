extends ArmaBase


func _init() -> void:
	danio = 10.0
	enfriamiento = 1.5
	alcance = 260.0


func atacar() -> void:
	var n := 1 + cantidad_extra
	var base := direccion_objetivo()
	for i in n:
		var t := 0.0 if n == 1 else float(i) / float(n - 1) - 0.5
		var p := ProyectilHueso.new()
		p.danio = danio_final()
		p.escala = escala_area()
		p.distancia_max = alcance_final()
		p.dueno = get_parent()
		p.max_tramos = 3 if es_maestra() else 2
		p.direccion = base.rotated(deg_to_rad(40.0) * t)
		get_tree().current_scene.add_child(p)
		p.global_position = global_position
