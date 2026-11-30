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
	"suerte": {"nombre": "Amuleto del trébol", "desc": "+8% de crítico y +25% de cofres por nivel"},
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

var COFRES: Dictionary = {
	"bronce": {"nombre": "Cofre de bronce", "objetos": 1, "color": Color(0.8, 0.5, 0.25)},
	"plata": {"nombre": "Cofre de plata", "objetos": 2, "color": Color(0.8, 0.85, 0.9)},
	"oro": {"nombre": "Cofre de oro", "objetos": 3, "color": Color(1.0, 0.85, 0.2)},
}

var BENDICIONES: Dictionary = {
	"roja": {"nombre": "Hada roja", "desc": "+30% de daño por 30 s"},
	"azul": {"nombre": "Hada azul", "desc": "Atacas 30% más rápido por 30 s"},
	"verde": {"nombre": "Hada verde", "desc": "Curación completa"},
	"dorada": {"nombre": "Hada dorada", "desc": "Doble experiencia por 30 s"},
}

var TIPOS: Dictionary = {
	"goblin": {"nombre": "Goblin", "color": Color(0.45, 0.8, 0.35), "escala": 1.0,
		"velocidad": 80.0, "vida": 20.0, "danio": 5, "xp": 3},
	"lobo": {"nombre": "Lobo salvaje", "color": Color(0.7, 0.7, 0.75), "escala": 0.9,
		"velocidad": 130.0, "vida": 14.0, "danio": 5, "xp": 3},
	"slime": {"nombre": "Slime", "color": Color(0.4, 0.9, 0.8), "escala": 1.3,
		"velocidad": 55.0, "vida": 40.0, "danio": 6, "xp": 4},
	"orco": {"nombre": "Orco", "color": Color(0.5, 0.55, 0.25), "escala": 1.6,
		"velocidad": 70.0, "vida": 160.0, "danio": 10, "xp": 25, "prob_cofre": 0.08},
	"troll": {"nombre": "Troll del puente", "color": Color(0.6, 0.45, 0.4), "escala": 2.6,
		"velocidad": 70.0, "vida": 1500.0, "danio": 18, "xp": 150,
		"comportamiento": "embestida", "jefe": true, "cofre": "plata"},
	"ent": {"nombre": "Ent corrupto", "color": Color(0.25, 0.5, 0.2), "escala": 2.8,
		"velocidad": 45.0, "vida": 2200.0, "danio": 15, "xp": 150,
		"comportamiento": "aros", "jefe": true, "cofre": "plata"},
	"rey_goblin": {"nombre": "Rey Goblin", "color": Color(0.9, 0.75, 0.15), "escala": 3.2,
		"velocidad": 75.0, "vida": 6000.0, "danio": 22, "xp": 500,
		"comportamiento": "rey", "jefe": true, "cofre": "oro", "final_nivel": true},
}
