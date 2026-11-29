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
