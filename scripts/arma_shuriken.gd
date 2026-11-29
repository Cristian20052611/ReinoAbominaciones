extends ArmaBase

@export var cantidad: int = 3
@export var abanico: float = 30.0
@export var velocidad_proyectil: float = 420.0


func _init() -> void:
	danio = 6.0
	enfriamiento = 0.9
	alcance = 500.0


func atacar() -> void:
	var base := direccion_objetivo()
	var n := cantidad + cantidad_extra
	for i in n:
		var t := 0.0 if n == 1 else float(i) / float(n - 1) - 0.5
		var p := ProyectilShuriken.new()
		p.danio = danio_final()
		p.velocidad = velocidad_proyectil
		p.escala = escala_area()
		p.perfora = es_maestra()
		p.direccion = base.rotated(deg_to_rad(abanico) * t)
		get_tree().current_scene.add_child(p)
		p.global_position = global_position
