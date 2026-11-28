extends CharacterBody2D

@export var velocidad: float = 200.0
@export var vida_max: int = 100

var vida: int = vida_max


func _ready() -> void:
	vida = vida_max


func _physics_process(_delta: float) -> void:
	var direccion := Input.get_vector("izquierda", "derecha", "arriba", "abajo")

	# Si no se pulsa WASD, se leen las flechas (y también el mando)
	if direccion == Vector2.ZERO:
		direccion = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	velocity = direccion * velocidad
	move_and_slide()

	if direccion.x != 0.0:
		$Sprite2D.flip_h = direccion.x < 0.0
