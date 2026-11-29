extends CharacterBody2D

signal vida_cambiada(vida_actual: int, vida_maxima: int)
signal xp_cambiada(xp_actual: int, xp_necesaria: int, nivel: int)
signal subio_nivel(nivel: int)
signal murio

@export var velocidad: float = 200.0
@export var vida_max: int = 100
@export var tiempo_invulnerable: float = 0.5
@export var rango_recoleccion: float = 160.0
@export var cura_al_matar: int = 0

var vida: int
var invulnerable: bool = false
var ultima_direccion: Vector2 = Vector2.RIGHT

var nivel: int = 1
var xp: int = 0
var xp_necesaria: int = 10

# Estadísticas que leen las armas
var bonus_danio: float = 0.0
var mult_alcance: float = 1.0
var mult_enfriamiento: float = 1.0
var prob_critico: float = 0.0

# Rasgos de los personajes
var reduccion_danio: float = 0.0
var revive_disponible: bool = false
var bono_por_mejora: float = 0.0
var mejoras_tomadas: int = 0

var _color_base: Color = Color.WHITE


func _ready() -> void:
	add_to_group("jugador")
	_configurar_personaje()
	vida = vida_max
	xp_necesaria = _calcular_xp(nivel)
	vida_cambiada.emit(vida, vida_max)
	xp_cambiada.emit(xp, xp_necesaria, nivel)


func _configurar_personaje() -> void:
	# Quitamos las armas de prueba que puso la escena
	for hijo in get_children():
		if hijo is ArmaBase:
			hijo.queue_free()

	var datos: Dictionary = Juego.PERSONAJES[Juego.personaje_actual]
	vida_max = datos["vida"]
	velocidad = datos["velocidad"]
	_color_base = datos["color"]
	$Sprite2D.modulate = _color_base
	equipar_arma(datos["arma"])

	match Juego.personaje_actual:
		"caballero":
			reduccion_danio = 0.2
		"brujo":
			mult_enfriamiento = 0.9
		"lobo":
			cura_al_matar = 1
		"esqueleto":
			revive_disponible = true
		"robot":
			bono_por_mejora = 0.15
		"ninja":
			prob_critico = 0.1


func equipar_arma(id: String) -> void:
	var ruta: String = Juego.ARMAS.get(id, "")
	if ruta == "":
		return
	var arma: Node = load(ruta).new()
	arma.name = "Arma_" + id
	add_child(arma)


func _physics_process(_delta: float) -> void:
	var direccion := Input.get_vector("izquierda", "derecha", "arriba", "abajo")
	if direccion == Vector2.ZERO:
		direccion = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	if direccion != Vector2.ZERO:
		ultima_direccion = direccion.normalized()

	velocity = direccion * velocidad
	move_and_slide()

	if direccion.x != 0.0:
		$Sprite2D.flip_h = direccion.x < 0.0


# Experiencia necesaria para pasar del nivel n al n+1: 10 * n^1.5
func _calcular_xp(n: int) -> int:
	return roundi(10.0 * pow(n, 1.5))


func ganar_xp(cantidad: int) -> void:
	xp += cantidad
	while xp >= xp_necesaria:
		xp -= xp_necesaria
		nivel += 1
		xp_necesaria = _calcular_xp(nivel)
		subio_nivel.emit(nivel)
	xp_cambiada.emit(xp, xp_necesaria, nivel)


func multiplicador_danio() -> float:
	return 1.0 + bonus_danio + bono_por_mejora * mejoras_tomadas


func es_critico() -> bool:
	return randf() < prob_critico


func aplicar_mejora(id: String) -> void:
	mejoras_tomadas += 1
	match id:
		"danio":
			bonus_danio += 0.2
		"cadencia":
			mult_enfriamiento *= 0.88
		"velocidad":
			velocidad *= 1.1
		"vida":
			vida_max += 20
			vida += 20
			vida_cambiada.emit(vida, vida_max)
		"alcance":
			mult_alcance = minf(mult_alcance + 0.25, 2.5)
		"iman":
			rango_recoleccion *= 1.4


func curar(cantidad: int) -> void:
	if vida <= 0:
		return
	vida = mini(vida + cantidad, vida_max)
	vida_cambiada.emit(vida, vida_max)


func al_matar_enemigo() -> void:
	if cura_al_matar > 0:
		curar(cura_al_matar)


func recibir_danio(cantidad: int) -> void:
	if invulnerable or vida <= 0:
		return

	var real := maxi(roundi(cantidad * (1.0 - reduccion_danio)), 1)
	vida = maxi(vida - real, 0)
	vida_cambiada.emit(vida, vida_max)

	if vida == 0:
		if revive_disponible:
			revive_disponible = false
			vida = maxi(roundi(vida_max * 0.3), 1)
			vida_cambiada.emit(vida, vida_max)
			_hacer_invulnerable(2.0)
			return
		murio.emit()
		set_physics_process(false)
		return

	_hacer_invulnerable(tiempo_invulnerable)


func _hacer_invulnerable(segundos: float) -> void:
	invulnerable = true
	$Sprite2D.modulate = Color(1, 0.4, 0.4)
	await get_tree().create_timer(segundos).timeout
	if not is_inside_tree():
		return
	invulnerable = false
	$Sprite2D.modulate = _color_base
