extends CharacterBody2D

@export var velocidad: float = 80.0
@export var vida: float = 20.0
@export var danio: int = 5
@export var valor_xp: int = 3

var objetivo: Node2D = null
var _color_base: Color
var _muerto: bool = false
var _sangrado_dps: float = 0.0
var _sangrado_t: float = 0.0
var _sangrado_tick: float = 0.0


func _ready() -> void:
	add_to_group("enemigos")
	objetivo = get_tree().get_first_node_in_group("jugador")
	_color_base = $Sprite2D.modulate


func _physics_process(delta: float) -> void:
	# Sangrado: pierde vida cada medio segundo
	if _sangrado_t > 0.0:
		_sangrado_t -= delta
		_sangrado_tick += delta
		if _sangrado_tick >= 0.5:
			_sangrado_tick = 0.0
			recibir_danio(_sangrado_dps * 0.5)

	if _muerto or not is_instance_valid(objetivo):
		return

	var direccion := (objetivo.global_position - global_position).normalized()
	velocity = direccion * velocidad
	move_and_slide()

	for cuerpo in $Hitbox.get_overlapping_bodies():
		if cuerpo.is_in_group("jugador"):
			cuerpo.recibir_danio(danio)


func aplicar_sangrado(dps: float, duracion: float) -> void:
	_sangrado_dps = dps
	_sangrado_t = duracion


func recibir_danio(cantidad: float) -> void:
	if _muerto:
		return
	if is_instance_valid(objetivo) and objetivo.has_method("al_hacer_danio"):
		objetivo.al_hacer_danio(cantidad)
	vida -= cantidad
	if vida <= 0.0:
		_muerto = true
		_soltar_gema()
		if is_instance_valid(objetivo) and objetivo.has_method("al_matar_enemigo"):
			objetivo.al_matar_enemigo()
		queue_free()
		return
	$Sprite2D.modulate = Color(3, 3, 3)
	var tween := create_tween()
	tween.tween_property($Sprite2D, "modulate", _color_base, 0.15)


func _soltar_gema() -> void:
	var g := Gema.new()
	g.valor = valor_xp
	get_tree().current_scene.add_child(g)
	g.global_position = global_position
