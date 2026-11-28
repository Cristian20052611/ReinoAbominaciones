extends CharacterBody2D

signal vida_cambiada(vida_actual: int, vida_maxima: int)
signal murio

@export var velocidad: float = 200.0
@export var vida_max: int = 100
@export var tiempo_invulnerable: float = 0.5

var vida: int
var invulnerable: bool = false


func _ready() -> void:
	add_to_group("jugador")
	vida = vida_max
	vida_cambiada.emit(vida, vida_max)


func _physics_process(_delta: float) -> void:
	var direccion := Input.get_vector("izquierda", "derecha", "arriba", "abajo")
	if direccion == Vector2.ZERO:
		direccion = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	velocity = direccion * velocidad
	move_and_slide()

	if direccion.x != 0.0:
		$Sprite2D.flip_h = direccion.x < 0.0


func recibir_danio(cantidad: int) -> void:
	if invulnerable or vida <= 0:
		return

	vida = maxi(vida - cantidad, 0)
	print("Vida: ", vida)  # temporal, para ver el daño en Salida
	vida_cambiada.emit(vida, vida_max)

	if vida == 0:
		murio.emit()
		set_physics_process(false)
		return

	invulnerable = true
	$Sprite2D.modulate = Color(1, 0.4, 0.4)
	await get_tree().create_timer(tiempo_invulnerable).timeout
	if not is_inside_tree():
		return
	invulnerable = false
	$Sprite2D.modulate = Color.WHITE
