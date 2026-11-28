extends CanvasLayer

var barra: ProgressBar
var texto: Label
var panel_derrota: ColorRect


func _ready() -> void:
	# Siempre activo: así el botón funciona aunque el juego esté en pausa
	process_mode = Node.PROCESS_MODE_ALWAYS
	_crear_barra_vida()
	_crear_pantalla_derrota()

	var jugador = get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		push_warning("HUD: no se encontró al jugador")
		return
	jugador.vida_cambiada.connect(_on_vida_cambiada)
	jugador.murio.connect(_on_murio)
	_on_vida_cambiada(jugador.vida, jugador.vida_max)


func _caja(color: Color) -> StyleBoxFlat:
	var caja := StyleBoxFlat.new()
	caja.bg_color = color
	caja.set_corner_radius_all(4)
	return caja


func _crear_barra_vida() -> void:
	barra = ProgressBar.new()
	barra.position = Vector2(20, 20)
	barra.size = Vector2(300, 28)
	barra.show_percentage = false
	barra.add_theme_stylebox_override("fill", _caja(Color(0.85, 0.15, 0.15)))
	barra.add_theme_stylebox_override("background", _caja(Color(0.15, 0.15, 0.15, 0.8)))
	add_child(barra)

	texto = Label.new()
	texto.position = Vector2(20, 20)
	texto.size = Vector2(300, 28)
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(texto)


func _crear_pantalla_derrota() -> void:
	panel_derrota = ColorRect.new()
	panel_derrota.color = Color(0, 0, 0, 0.7)
	panel_derrota.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel_derrota.visible = false
	add_child(panel_derrota)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel_derrota.add_child(centro)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 24)
	centro.add_child(caja)

	var titulo := Label.new()
	titulo.text = "DERROTA"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 56)
	caja.add_child(titulo)

	var boton := Button.new()
	boton.text = "Reintentar"
	boton.custom_minimum_size = Vector2(200, 50)
	boton.pressed.connect(_on_reintentar)
	caja.add_child(boton)


func _on_vida_cambiada(actual: int, maxima: int) -> void:
	barra.max_value = maxima
	barra.value = actual
	texto.text = "%d / %d" % [actual, maxima]


func _on_murio() -> void:
	panel_derrota.visible = true
	get_tree().paused = true


func _on_reintentar() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
