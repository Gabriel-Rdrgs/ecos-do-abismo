extends Control
class_name CreditsScreen

## Tela de créditos: os nomes sobem devagar sobre as Ruínas escurecidas e, no fim,
## "Obrigado por jogar." e volta ao título. Texto em `credits_data.gd`.
## Aberta pelo botão "Créditos" do título e no fim do level 1 (`credits_ending.tscn`, com `ending`
## ligado: antes da rolagem aparece o letreiro "Fim da demonstração").
## Por cima do jogo (`open_over_game`, fim da demo): o jogo para, os créditos passam e, no fim, tudo continua de onde parou.
## Segurar J / Espaço / Enter (A ou RB no controle) acelera; Esc / Start / B / Y volta ao título.

@export_file("*.tscn") var title_scene: String = "res://scenes/ui/title_screen.tscn"
## Fim do level: mostra o letreiro de fim antes dos créditos.
@export var ending: bool = false
@export var scroll_speed: float = 42.0
@export var fast_factor: float = 5.0

## Só quando aberta por cima do jogo: a tela saiu e o jogo voltou.
signal closed

const SCREEN := Vector2(1152, 648)
const ROLL_WIDTH := 820.0
const BOLD_FONT: Font = preload("res://assets/fonts/AlegreyaSC-Bold.ttf")
const LOGO: Texture2D = preload("res://assets/ui/logo_ecos_do_abismo.png")
const BACKGROUND: Texture2D = preload("res://assets/textures/ruinas_fundo_longe_01.png")
const GOLD := Color(0.86, 0.73, 0.46)
const WHITE := Color(0.93, 0.91, 0.86)
const PLAIN := Color(0.8, 0.8, 0.77)
const FAINT := Color(0.58, 0.6, 0.6)
const FADE_TIME := 1.2
const ENDING_HOLD := 4.0
const THANKS_HOLD := 4.0
const SKIP_GUARD := 0.6 # não sair sem querer com a tecla ainda apertada da cena anterior

var _over_game: bool = false
var _game_ambience: StringName = &""
var _roll: VBoxContainer
var _fade: ColorRect
var _rolling: bool = false
var _fast: bool = false
var _leaving: bool = false
var _age: float = 0.0
var _end_card: Control
var _thanks: Label
var _hold_timer: Timer

static func open_over_game(parent: Node) -> CreditsScreen:
	var layer := CanvasLayer.new()
	layer.name = "TelaDeCreditos"
	layer.layer = 98 # acima da HUD, dos menus e das cutscenes
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	var screen := (load("res://scenes/ui/credits_ending.tscn") as PackedScene).instantiate() as CreditsScreen
	screen._over_game = true
	screen._game_ambience = AudioManager.ambience_id()
	layer.add_child(screen)
	parent.get_tree().paused = true
	parent.add_child(layer)
	return screen

func _ready() -> void:
	theme = load("res://assets/ui/tema_padrao.tres")
	_build_background()
	_roll = _build_roll()
	add_child(_roll)
	_thanks = _label(CreditsData.THANKS, 40, WHITE, true)
	_center(_thanks, 0.0)
	_thanks.modulate.a = 0.0
	add_child(_thanks)
	if ending:
		_end_card = _build_end_card()
		add_child(_end_card)
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.size = SCREEN
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)
	_hold_timer = Timer.new()
	_hold_timer.one_shot = true
	add_child(_hold_timer)

	AudioManager.play_ambience(&"ruinas", 2.0) # vento e música das Ruínas
	var tween := create_tween()
	if _over_game: # primeiro o jogo escurece, depois a tela aparece
		modulate.a = 0.0
		tween.tween_property(self, "modulate:a", 1.0, FADE_TIME)
	tween.tween_property(_fade, "color:a", 0.0, FADE_TIME)
	if ending:
		tween.tween_property(_end_card, "modulate:a", 1.0, 1.5)
		tween.tween_callback(_hold_timer.start.bind(ENDING_HOLD))
		_hold_timer.timeout.connect(_hide_end_card, CONNECT_ONE_SHOT)
	else:
		tween.tween_callback(_start_roll)

func _process(delta: float) -> void:
	_age += delta
	if not _rolling:
		return
	_roll.position.y -= scroll_speed * (fast_factor if _fast else 1.0) * delta
	if _roll.position.y + _roll.size.y < 0.0:
		_rolling = false
		_show_thanks()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	for action: StringName in [&"attack", &"jump", &"ui_accept"]:
		if event.is_action(action):
			_fast = event.is_pressed()
			if _fast and _end_card != null and _end_card.modulate.a > 0.0 and not _hold_timer.is_stopped():
				_hold_timer.stop()
				_hide_end_card()
			return
	if event.is_pressed() and (event.is_action(&"pause") or event.is_action(&"ui_cancel") or event.is_action(&"interact")):
		if _age >= SKIP_GUARD:
			leave()

## Volta ao título (escurece antes).
func leave() -> void:
	if _leaving:
		return
	_leaving = true
	_rolling = false
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, FADE_TIME * 0.6)
	tween.tween_callback(_return_to_game if _over_game else _go_to_title)

func is_rolling() -> bool:
	return _rolling

## A tela está preta: o jogo volta a rodar por baixo e aparece devagar.
func _return_to_game() -> void:
	get_tree().paused = false
	AudioManager.play_ambience(_game_ambience, 2.0)
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(_close)

func _close() -> void:
	closed.emit()
	get_parent().queue_free()

func _go_to_title() -> void:
	get_tree().change_scene_to_file(title_scene)

func _start_roll() -> void:
	_roll.position = Vector2((SCREEN.x - ROLL_WIDTH) / 2.0, SCREEN.y)
	_rolling = true

func _hide_end_card() -> void:
	var tween := create_tween()
	tween.tween_property(_end_card, "modulate:a", 0.0, 1.2)
	tween.tween_callback(_start_roll)

func _show_thanks() -> void:
	var tween := create_tween()
	tween.tween_property(_thanks, "modulate:a", 1.0, 2.0)
	tween.tween_interval(THANKS_HOLD)
	tween.tween_callback(leave)

# --- montagem ---------------------------------------------------------------

func _build_background() -> void:
	var bg := TextureRect.new()
	bg.texture = BACKGROUND
	bg.size = SCREEN
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.32, 0.34, 0.36)
	add_child(bg)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.035, 0.05, 0.55)
	shade.size = SCREEN
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var motes := CPUParticles2D.new()
	motes.position = Vector2(SCREEN.x / 2.0, SCREEN.y + 20.0)
	motes.amount = 36
	motes.lifetime = 10.0
	motes.preprocess = 10.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(SCREEN.x / 2.0 + 40.0, 10.0)
	motes.direction = Vector2.UP
	motes.spread = 12.0
	motes.gravity = Vector2.ZERO
	motes.initial_velocity_min = 30.0
	motes.initial_velocity_max = 60.0
	motes.scale_amount_min = 1.5
	motes.scale_amount_max = 3.0
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 0.75, 1.0])
	ramp.colors = PackedColorArray([Color(0.35, 0.95, 0.88, 0.0), Color(0.35, 0.95, 0.88, 0.8),
		Color(0.35, 0.95, 0.88, 0.5), Color(0.35, 0.95, 0.88, 0.0)])
	motes.color_ramp = ramp
	add_child(motes)

func _build_roll() -> VBoxContainer:
	var roll := VBoxContainer.new()
	roll.custom_minimum_size.x = ROLL_WIDTH
	roll.size.x = ROLL_WIDTH
	roll.position = Vector2((SCREEN.x - ROLL_WIDTH) / 2.0, SCREEN.y)
	roll.add_theme_constant_override("separation", 6)
	var logo := TextureRect.new()
	logo.texture = LOGO
	logo.custom_minimum_size = Vector2(ROLL_WIDTH, 110)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	roll.add_child(logo)
	roll.add_child(_spacer(70))
	for entry: Array in CreditsData.LINES:
		roll.add_child(_entry(str(entry[0]), str(entry[1])))
	# A licença MIT da Godot pede o aviso de copyright junto do jogo.
	roll.add_child(_entry("secao", "Licença da Godot Engine"))
	roll.add_child(_entry("nota", Engine.get_license_text().strip_edges()))
	roll.add_child(_spacer(40))
	return roll

func _entry(kind: String, text: String) -> Control:
	match kind:
		"secao":
			var box := VBoxContainer.new()
			box.add_child(_spacer(4))
			box.add_child(_label(Lang.t(text).to_upper(), 20, GOLD, true))
			return box
		"nome":
			return _label(text, 30, WHITE, true)
		"linha":
			return _label(text, 21, PLAIN, false)
		"nota":
			return _label(text, 15, FAINT, false)
	return _spacer(54) # "espaco"

func _build_end_card() -> Control:
	var card := Control.new()
	card.size = SCREEN
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.modulate.a = 0.0
	var title := _label("Fim da demonstração", 46, WHITE, true)
	_center(title, -24.0)
	card.add_child(title)
	var sub := _label("O Abismo continua. A história também.", 22, GOLD, false)
	_center(sub, 34.0)
	card.add_child(sub)
	if _over_game:
		var back := _label("Depois dos créditos, você volta ao jogo.", 18, PLAIN, false)
		_center(back, 84.0)
		card.add_child(back)
	return card

func _label(text: String, font_size: int, color: Color, bold: bool) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = ROLL_WIDTH
	if bold:
		l.add_theme_font_override("font", BOLD_FONT)
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	l.add_theme_constant_override("outline_size", 4)
	return l

func _center(l: Label, dy: float) -> void:
	l.size = Vector2(ROLL_WIDTH, 60)
	l.position = Vector2((SCREEN.x - ROLL_WIDTH) / 2.0, SCREEN.y / 2.0 - 30.0 + dy)

func _spacer(height: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = height
	return c
