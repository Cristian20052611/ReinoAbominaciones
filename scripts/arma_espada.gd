extends ArmaBase

@export var angulo_arco: float = 120.0

var _brillo: float = 0.0
var _dir: Vector2 = Vector2.RIGHT


func _process(delta: float) -> void:
	super._process(delta)
	if _brillo > 0.0:
		_brillo = maxf(_brillo - delta * 5.0, 0.0)
		queue_redraw()


func atacar() -> void:
	_dir = direccion_objetivo()
	var mitad := deg_to_rad(angulo_arco) / 2.0
	for e in enemigos_en_alcance():
		var hacia: Vector2 = (e.global_position - global_position).normalized()
		if absf(_dir.angle_to(hacia)) <= mitad:
			e.recibir_danio(danio_final())
	_brillo = 1.0
	queue_redraw()


func _draw() -> void:
	if _brillo <= 0.0:
		return
	var mitad := deg_to_rad(angulo_arco) / 2.0
	var centro := _dir.angle()
	draw_arc(Vector2.ZERO, alcance, centro - mitad, centro + mitad, 24, Color(1, 1, 1, _brillo), 6.0)
