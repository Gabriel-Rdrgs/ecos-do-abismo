extends CanvasLayer
class_name LorePanel

## Tela de leitura de lore (inscrição de lápide): o jogo pausa, o som do jogo abafa, a tela
## escurece e o texto aparece numa placa, devagar. Depois de `min_show_time`, E, J, Esc ou Espaço
## fecham. Sinal `closed`. Montada em código (como AbilityGetScreen); roda com o jogo pausado.
## Uso: LorePanel.open(get_tree(), dados)

signal closed

const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const PLATE: Texture2D = preload("res://assets/ui/placa_texto.png")
const TEAL := Color(0.55, 0.95, 0.88)
const TEXT := Color(0.9, 0.87, 0.78)
const SIGN := Color(0.7, 0.64, 0.5)
const PANEL_SIZE := Vector2(640, 360)
const SCREEN := Vector2(1152, 648)
const CLOSE_ACTIONS: Array[StringName] = [&"interact", &"attack", &"ui_cancel", &"pause", &"jump"]

## Tempo mínimo na tela antes de aceitar fechar (ninguém fecha sem querer).
@export var min_show_time: float = 0.6

var _ready_to_close: bool = false
var _closing: bool = false
var _root: Control
var _prompt: Label
var _close_timer: Timer

static func open(tree: SceneTree, data: LoreData) -> LorePanel:
	var panel := LorePanel.new()
	panel._build(data)
	tree.current_scene.add_child(panel)
	return panel

func _build(data: LoreData) -> void:
	name = "LorePanel"
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.theme = THEME
	_root.size = SCREEN
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.02, 0.7)
	dim.size = SCREEN
	_root.add_child(dim)

	var plate := NinePatchRect.new()
	plate.texture = PLATE
	plate.patch_margin_left = 24
	plate.patch_margin_right = 24
	plate.patch_margin_top = 18
	plate.patch_margin_bottom = 18
	plate.size = PANEL_SIZE
	plate.position = (SCREEN - PANEL_SIZE) / 2.0
	_root.add_child(plate)

	var box := VBoxContainer.new()
	box.position = plate.position + Vector2(48, 34)
	box.size = PANEL_SIZE - Vector2(96, 68)
	box.add_theme_constant_override("separation", 14)
	_root.add_child(box)

	var title := _label(data.title if data != null else "", 26, TEAL)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var line := ColorRect.new()
	line.color = Color(TEAL, 0.35)
	line.custom_minimum_size = Vector2(0, 1)
	box.add_child(line)
	var body := _label(data.text if data != null else "", 19, TEXT)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.add_child(body)
	if data != null and not data.signature.is_empty():
		var sign_label := _label(data.signature, 15, SIGN)
		sign_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		box.add_child(sign_label)

	_prompt = _label("E  Fechar", 16, SIGN)
	_prompt.position = Vector2(plate.position.x, plate.position.y + PANEL_SIZE.y + 10)
	_prompt.size = Vector2(PANEL_SIZE.x, 24)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.modulate.a = 0.0
	_root.add_child(_prompt)

	_close_timer = Timer.new()
	_close_timer.one_shot = true
	_close_timer.wait_time = min_show_time
	_close_timer.timeout.connect(_on_close_timer_timeout)
	add_child(_close_timer)

func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label

func _ready() -> void:
	get_tree().paused = true
	AudioManager.set_paused_mix(true)
	AudioManager.play(&"ui_open")
	_root.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(_root, "modulate:a", 1.0, 0.35)
	_close_timer.start()

func _on_close_timer_timeout() -> void:
	_ready_to_close = true
	create_tween().tween_property(_prompt, "modulate:a", 1.0, 0.3)

func _unhandled_input(event: InputEvent) -> void:
	for action in CLOSE_ACTIONS:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			if _ready_to_close:
				close()
			return

func close() -> void:
	if _closing:
		return
	_closing = true
	AudioManager.play(&"ui_back")
	AudioManager.set_paused_mix(false)
	var tween := create_tween()
	tween.tween_property(_root, "modulate:a", 0.0, 0.25)
	tween.tween_callback(_finish)

func _finish() -> void:
	get_tree().paused = false
	closed.emit()
	queue_free()
