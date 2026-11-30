class_name HudJefe
extends CanvasLayer

var barra: ProgressBar
var nombre: Label
var aviso: Label
var panel_victoria: ColorRect
var titulo_victoria: Label
var texto_victoria: Label
var _t_aviso: float = 0.0


func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("hud_jefe")
	_crear_barra()
	_crear_aviso()
	_crear_victoria()


func _process(delta: float) -> void:
	if _t_aviso > 0.0:
		_t_aviso -= delta
		if _t_aviso <= 0.0:
			aviso.visible = false


func _caja(color: Color) -> StyleBoxFlat:
	var caja := StyleBoxFlat.new()
	caja.bg_color = color
	caja.set_corner_radius_all(4)
	return caja


func _crear_barra() -> void:
	barra = ProgressBar.new()
	barra.anchor_left = 0.5
	barra.anchor_right = 0.5
	barra.offset_left = -300.0
	barra.offset_right = 300.0
	barra.offset_top = 16.0
	barra.offset_bottom = 40.0
	barra.show_percentage = false
	barra.visible = false
	barra.add_theme_stylebox_override("fill", _caja(Color(0.75, 0.15, 0.2)))
	barra.add_theme_stylebox_override("background", _caja(Color(0.1, 0.1, 0.1, 0.85)))
	add_child(barra)

	nombre = Label.new()
	nombre.anchor_left = 0.5
	nombre.anchor_right = 0.5
	nombre.offset_left = -300.0
	nombre.offset_right = 300.0
	nombre.offset_top = 42.0
	nombre.offset_bottom = 70.0
	nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nombre.add_theme_font_size_override("font_size", 20)
	nombre.visible = false
	add_child(nombre)


func _crear_aviso() -> void:
	aviso = Label.new()
	aviso.anchor_left = 0.5
	aviso.anchor_right = 0.5
	aviso.anchor_top = 0.22
	aviso.anchor_bottom = 0.22
	aviso.offset_left = -450.0
	aviso.offset_right = 450.0
	aviso.offset_top = -30.0
	aviso.offset_bottom = 30.0
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.add_theme_font_size_override("font_size", 44)
	aviso.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	aviso.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	aviso.add_theme_constant_override("outline_size", 10)
	aviso.visible = false
	add_child(aviso)


func _crear_victoria() -> void:
	panel_victoria = ColorRect.new()
	panel_victoria.color = Color(0, 0, 0, 0.78)
	panel_victoria.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel_victoria.visible = false
	add_child(panel_victoria)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel_victoria.add_child(centro)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 22)
	centro.add_child(caja)

	titulo_victoria = Label.new()
	titulo_victoria.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo_victoria.add_theme_font_size_override("font_size", 52)
	titulo_victoria.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	caja.add_child(titulo_victoria)

	texto_victoria = Label.new()
	texto_victoria.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto_victoria.add_theme_font_size_override("font_size", 26)
	caja.add_child(texto_victoria)

	var b1 := Button.new()
	b1.text = "Jugar de nuevo"
	b1.custom_minimum_size = Vector2(220, 50)
	b1.pressed.connect(_jugar_de_nuevo)
	caja.add_child(b1)

	var b2 := Button.new()
	b2.text = "Volver al menú"
	b2.custom_minimum_size = Vector2(220, 50)
	b2.pressed.connect(_volver_menu)
	caja.add_child(b2)


func mostrar_jefe(nombre_jefe: String, vida_max: float) -> void:
	barra.max_value = vida_max
	barra.value = vida_max
	nombre.text = nombre_jefe
	barra.visible = true
	nombre.visible = true


func actualizar_jefe(vida: float) -> void:
	barra.value = vida


func ocultar_jefe() -> void:
	barra.visible = false
	nombre.visible = false


func anunciar(texto: String) -> void:
	aviso.text = texto
	aviso.visible = true
	_t_aviso = 3.0


func mostrar_victoria(titulo: String, texto: String) -> void:
	titulo_victoria.text = titulo
	texto_victoria.text = texto
	panel_victoria.visible = true
	get_tree().paused = true


func _jugar_de_nuevo() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _volver_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/seleccion.tscn")
