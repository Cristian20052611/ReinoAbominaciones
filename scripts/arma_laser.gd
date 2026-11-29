extends ArmaBase

@export var ancho: float = 14.0

var _segmentos: Array = []  # pares [inicio, fin] en coordenadas del mundo
var _brillo: float = 0.0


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
	_segmentos.clear()
	var largo := alcance_final()
	for i in n:
		var t := 0.0 if n == 1 else float(i) / float(n - 1) - 0.5
		var d: Vector2 = base.rotated(deg_to_rad(16.0 * (n - 1)) * t)
		var fin := _rayo(global_position, d, largo)
		# Maestría: el rayo rebota una vez en su punto final
		if es_maestra():
			_rayo(fin, _direccion_rebote(fin, d), largo * 0.6)
	_brillo = 1.0
	queue_redraw()


# Dispara un rayo y devuelve su punto final
func _rayo(origen: Vector2, d: Vector2, largo: float) -> Vector2:
	var radio := ancho * escala_area()
	for e in get_tree().get_nodes_in_group("enemigos"):
		if not is_instance_valid(e):
			continue
		var v: Vector2 = e.global_position - origen
		var a_lo_largo := v.dot(d)
		if a_lo_largo >= 0.0 and a_lo_largo <= largo and absf(v.cross(d)) <= radio:
			e.recibir_danio(danio_final())
	var fin := origen + d * largo
	_segmentos.append([origen, fin])
	return fin


# El rebote va hacia el enemigo más cercano al punto final (o se desvía)
func _direccion_rebote(desde: Vector2, d: Vector2) -> Vector2:
	var mejor: Node2D = null
	var dist := 350.0
	for e in get_tree().get_nodes_in_group("enemigos"):
		var x := desde.distance_to(e.global_position)
		if x < dist:
			dist = x
			mejor = e
	if mejor != null:
		return (mejor.global_position - desde).normalized()
	var signo := 1.0 if randf() < 0.5 else -1.0
	return d.rotated(deg_to_rad(110.0) * signo)


func _draw() -> void:
	if _brillo <= 0.0:
		return
	var w := ancho * escala_area()
	for s in _segmentos:
		var a: Vector2 = to_local(s[0])
		var b: Vector2 = to_local(s[1])
		draw_line(a, b, Color(0.3, 0.9, 1.0, _brillo * 0.35), w * 2.0)
		draw_line(a, b, Color(0.8, 1.0, 1.0, _brillo), maxf(w * 0.5, 3.0))
