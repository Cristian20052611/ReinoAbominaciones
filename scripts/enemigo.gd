extends CharacterBody2D

@export var velocidad: float = 80.0
@export var vida: int = 20
@export var danio: int = 5

var objetivo: Node2D = null


func _ready() -> void:
	add_to_group("enemigos")
	objetivo = get_tree().get_first_node_in_group("jugador")


func _physics_process(_delta: float) -> void:
	if objetivo == null:
		return

	var direccion := (objetivo.global_position - global_position).normalized()
	velocity = direccion * velocidad
	move_and_slide()

	for cuerpo in $Hitbox.get_overlapping_bodies():
		if cuerpo.is_in_group("jugador"):
			cuerpo.recibir_danio(danio)
