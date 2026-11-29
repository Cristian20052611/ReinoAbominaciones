extends ArmaBase

@export var angulo_arco: float = 120.0

var _brillo: float = 0.0
var _dir: Vector2 = Vector2.RIGHT
var _radio_dibujo: float = 90.0
var _arco_dibujo: float = 120.0


# Cada "+1 golpe" ensancha el arco 40 grados
func angulo_final() -> float:
	return minf(angulo_arco + 40.0 * cantidad_extra, 340.0)


func _process(delta: float) -> void:
	super._process(delta)
	if _brillo > 0.0:
		_brillo = maxf(_brillo - delta * 4.0, 0.0)
		queue_redraw()


func atacar() -> void:
	_dir = direccion_objetivo()
	_radio_dibujo = alcance_final()
	_arco_dibujo = angulo_final()
	var mitad := deg_to_rad(_arco_dibujo) / 2.0
	for e in enemigos_en_alcance():
		var hacia: Vector2 = (e.global_position - global_position).normalized()
		if absf(_dir.angle_to(hacia)) <= mitad:
			e.recibir_danio(danio_final())
	if es_maestra():
		_onda_choque()
	_brillo = 1.0
	queue_redraw()


# Maestría: onda que daña a todos alrededor
func _onda_choque() -> void:
	var r := alcance_final() * 1.4
	for e in get_tree().get_nodes_in_group("enemigos"):
		if is_instance_valid(e) and global_position.distance_to(e.global_position) <= r:
			e.recibir_danio(danio_final() * 0.5)
	var fx := EfectoCirculo.new()
	fx.radio_max = r
	fx.color = Color(1.0, 0.95, 0.6)
	get_tree().current_scene.add_child(fx)
	fx.global_position = global_position


func _draw() -> void:
	if _brillo <= 0.0:
		return
	var mitad := deg_to_rad(_arco_dibujo) / 2.0
	var centro := _dir.angle()
	var puntos := PackedVector2Array([Vector2.ZERO])
	for i in 25:
		var a := centro - mitad + (mitad * 2.0) * float(i) / 24.0
		puntos.append(Vector2.from_angle(a) * _radio_dibujo)
	draw_colored_polygon(puntos, Color(1, 1, 1, 0.22 * _brillo))
	draw_arc(Vector2.ZERO, _radio_dibujo, centro - mitad, centro + mitad, 24, Color(1, 1, 1, _brillo), 4.0)
