class_name ArmaBase
extends Node2D

const MAX_NIVEL := 8

@export var nombre_arma: String = "Arma"
@export var danio: float = 12.0
@export var enfriamiento: float = 1.2
@export var alcance: float = 90.0

var nivel: int = 1
var mult_danio_arma: float = 1.0
var mult_cd_arma: float = 1.0
var mult_area_arma: float = 1.0
var cantidad_extra: int = 0
var _tiempo: float = 0.0


static func descripcion_nivel(n: int) -> String:
	match n:
		2: return "+20% de daño"
		3: return "+1 proyectil o golpe"
		4: return "Ataca 12% más seguido"
		5: return "+25% de daño"
		6: return "+1 proyectil o golpe"
		7: return "+20% de área"
		8: return "MAESTRÍA: +40% de daño y +1 proyectil o golpe"
	return ""


func subir_nivel() -> void:
	if nivel >= MAX_NIVEL:
		return
	nivel += 1
	match nivel:
		2: mult_danio_arma *= 1.2
		3: cantidad_extra += 1
		4: mult_cd_arma *= 0.88
		5: mult_danio_arma *= 1.25
		6: cantidad_extra += 1
		7: mult_area_arma *= 1.2
		8:
			mult_danio_arma *= 1.4
			cantidad_extra += 1

func es_maestra() -> bool:
	return nivel >= MAX_NIVEL

func _process(delta: float) -> void:
	var cd := enfriamiento_final()
	_tiempo = minf(_tiempo + delta, cd)
	# Ataca solo cuando está lista Y hay un enemigo al alcance
	if _tiempo >= cd and enemigo_mas_cercano() != null:
		_tiempo = 0.0
		atacar()


# Cada arma reemplaza esta función con su propio ataque
func atacar() -> void:
	pass


func _del_jugador(propiedad: String, defecto: float) -> float:
	var j := get_parent()
	if propiedad in j:
		return j.get(propiedad)
	return defecto


func enfriamiento_final() -> float:
	return enfriamiento * mult_cd_arma * _del_jugador("mult_enfriamiento", 1.0)


# Multiplicador de alcance y área (mejoras del jugador y del arma)
func escala_area() -> float:
	return _del_jugador("mult_alcance", 1.0) * mult_area_arma


func alcance_final() -> float:
	return alcance * escala_area()


func danio_final() -> float:
	var jugador := get_parent()
	var d := danio * mult_danio_arma
	if jugador.has_method("multiplicador_danio"):
		d *= jugador.multiplicador_danio()
	if jugador.has_method("es_critico") and jugador.es_critico():
		d *= 2.0
	return d


func enemigos_en_alcance() -> Array:
	var lista: Array = []
	var radio := alcance_final()
	for e in get_tree().get_nodes_in_group("enemigos"):
		if global_position.distance_to(e.global_position) <= radio:
			lista.append(e)
	return lista


func enemigo_mas_cercano() -> Node2D:
	var cercano: Node2D = null
	var mejor := alcance_final()
	for e in get_tree().get_nodes_in_group("enemigos"):
		var d := global_position.distance_to(e.global_position)
		if d <= mejor:
			mejor = d
			cercano = e
	return cercano


# Dirección hacia el enemigo más cercano (si no hay, hacia donde miras)
func direccion_objetivo() -> Vector2:
	var e := enemigo_mas_cercano()
	if e != null:
		return (e.global_position - global_position).normalized()
	return direccion_jugador()


func direccion_jugador() -> Vector2:
	var jugador := get_parent()
	if "ultima_direccion" in jugador:
		return jugador.ultima_direccion
	return Vector2.RIGHT
