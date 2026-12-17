extends CanvasLayer
class_name NpcMenu

## Menu curto de NPC com loja: "Conversar / Comprar / Sair" (lojas_santuario.md, seção 2).
## Placa embaixo da tela, com o nome de quem atende; o jogo pausa. Cima/baixo escolhe,
## E / J / Espaço confirma, Esc fecha (= Sair).
## Uso: var menu := NpcMenu.open(get_tree(), "Irmã Liriel", [[&"talk", "Conversar"], [&"shop", "Comprar"]])
##      menu.chosen.connect(...)  # id escolhido; &"" se fechou sem escolher (ou escolheu Sair)
## Montado em código, como a DialogBox.

signal chosen(option: StringName)

const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const PLATE: Texture2D = preload("res://assets/ui/placa_texto.png")
const NAME_COLOR := Color(0.92, 0.78, 0.5)
const SCREEN := Vector2(1152, 648)
const BUTTON_SIZE := Vector2(300, 50)
const CLOSE_ACTIONS: Array[StringName] = [&"ui_cancel", &"pause"]
const CONFIRM_ACTIONS: Array[StringName] = [&"interact", &"attack", &"jump"]

var options: Array = [] # [[id, texto], ...]; "Sair" é posto no fim
var keeper := ""
var buttons: Array[Button] = []
var _root: Control
var _plate: NinePatchRect
var _title: Label
var _column: VBoxContainer
var _done := false

static func open(tree: SceneTree, keeper_name: String, menu_options: Array) -> NpcMenu:
	var menu := NpcMenu.new()
	menu.keeper = keeper_name
	menu.options = menu_options.duplicate()
	menu.options.append([&"", "Sair"])
	menu._build()
	tree.current_scene.add_child(menu)
	return menu

func _build() -> void:
	name = "NpcMenu"
	layer = 85
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.theme = THEME
	_root.size = SCREEN
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var plate := NinePatchRect.new()
	plate.texture = PLATE
	plate.patch_margin_left = 24
	plate.patch_margin_right = 24
	plate.patch_margin_top = 18
	plate.patch_margin_bottom = 18
	_root.add_child(plate)
	_plate = plate

	var title := Label.new()
	title.text = keeper
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", NAME_COLOR)
	title.add_theme_color_override("font_outline_color", Color(0.04, 0.04, 0.06))
	title.add_theme_constant_override("outline_size", 6)
	_root.add_child(title)
	_title = title

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	_root.add_child(column)
	_column = column
	for option: Array in options:
		var button := Button.new()
		button.name = String(option[0]) if option[0] != &"" else "Sair"
		button.text = option[1]
		button.custom_minimum_size = BUTTON_SIZE
		button.pressed.connect(_choose.bind(option[0] as StringName))
		column.add_child(button)
		buttons.append(button)
	MenuButtons.setup(buttons)

## A placa cresce com os botões (a altura deles vem do tema, que só vale dentro da árvore: por isso
## é chamado no _ready) e fica acima da borda de baixo.
func _layout() -> void:
	var inner := _column.get_combined_minimum_size()
	_plate.size = inner + Vector2(60, 40)
	_plate.position = Vector2((SCREEN.x - _plate.size.x) / 2.0, SCREEN.y - _plate.size.y - 48)
	_column.position = _plate.position + Vector2(30, 20)
	_title.position = _plate.position + Vector2(30, -30)

func _ready() -> void:
	get_tree().paused = true
	AudioManager.play(&"ui_open")
	_layout()
	_root.modulate.a = 0.0
	create_tween().tween_property(_root, "modulate:a", 1.0, 0.15)
	buttons[0].grab_focus.call_deferred()

func _unhandled_input(event: InputEvent) -> void:
	for action in CLOSE_ACTIONS:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			_choose(&"")
			return
	for action in CONFIRM_ACTIONS: # ui_accept o próprio botão já trata
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			var focused := _root.get_viewport().gui_get_focus_owner() as Button
			if focused != null and buttons.has(focused):
				focused.pressed.emit()
			return

## Escolhe e fecha (também usado pelos testes).
func _choose(option: StringName) -> void:
	if _done:
		return
	_done = true
	if option == &"":
		AudioManager.play(&"ui_back")
	get_tree().paused = false
	chosen.emit(option)
	queue_free()
