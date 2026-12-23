extends CanvasLayer
class_name NpcMenu

## Menu curto de NPC com loja: "Conversar / Comprar / Sair" (lojas_santuario.md, seção 2).
## Placa embaixo da tela, com o nome de quem atende; o jogo pausa. Cima/baixo escolhe,
## E / J / Espaço confirma, Esc fecha (= Sair).
## Saudação (opcional): uma fala curta é digitada no alto da placa; as opções entram em cascata quando
## ela termina (E / J / Espaço mostra a fala inteira de uma vez). Entrada e saída animadas (UiAnim).
## Uso: var menu := NpcMenu.open(get_tree(), "Irmã Liriel", [[&"talk", "Conversar"], [&"shop", "Comprar"]],
##          DialogData.next_line_of("liriel_saudacao"))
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
const TEXT := Color(0.9, 0.87, 0.78)
const GREETING_WIDTH := 520.0
const GREETING_SIZE := 20
## A saudação aparece toda vez: digita no dobro da velocidade da conversa.
const CHARS_PER_TICK := 2

var options: Array = [] # [[id, texto], ...]; "Sair" é posto no fim
var keeper := ""
var greeting := ""
var buttons: Array[Button] = []
var _root: Control
var _plate: NinePatchRect
var _title: Label
var _column: VBoxContainer
var _greeting: Label
var _type_timer: Timer
var _done := false

static func open(tree: SceneTree, keeper_name: String, menu_options: Array, greeting_text: String = "") -> NpcMenu:
	var menu := NpcMenu.new()
	menu.keeper = keeper_name
	menu.greeting = greeting_text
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

	_greeting = Label.new()
	_greeting.text = "\u201c%s\u201d" % Lang.t(greeting) if greeting != "" else ""
	_greeting.visible = greeting != ""
	_greeting.add_theme_font_size_override("font_size", GREETING_SIZE)
	_greeting.add_theme_color_override("font_color", TEXT)
	_greeting.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_greeting.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_greeting.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_greeting)
	_type_timer = Timer.new()
	_type_timer.wait_time = DialogBox.CHAR_TIME
	_type_timer.timeout.connect(_type_next)
	add_child(_type_timer)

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
## Com saudação, a placa fica mais larga e a fala vai em cima dos botões.
func _layout() -> void:
	var inner := _column.get_combined_minimum_size()
	var greeting_h := 0.0
	if _greeting.visible:
		var font := _greeting.get_theme_font("font")
		greeting_h = font.get_multiline_string_size(_greeting.text, HORIZONTAL_ALIGNMENT_LEFT, GREETING_WIDTH,
			GREETING_SIZE).y + 14.0
		inner = Vector2(maxf(inner.x, GREETING_WIDTH), inner.y + greeting_h)
	_plate.size = inner + Vector2(60, 40)
	_plate.position = Vector2((SCREEN.x - _plate.size.x) / 2.0, SCREEN.y - _plate.size.y - 48)
	_greeting.position = _plate.position + Vector2(30, 20)
	_greeting.size = Vector2(GREETING_WIDTH, greeting_h)
	var column_w := _column.get_combined_minimum_size().x
	_column.position = _plate.position + Vector2((_plate.size.x - column_w) / 2.0, 20 + greeting_h)
	_title.position = _plate.position + Vector2(30, -30)

func _ready() -> void:
	get_tree().paused = true
	AudioManager.play(&"ui_open")
	_layout()
	UiAnim.enter(_root, 16.0)
	if greeting != "":
		for button in buttons:
			button.modulate.a = 0.0
		_greeting.visible_characters = 0
		NpcVoice.say(self, NpcVoice.KEEPERS.get(keeper, ""), greeting)
		_type_timer.start()
	else:
		_show_options(0.1)

## A saudação está inteira na tela (ou não há saudação)?
func is_greeting_done() -> bool:
	return greeting == "" or _greeting.visible_characters < 0

## Mostra o resto da saudação de uma vez e traz as opções.
func complete_greeting() -> void:
	if is_greeting_done():
		return
	_type_timer.stop()
	_greeting.visible_characters = -1
	_show_options(0.0)

func _type_next() -> void:
	_greeting.visible_characters += CHARS_PER_TICK
	if _greeting.visible_characters >= _greeting.get_total_character_count():
		complete_greeting()

func _show_options(delay: float) -> void:
	UiAnim.cascade(buttons, delay)
	buttons[0].grab_focus.call_deferred()

func _unhandled_input(event: InputEvent) -> void:
	if _done:
		return
	if not is_greeting_done():
		for action in CONFIRM_ACTIONS + [&"ui_accept"]:
			if event.is_action_pressed(action):
				get_viewport().set_input_as_handled()
				complete_greeting()
				return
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
	_type_timer.stop()
	name = "NpcMenuClosing" # a próxima tela (conversa, loja, outro menu) já pode abrir
	get_tree().paused = false
	chosen.emit(option)
	UiAnim.leave(_root, queue_free)
