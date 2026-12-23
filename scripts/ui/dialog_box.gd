extends CanvasLayer
class_name DialogBox

## Caixa de conversa com NPC: placa embaixo da tela, nome de quem fala e a fala aparecendo letra a letra.
## O jogo pausa (o NPC que fala pode continuar animando com process_mode ALWAYS).
## E / J / Espaço: mostra a fala inteira; se já está inteira, passa para a próxima. Esc fecha.
## Fala que começa com "> " (DialogData.NOTE_PREFIX) é um aviso do jogo, em teal e sem nome.
## Sinais: `line_shown(index)` quando uma fala começa, `closed` no fim. Montada em código, como o LorePanel.
## Uso: DialogBox.open(get_tree(), DialogData.find("calamo_encontro"))

signal line_shown(index: int)
signal closed

const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const PLATE: Texture2D = preload("res://assets/ui/placa_texto.png")
const TEAL := Color(0.55, 0.95, 0.88)
const TEXT := Color(0.9, 0.87, 0.78)
const NAME_COLOR := Color(0.92, 0.78, 0.5)
const SUB := Color(0.7, 0.64, 0.5)
const SCREEN := Vector2(1152, 648)
const BOX_SIZE := Vector2(780, 140)
const NEXT_ACTIONS: Array[StringName] = [&"interact", &"attack", &"jump", &"ui_accept"]
const CLOSE_ACTIONS: Array[StringName] = [&"ui_cancel", &"pause"]
## Segundos por letra.
const CHAR_TIME := 0.022

var data: DialogData
var index := -1
var _root: Control
var _name: Label
var _text: Label
var _next: HBoxContainer
var _type_timer: Timer
var _closing := false
var _voice: NpcVoice

static func open(tree: SceneTree, dialog: DialogData) -> DialogBox:
	var box := DialogBox.new()
	box.data = dialog
	box._build()
	tree.current_scene.add_child(box)
	return box

func _build() -> void:
	name = "DialogBox"
	layer = 85
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.theme = THEME
	_root.size = SCREEN
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var shade := ColorRect.new() # escurece só a faixa de baixo: o mundo continua visível
	shade.color = Color(0, 0, 0.02, 0.45)
	shade.position = Vector2(0, SCREEN.y - 230)
	shade.size = Vector2(SCREEN.x, 230)
	_root.add_child(shade)

	var plate := NinePatchRect.new()
	plate.texture = PLATE
	plate.patch_margin_left = 24
	plate.patch_margin_right = 24
	plate.patch_margin_top = 18
	plate.patch_margin_bottom = 18
	plate.size = BOX_SIZE
	plate.position = Vector2((SCREEN.x - BOX_SIZE.x) / 2.0, SCREEN.y - BOX_SIZE.y - 34)
	_root.add_child(plate)

	_name = _label("", 22, NAME_COLOR)
	_name.position = plate.position + Vector2(36, -30)
	_name.add_theme_color_override("font_outline_color", Color(0.04, 0.04, 0.06))
	_name.add_theme_constant_override("outline_size", 6)
	_root.add_child(_name)

	_text = _label("", 20, TEXT)
	_text.position = plate.position + Vector2(40, 24)
	_text.size = BOX_SIZE - Vector2(80, 52)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_root.add_child(_text)

	_next = ActionPrompt.with_text([&"interact"], "Continuar", 20.0, 15, SUB)
	_next.alignment = BoxContainer.ALIGNMENT_END
	_next.position = plate.position + Vector2(BOX_SIZE.x - 260, BOX_SIZE.y - 30)
	_next.size = Vector2(230, 24)
	_root.add_child(_next)

	_voice = NpcVoice.new()
	add_child(_voice)
	_type_timer = Timer.new()
	_type_timer.wait_time = CHAR_TIME
	_type_timer.timeout.connect(_type_next)
	add_child(_type_timer)

func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _ready() -> void:
	get_tree().paused = true
	AudioManager.play(&"ui_open")
	UiAnim.enter(_root, 14.0)
	next_line()

## Fala inteira na tela?
func is_line_complete() -> bool:
	return _text.visible_characters < 0 or _text.visible_characters >= _text.get_total_character_count()

## Passa para a próxima fala (ou fecha depois da última).
func next_line() -> void:
	index += 1
	if data == null or index >= data.lines.size():
		close()
		return
	var line := Lang.t(data.lines[index])
	var note := line.begins_with(DialogData.NOTE_PREFIX)
	_name.text = "" if note else data.speaker
	_text.text = line.trim_prefix(DialogData.NOTE_PREFIX)
	_text.add_theme_color_override("font_color", TEAL if note else TEXT)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if note else HORIZONTAL_ALIGNMENT_LEFT
	if note:
		_voice.hush()
		AudioManager.play(&"ui_open")
	else:
		_voice.speak(NpcVoice.voice_of(data), line)
	_text.visible_characters = 0
	_next.modulate.a = 0.0
	_type_timer.start()
	line_shown.emit(index)

## Mostra o resto da fala de uma vez.
func complete_line() -> void:
	_type_timer.stop()
	_text.visible_characters = -1
	_next.modulate.a = 1.0

func _type_next() -> void:
	_text.visible_characters += 1
	if is_line_complete():
		complete_line()

func _unhandled_input(event: InputEvent) -> void:
	for action in CLOSE_ACTIONS:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			close()
			return
	for action in NEXT_ACTIONS:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			if is_line_complete():
				next_line()
			else:
				complete_line()
			return

func close() -> void:
	if _closing:
		return
	_closing = true
	_type_timer.stop()
	_voice.hush()
	AudioManager.play(&"ui_back")
	UiAnim.leave(_root, _finish, 0.2)

func _finish() -> void:
	get_tree().paused = false
	closed.emit()
	queue_free()
