extends ArmaBase

@export var ancho: float = 14.0

var _dirs: Array = []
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


# Cada "+1 golpe" agrega un rayo en abanico
func atacar() -> void:
	var base := direccion_objetivo()
	var n := 1 + cantidad_extra
	_dirs.clear()
	_largo = alcance_final()
	var radio := ancho * escala_area()
	for i in n:
		var t := 0.0 if n == 1 else float(i) / float(n - 1) - 0.5
		var d: Vector2 = base.rotated(deg_to_rad(16.0 * (n - 1)) * t)
		_dirs.append(d)
		for e in get_tree().get_nodes_in_group("enemigos"):
			var v: Vector2 = e.global_position - global_position
			var largo_hacia := v.dot(d)
			if largo_hacia >= 0.0 and largo_hacia <= _largo and absf(v.cross(d)) <= radio:
				e.recibir_danio(danio_final())
	_brillo = 1.0
	queue_redraw()


func _draw() -> void:
	if _brillo <= 0.0:
		return
	var w := ancho * escala_area()
	for d: Vector2 in _dirs:
		draw_line(Vector2.ZERO, d * _largo, Color(0.3, 0.9, 1.0, _brillo * 0.35), w * 2.0)
		draw_line(Vector2.ZERO, d * _largo, Color(0.8, 1.0, 1.0, _brillo), maxf(w * 0.5, 3.0))
