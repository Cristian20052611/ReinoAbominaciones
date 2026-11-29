extends Node

# Personaje elegido en el menú (se conserva al cambiar de escena)
var personaje_actual: String = "caballero"

var ORDEN: Array = ["caballero", "brujo", "lobo", "esqueleto", "robot", "ninja"]

var ARMAS: Dictionary = {
	"espada": "res://scripts/arma_espada.gd",
	"magia": "res://scripts/arma_magia.gd",
	"garras": "res://scripts/arma_garras.gd",
	"hueso": "res://scripts/arma_hueso.gd",
	"laser": "res://scripts/arma_laser.gd",
	"shuriken": "res://scripts/arma_shuriken.gd",
}

var PERSONAJES: Dictionary = {
	"caballero": {"nombre": "Caballero", "arma": "espada", "vida": 120, "velocidad": 200.0,
		"color": Color(0.75, 0.8, 0.95), "rasgo": "+20% de armadura"},
	"brujo": {"nombre": "Brujo", "arma": "magia", "vida": 80, "velocidad": 200.0,
		"color": Color(0.7, 0.5, 1.0), "rasgo": "-10% de enfriamiento"},
	"lobo": {"nombre": "Hombre lobo", "arma": "garras", "vida": 110, "velocidad": 230.0,
		"color": Color(1.0, 0.7, 0.4), "rasgo": "Se cura 1 al matar"},
	"esqueleto": {"nombre": "Esqueleto", "arma": "hueso", "vida": 70, "velocidad": 200.0,
		"color": Color(0.95, 0.95, 0.8), "rasgo": "Revive una vez con 30% de vida"},
	"robot": {"nombre": "Robot", "arma": "laser", "vida": 100, "velocidad": 170.0,
		"color": Color(0.5, 0.9, 1.0), "rasgo": "+15% de daño por cada mejora"},
	"ninja": {"nombre": "Ninja", "arma": "shuriken", "vida": 75, "velocidad": 280.0,
		"color": Color(0.55, 0.55, 0.6), "rasgo": "+10% de probabilidad crítica"},
}

var NOMBRES_ARMA: Dictionary = {
	"espada": "Espada", "magia": "Magia", "garras": "Garras",
	"hueso": "Hueso boomerang", "laser": "Láser perforante", "shuriken": "Shurikens",
}


var PASIVOS: Dictionary = {
	"danio": {"nombre": "Anillo de poder", "desc": "+10% de daño por nivel"},
	"cadencia": {"nombre": "Reloj de arena", "desc": "Atacas 6% más seguido por nivel"},
	"velocidad": {"nombre": "Botas de viento", "desc": "+8% de velocidad por nivel"},
	"vida": {"nombre": "Corazón de hierro", "desc": "+15 de vida máxima por nivel"},
	"alcance": {"nombre": "Pergamino de área", "desc": "+20% de alcance y área por nivel"},
	"iman": {"nombre": "Imán de gemas", "desc": "+25% de rango de recolección por nivel"},
	"sangre": {"nombre": "Colmillo de vampiro", "desc": "Curas 2% del daño que causas, por nivel"},
}

var DESCRIPCION_ARMA: Dictionary = {
	"espada": "Tajo en arco frontal",
	"magia": "Orbe que persigue enemigos",
	"garras": "Zarpazos rápidos de corto alcance",
	"hueso": "Boomerang que golpea al ir y al volver",
	"laser": "Rayo que atraviesa a todos los enemigos",
	"shuriken": "Abanico de shurikens",
}

var MAESTRIA: Dictionary = {
	"espada": "Efecto: onda de choque en área",
	"magia": "Efecto: los orbes explotan al impactar",
	"garras": "Efecto: los zarpazos causan sangrado",
	"hueso": "Efecto: pasa tres veces",
	"laser": "Efecto: el rayo rebota una vez",
	"shuriken": "Efecto: las shurikens atraviesan enemigos",
}
