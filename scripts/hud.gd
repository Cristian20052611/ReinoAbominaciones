extends CanvasLayer

var jugador: Node2D
var barra: ProgressBar
var texto: Label
var barra_xp: ProgressBar
var texto_nivel: Label
var texto_inventario: Label
var texto_bendiciones: Label
var indicador: Label
var panel_derrota: ColorRect
var panel_mejoras: ColorRect
var panel_recompensa: ColorRect
var caja_botones: HBoxContainer
var titulo_recompensa: Label
var texto_opcion: Label
var cola_recompensa: Array = []
var pendientes: int = 0


func _ready() -> void:
	# Siempre activo: así los botones funcionan aunque el juego esté en pausa
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("hud")
	_crear_barra_vida()
	_crear_barra_xp()
	_crear_inventario()
	_crear_indicador()
	_crear_menu_mejoras()
	_crear_panel_recompensa()
	_crear_pantalla_derrota()

	jugador = get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		push_warning("HUD: no se encontró al jugador")
		return
	jugador.vida_cambiada.connect(_on_vida_cambiada)
	jugador.xp_cambiada.connect(_on_xp_cambiada)
	jugador.subio_nivel.connect(_on_subio_nivel)
	jugador.murio.connect(_on_murio)
	_on_vida_cambiada(jugador.vida, jugador.vida_max)
	_on_xp_cambiada(jugador.xp, jugador.xp_necesaria, jugador.nivel)
	_actualizar_inventario()


func _process(_delta: float) -> void:
	if jugador == null or not is_instance_valid(jugador):
		return
	_actualizar_bendiciones()
	_actualizar_indicador()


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


func _crear_barra_xp() -> void:
	barra_xp = ProgressBar.new()
	barra_xp.position = Vector2(20, 54)
	barra_xp.size = Vector2(300, 14)
	barra_xp.show_percentage = false
	barra_xp.add_theme_stylebox_override("fill", _caja(Color(0.25, 0.55, 1.0)))
	barra_xp.add_theme_stylebox_override("background", _caja(Color(0.15, 0.15, 0.15, 0.8)))
	add_child(barra_xp)

	texto_nivel = Label.new()
	texto_nivel.position = Vector2(20, 72)
	add_child(texto_nivel)


func _crear_inventario() -> void:
	texto_inventario = Label.new()
	texto_inventario.position = Vector2(20, 104)
	texto_inventario.add_theme_font_size_override("font_size", 14)
	texto_inventario.modulate = Color(1, 1, 1, 0.85)
	add_child(texto_inventario)

	texto_bendiciones = Label.new()
	texto_bendiciones.position = Vector2(340, 20)
	texto_bendiciones.add_theme_font_size_override("font_size", 16)
	texto_bendiciones.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	add_child(texto_bendiciones)


func _crear_indicador() -> void:
	indicador = Label.new()
	indicador.visible = false
	indicador.add_theme_font_size_override("font_size", 20)
	indicador.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
	indicador.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	indicador.add_theme_constant_override("outline_size", 6)
	add_child(indicador)


func _crear_menu_mejoras() -> void:
	panel_mejoras = ColorRect.new()
	panel_mejoras.color = Color(0, 0, 0, 0.75)
	panel_mejoras.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel_mejoras.visible = false
	add_child(panel_mejoras)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel_mejoras.add_child(centro)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 24)
	centro.add_child(caja)

	var titulo := Label.new()
	titulo.text = "¡Subiste de nivel! Elige una mejora"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 36)
	caja.add_child(titulo)

	caja_botones = HBoxContainer.new()
	caja_botones.add_theme_constant_override("separation", 20)
	caja.add_child(caja_botones)


func _crear_panel_recompensa() -> void:
	panel_recompensa = ColorRect.new()
	panel_recompensa.color = Color(0, 0, 0, 0.75)
	panel_recompensa.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel_recompensa.visible = false
	add_child(panel_recompensa)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel_recompensa.add_child(centro)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 22)
	centro.add_child(caja)

	titulo_recompensa = Label.new()
	titulo_recompensa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo_recompensa.add_theme_font_size_override("font_size", 40)
	titulo_recompensa.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
	caja.add_child(titulo_recompensa)

	texto_opcion = Label.new()
	texto_opcion.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto_opcion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto_opcion.custom_minimum_size = Vector2(520, 0)
	texto_opcion.add_theme_font_size_override("font_size", 26)
	caja.add_child(texto_opcion)

	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 20)
	caja.add_child(fila)

	var aceptar := Button.new()
	aceptar.text = "Aceptar"
	aceptar.custom_minimum_size = Vector2(180, 50)
	aceptar.pressed.connect(_responder_recompensa.bind(true))
	fila.add_child(aceptar)

	var descartar := Button.new()
	descartar.text = "Descartar"
	descartar.custom_minimum_size = Vector2(180, 50)
	descartar.pressed.connect(_responder_recompensa.bind(false))
	fila.add_child(descartar)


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

	var boton2 := Button.new()
	boton2.text = "Cambiar de personaje"
	boton2.custom_minimum_size = Vector2(200, 50)
	boton2.pressed.connect(_on_cambiar_personaje)
	caja.add_child(boton2)


# Lo llaman los cofres y las hadas
func mostrar_recompensa(titulo: String, opciones: Array) -> void:
	if opciones.is_empty():
		return
	if panel_recompensa.visible:
		# Si se abre otro cofre a la vez, sus objetos se suman a la cola
		cola_recompensa.append_array(opciones)
		return
	titulo_recompensa.text = titulo
	cola_recompensa = opciones.duplicate()
	_mostrar_siguiente_recompensa()
	panel_recompensa.visible = true
	get_tree().paused = true


func _mostrar_siguiente_recompensa() -> void:
	var op: Dictionary = cola_recompensa[0]
	texto_opcion.text = "%s\n\n%s" % [op["titulo"], op["desc"]]


func _responder_recompensa(aceptar: bool) -> void:
	var op: Dictionary = cola_recompensa.pop_front()
	if aceptar:
		jugador.aplicar_opcion(op)
		_actualizar_inventario()
	if cola_recompensa.is_empty():
		panel_recompensa.visible = false
		get_tree().paused = panel_mejoras.visible
	else:
		_mostrar_siguiente_recompensa()


func _mostrar_menu() -> void:
	for b in caja_botones.get_children():
		b.queue_free()

	var opciones: Array = jugador.opciones_mejora()
	opciones.shuffle()
	for op in opciones.slice(0, 3):
		var boton := Button.new()
		boton.text = "%s\n\n%s" % [op["titulo"], op["desc"]]
		boton.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		boton.custom_minimum_size = Vector2(260, 160)
		boton.pressed.connect(_elegir.bind(op))
		caja_botones.add_child(boton)

	panel_mejoras.visible = true
	get_tree().paused = true


func _elegir(op: Dictionary) -> void:
	jugador.aplicar_opcion(op)
	_actualizar_inventario()
	pendientes -= 1
	if pendientes > 0:
		_mostrar_menu()
	else:
		panel_mejoras.visible = false
		get_tree().paused = panel_recompensa.visible


func _actualizar_inventario() -> void:
	var lineas := PackedStringArray()
	for id in jugador.armas:
		var a: ArmaBase = jugador.armas[id]
		lineas.append("%s  Nv %d" % [Juego.NOMBRES_ARMA[id], a.nivel])
	for id in jugador.pasivos:
		lineas.append("%s  Nv %d" % [Juego.PASIVOS[id]["nombre"], jugador.pasivos[id]])
	texto_inventario.text = "\n".join(lineas)


func _actualizar_bendiciones() -> void:
	var lineas := PackedStringArray()
	for id in jugador.bendiciones:
		lineas.append("%s: %d s" % [Juego.BENDICIONES[id]["nombre"], ceili(jugador.bendiciones[id])])
	texto_bendiciones.text = "\n".join(lineas)


# Flecha en el borde de la pantalla que señala al hada cuando está lejos
func _actualizar_indicador() -> void:
	var hadas := get_tree().get_nodes_in_group("hadas")
	if hadas.is_empty():
		indicador.visible = false
		return
	var h: Node2D = hadas[0]
	var pantalla: Vector2 = get_viewport().get_canvas_transform() * h.global_position
	var tam: Vector2 = get_viewport().get_visible_rect().size
	var margen := 40.0
	var visible_en_pantalla := Rect2(Vector2.ZERO, tam).grow(-margen).has_point(pantalla)
	indicador.visible = not visible_en_pantalla
	if visible_en_pantalla:
		return
	var d := pantalla - tam / 2.0
	var flecha := "→"
	if absf(d.x) > absf(d.y):
		flecha = "→" if d.x > 0.0 else "←"
	else:
		flecha = "↓" if d.y > 0.0 else "↑"
	indicador.text = "✦ Hada " + flecha
	indicador.position = pantalla.clamp(Vector2(margen, margen), tam - Vector2(120.0, 70.0))


func _on_vida_cambiada(actual: int, maxima: int) -> void:
	barra.max_value = maxima
	barra.value = actual
	texto.text = "%d / %d" % [actual, maxima]


func _on_xp_cambiada(actual: int, necesaria: int, nivel: int) -> void:
	barra_xp.max_value = necesaria
	barra_xp.value = actual
	texto_nivel.text = "Nivel %d" % nivel


func _on_subio_nivel(_nivel: int) -> void:
	if jugador.vida <= 0:
		return
	pendientes += 1
	if not panel_mejoras.visible:
		_mostrar_menu()


func _on_murio() -> void:
	panel_mejoras.visible = false
	panel_recompensa.visible = false
	panel_derrota.visible = true
	get_tree().paused = true


func _on_reintentar() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_cambiar_personaje() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/seleccion.tscn")
