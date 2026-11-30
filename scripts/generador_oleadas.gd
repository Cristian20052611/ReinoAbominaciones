extends Node

@export var escena_enemigo: PackedScene
@export var distancia_aparicion: float = 750.0
@export var max_enemigos: int = 300
@export var tiempo: float = 0.0  # segundos de partida
@export var intervalo_elite: float = 45.0
# Opciones para probar sin esperar (desmárcalas después)
@export var probar_cofres: bool = false
@export var probar_hada: bool = false
@export var probar_jefes: bool = false  # jefes a los 10, 25 y 40 s, con poca vida

# Nivel 1: minijefes en el minuto 5 y 10, jefe en el minuto 15
var hitos: Array = [
	{"t": 300.0, "tipo": "troll"},
	{"t": 600.0, "tipo": "ent"},
	{"t": 900.0, "tipo": "rey_goblin"},
]

var hud_jefe: HudJefe
var _hito_actual: int = 0
var _reloj: float = 0.0
var _reloj_elite: float = 0.0
var _reloj_hada: float = 0.0
var _proxima_hada: float = 150.0


func _ready() -> void:
	hud_jefe = HudJefe.new()
	add_child(hud_jefe)

	_proxima_hada = randf_range(120.0, 180.0)
	if probar_hada:
		_proxima_hada = 3.0
	if probar_cofres:
		_cofres_de_prueba.call_deferred()
	if probar_jefes:
		hitos[0]["t"] = 10.0
		hitos[1]["t"] = 25.0
		hitos[2]["t"] = 40.0


func _process(delta: float) -> void:
	tiempo += delta
	_reloj += delta
	_reloj_elite += delta
	_reloj_hada += delta

	var minutos := tiempo / 60.0
	var intervalo := maxf(0.35, 0.8 - minutos * 0.03)

	if _reloj >= intervalo:
		_reloj = 0.0
		var cantidad := 1 + int(minutos / 2.0)
		for i in cantidad:
			_generar(minutos, false)

	if _reloj_elite >= intervalo_elite:
		_reloj_elite = 0.0
		_generar(minutos, true)

	if _reloj_hada >= _proxima_hada:
		_reloj_hada = 0.0
		_proxima_hada = randf_range(120.0, 180.0)
		_generar_hada()

	if _hito_actual < hitos.size() and tiempo >= hitos[_hito_actual]["t"]:
		_generar_jefe(hitos[_hito_actual]["tipo"])
		_hito_actual += 1


# Tipo de enemigo común según el minuto de la partida
func _tipo_comun(minutos: float) -> String:
	var pesos := {"goblin": 60.0}
	if minutos >= 1.0:
		pesos["lobo"] = 30.0
	if minutos >= 2.0:
		pesos["slime"] = 20.0
	var total := 0.0
	for p in pesos.values():
		total += p
	var r := randf() * total
	for id in pesos:
		r -= pesos[id]
		if r <= 0.0:
			return id
	return "goblin"


func _generar(minutos: float, elite: bool) -> void:
	if escena_enemigo == null:
		return
	if get_tree().get_nodes_in_group("enemigos").size() >= max_enemigos:
		return
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		return

	var e = escena_enemigo.instantiate()
	var tipo := "orco" if elite else _tipo_comun(minutos)
	# +5% de vida por cada minuto que pasa
	e.configurar(tipo, 1.0 + 0.05 * minutos)
	get_tree().current_scene.add_child(e)
	# Aparece fuera de la pantalla, en un ángulo al azar alrededor del jugador
	e.global_position = jugador.global_position + Vector2.from_angle(randf() * TAU) * distancia_aparicion


func _generar_jefe(id: String) -> void:
	if escena_enemigo == null:
		return
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		return

	var e = escena_enemigo.instantiate()
	e.configurar(id)
	if probar_jefes:
		e.vida *= 0.15
		e.vida_max = e.vida
	get_tree().current_scene.add_child(e)
	e.global_position = jugador.global_position + Vector2.from_angle(randf() * TAU) * 500.0
	hud_jefe.anunciar("¡Aparece %s!" % e.nombre_enemigo)
	hud_jefe.mostrar_jefe(e.nombre_enemigo, e.vida_max)


func _generar_hada() -> void:
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		return
	var h := Hada.new()
	get_tree().current_scene.add_child(h)
	h.global_position = jugador.global_position + Vector2.from_angle(randf() * TAU) * randf_range(400.0, 600.0)


func _cofres_de_prueba() -> void:
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		return
	var tipos := ["bronce", "plata", "oro"]
	for i in tipos.size():
		Cofre.soltar(tipos[i], jugador.global_position + Vector2(-140.0 + 140.0 * i, -150.0), get_tree())
