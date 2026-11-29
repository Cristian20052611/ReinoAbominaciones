extends Control


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var fondo := ColorRect.new()
	fondo.color = Color(0.09, 0.09, 0.13)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centro)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 26)
	centro.add_child(caja)

	var titulo := Label.new()
	titulo.text = "Reino de las Abominaciones"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 46)
	caja.add_child(titulo)

	var sub := Label.new()
	sub.text = "Elige tu héroe"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 24)
	caja.add_child(sub)

	var rejilla := GridContainer.new()
	rejilla.columns = 3
	rejilla.add_theme_constant_override("h_separation", 20)
	rejilla.add_theme_constant_override("v_separation", 20)
	caja.add_child(rejilla)

	for id in Juego.ORDEN:
		var d: Dictionary = Juego.PERSONAJES[id]
		var b := Button.new()
		b.custom_minimum_size = Vector2(270, 160)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.text = "%s\n\nArma: %s\nVida: %d  ·  Velocidad: %d\n%s" % [
			d["nombre"], Juego.NOMBRES_ARMA[d["arma"]],
			int(d["vida"]), int(d["velocidad"]), d["rasgo"]]
		b.pressed.connect(_elegir.bind(id))
		rejilla.add_child(b)


func _elegir(id: String) -> void:
	Juego.personaje_actual = id
	get_tree().change_scene_to_file("res://scenes/main.tscn")
