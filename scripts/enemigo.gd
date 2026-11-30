extends CharacterBody2D

@export var velocidad: float = 80.0
@export var vida: float = 20.0
@export var danio: int = 5
@export var valor_xp: int = 3
@export var prob_cofre: float = 0.005

var tipo: String = "goblin"
var nombre_enemigo: String = "Goblin"
var comportamiento: String = "normal"
var es_jefe: bool = false
var final_nivel: bool = false
var cofre_garantizado: String = ""
var vida_max: float = 20.0

var objetivo: Node2D = null
var _color_base: Color = Color.WHITE
var _muerto: bool = false

var _sangrado_dps: float = 0.0
var _sangrado_t: float = 0.0
var _sangrado_tick: float = 0.0

# Habilidades de los jefes
var _estado: String = "normal"  # normal, aviso, embistiendo
var _t_estado: float = 0.0
var _t_embestida: float = 0.0
var _dir_embestida: Vector2 = Vector2.RIGHT
var _t_aros: float = 0.0
var _t_invocar: float = 0.0
var _fase2: bool = false


# Se llama ANTES de agregarlo a la escena
func configurar(id: String, mult_vida: float = 1.0) -> void:
	var d: Dictionary = Juego.TIPOS[id]
	tipo = id
	nombre_enemigo = d["nombre"]
	velocidad = d["velocidad"]
	vida = d["vida"] * mult_vida
	vida_max = vida
	danio = d["danio"]
	valor_xp = d["xp"]
	prob_cofre = d.get("prob_cofre", 0.005)
	comportamiento = d.get("comportamiento", "normal")
	cofre_garantizado = d.get("cofre", "")
	es_jefe = d.get("jefe", false)
	final_nivel = d.get("final_nivel", false)
	scale = Vector2.ONE * d["escala"]
	$Sprite2D.modulate = d["color"]


func _ready() -> void:
	add_to_group("enemigos")
	objetivo = get_tree().get_first_node_in_group("jugador")
	_color_base = $Sprite2D.modulate
	if vida_max < vida:
		vida_max = vida


func _physics_process(delta: float) -> void:
	_procesar_sangrado(delta)
	if _muerto or not is_instance_valid(objetivo):
		return

	match comportamiento:
		"embestida":
			_embestida(delta, 4.5, 3.2)
		"aros":
			_perseguir(velocidad)
			_t_aros += delta
			if _t_aros >= 3.0:
				_t_aros = 0.0
				_disparar_aro(8)
		"rey":
			_comportamiento_rey(delta)
		_:
			_perseguir(velocidad)

	for cuerpo in $Hitbox.get_overlapping_bodies():
		if cuerpo.is_in_group("jugador"):
			cuerpo.recibir_danio(danio)


func _perseguir(vel: float) -> void:
	var direccion := (objetivo.global_position - global_position).normalized()
	velocity = direccion * vel
	move_and_slide()


# Persigue, avisa con un destello blanco y embiste en línea recta
func _embestida(delta: float, cada: float, mult: float) -> void:
	match _estado:
		"normal":
			_t_embestida += delta
			_perseguir(velocidad)
			if _t_embestida >= cada:
				_estado = "aviso"
				_t_estado = 0.6
				_dir_embestida = (objetivo.global_position - global_position).normalized()
				$Sprite2D.modulate = Color(2.5, 2.5, 2.5)
		"aviso":
			_t_estado -= delta
			if _t_estado <= 0.0:
				_estado = "embistiendo"
				_t_estado = 0.7
		"embistiendo":
			_t_estado -= delta
			velocity = _dir_embestida * velocidad * mult
			move_and_slide()
			if _t_estado <= 0.0:
				_estado = "normal"
				_t_embestida = 0.0
				$Sprite2D.modulate = _color_base


func _comportamiento_rey(delta: float) -> void:
	_embestida(delta, 4.0 if _fase2 else 5.5, 3.0)

	_t_invocar += delta
	if _t_invocar >= (6.0 if _fase2 else 9.0):
		_t_invocar = 0.0
		_invocar(4)

	if _fase2:
		_t_aros += delta
		if _t_aros >= 4.0:
			_t_aros = 0.0
			_disparar_aro(10)
	elif vida <= vida_max * 0.5:
		_fase2 = true
		velocidad *= 1.25
		var h = get_tree().get_first_node_in_group("hud_jefe")
		if h != null:
			h.anunciar("¡El Rey Goblin se enfurece!")


func _disparar_aro(n: int) -> void:
	var giro := randf() * TAU
	for i in n:
		var p := ProyectilEnemigo.new()
		p.direccion = Vector2.from_angle(giro + TAU * float(i) / float(n))
		p.danio = maxi(int(danio * 0.6), 5)
		get_tree().current_scene.add_child(p)
		p.global_position = global_position


func _invocar(n: int) -> void:
	var escena: PackedScene = load("res://scenes/enemigo.tscn")
	for i in n:
		var e = escena.instantiate()
		e.configurar("goblin")
		e.valor_xp = 1
		e.prob_cofre = 0.0
		get_tree().current_scene.add_child(e)
		e.global_position = global_position + Vector2.from_angle(randf() * TAU) * 90.0


func _procesar_sangrado(delta: float) -> void:
	if _sangrado_t <= 0.0:
		return
	_sangrado_t -= delta
	_sangrado_tick += delta
	if _sangrado_tick >= 0.5:
		_sangrado_tick = 0.0
		recibir_danio(_sangrado_dps * 0.5)


func aplicar_sangrado(dps: float, duracion: float) -> void:
	_sangrado_dps = dps
	_sangrado_t = duracion


func recibir_danio(cantidad: float) -> void:
	if _muerto:
		return
	if is_instance_valid(objetivo) and objetivo.has_method("al_hacer_danio"):
		objetivo.al_hacer_danio(cantidad)
	vida -= cantidad

	if es_jefe:
		var h = get_tree().get_first_node_in_group("hud_jefe")
		if h != null:
			h.actualizar_jefe(maxf(vida, 0.0))

	if vida <= 0.0:
		_morir()
		return

	# No pisamos el destello de aviso de la embestida
	if _estado != "normal":
		return
	$Sprite2D.modulate = Color(3, 3, 3)
	var tween := create_tween()
	tween.tween_property($Sprite2D, "modulate", _color_base, 0.15)


func _morir() -> void:
	_muerto = true
	_soltar_gema()
	_soltar_cofre()
	if is_instance_valid(objetivo) and objetivo.has_method("al_matar_enemigo"):
		objetivo.al_matar_enemigo()
	if es_jefe:
		var h = get_tree().get_first_node_in_group("hud_jefe")
		if h != null:
			h.ocultar_jefe()
			if final_nivel:
				h.mostrar_victoria("¡Nivel 1 superado!", "Derrotaste al %s" % nombre_enemigo)
	queue_free()


func _soltar_gema() -> void:
	var g := Gema.new()
	g.valor = valor_xp
	get_tree().current_scene.add_child(g)
	g.global_position = global_position


func _soltar_cofre() -> void:
	# Minijefes y jefes: cofre garantizado
	if cofre_garantizado != "":
		Cofre.soltar(cofre_garantizado, global_position + Vector2(0, 14), get_tree())
		return
	var suerte := 1.0
	if is_instance_valid(objetivo) and "mult_cofres" in objetivo:
		suerte = objetivo.mult_cofres
	if randf() < prob_cofre * suerte:
		Cofre.soltar("bronce", global_position + Vector2(0, 14), get_tree())
