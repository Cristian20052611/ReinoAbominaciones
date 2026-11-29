extends ArmaBase

@export var angulo_arco: float = 150.0

var _dir: Vector2 = Vector2.RIGHT
var _brillo: float = 0.0
var _radio: float = 70.0
var _lado: float = 1.0


func _init() -> void:
	danio = 7.0
	enfriamiento = 0.6
	alcance = 70.0


func _process(delta: float) -> void:
	super._process(delta)
	if _brillo > 0.0:
		_brillo = maxf(_brillo - delta * 6.0, 0.0)
		queue_redraw()


func atacar() -> void:
	_dir = direccion_objetivo()
	var golpes := 2 + cantidad_extra
	for i in golpes:
		_golpear()
		_lado = -_lado
		await get_tree().create_timer(0.12).timeout
		if not is_inside_tree():
			return


func _golpear() -> void:
	_radio = alcance_final()
	var mitad := deg_to_rad(angulo_arco) / 2.0
	for e in enemigos_en_alcance():
		if not is_instance_valid(e):
			continue
		var hacia: Vector2 = (e.global_position - global_position).normalized()
		if absf(_dir.angle_to(hacia)) <= mitad:
			var d := danio_final()
			e.recibir_danio(d)
			# Maestría: sangrado
			if es_maestra() and is_instance_valid(e) and e.has_method("aplicar_sangrado"):
				e.aplicar_sangrado(d * 0.8, 3.0)
	_brillo = 1.0
	queue_redraw()


func _draw() -> void:
	if _brillo <= 0.0:
		return
	var perp: Vector2 = _dir.orthogonal()
	var s: float = escala_area()
	for k: float in [-1.0, 0.0, 1.0]:
		var inicio: Vector2 = _dir * _radio * 0.25 + perp * (k * 14.0 * s)
		var fin: Vector2 = _dir * _radio * 0.95 + perp * (k * 22.0 * s + _lado * 10.0)
		draw_line(inicio, fin, Color(1, 0.85, 0.5, _brillo), 4.0)
