extends ArmaBase

@export var ancho: float = 14.0

var _dir: Vector2 = Vector2.RIGHT
var _brillo: float = 0.0
var _largo: float = 450.0


func _init() -> void:
	danio = 14.0
	enfriamiento = 1.8
	alcance = 450.0


func _process(delta: float) -> void:
	super._process(delta)
	if _brillo > 0.0:
		_brillo = maxf(_brillo - delta * 3.0, 0.0)
		queue_redraw()


func atacar() -> void:
	_dir = direccion_objetivo()
	_largo = alcance_final()
	var radio := ancho * escala_area()
	for e in get_tree().get_nodes_in_group("enemigos"):
		var v: Vector2 = e.global_position - global_position
		var t := v.dot(_dir)
		if t >= 0.0 and t <= _largo and absf(v.cross(_dir)) <= radio:
			e.recibir_danio(danio_final())
	_brillo = 1.0
	queue_redraw()


func _draw() -> void:
	if _brillo <= 0.0:
		return
	var w := ancho * escala_area()
	draw_line(Vector2.ZERO, _dir * _largo, Color(0.3, 0.9, 1.0, _brillo * 0.35), w * 2.0)
	draw_line(Vector2.ZERO, _dir * _largo, Color(0.8, 1.0, 1.0, _brillo), maxf(w * 0.5, 3.0))
