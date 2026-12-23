extends CanvasLayer
class_name AbilityGetScreen

## Tela de "Nova habilidade" (habilidades essenciais, ex.: Dash), no espírito do Hollow Knight:
## o jogo pausa, a tela escurece, raios de luz giram atrás do medalhão da habilidade (arte única,
## assets/ui/habilidades/), o nome aparece entre dois filetes dourados, depois a descrição e as teclas.
## Só depois de `min_show_time` aparece "J Continuar" (no controle, "A Continuar"); J, Espaço ou E fecham. Sinal `closed`.
## Montada em código (como as placas de tutorial); roda pausada (process_mode = Always).
## Uso: AbilityGetScreen.open(get_tree(), titulo, descricao, arte, acoes, lore)
## (acoes = ações do InputMap, ex.: [&"dash"]: tecla no teclado, botão no controle).

signal closed

const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const TEAL := Color(0.45, 0.95, 0.9)
const GOLD := Color(0.78, 0.66, 0.4)
const TEXT := Color(0.9, 0.87, 0.78)
const LORE_COLOR := Color(0.62, 0.78, 0.76)
const EMBLEM_SIZE: float = 300.0
const SCREEN := Vector2(1152, 648)
const CENTER := Vector2(576, 250)

## Tempo mínimo na tela antes de aceitar "continuar" (ninguém pula sem querer).
@export var min_show_time: float = 1.6

var _rays_angle: float = 0.0
var _rays_alpha: float = 0.0
var _ready_to_close: bool = false
var _closing: bool = false

var _dim: ColorRect
var _rays: Control
var _emblem: TextureRect
var _kicker: Label
var _title: Label
var _lines: Array[ColorRect] = []
var _desc: Label
## Lore da habilidade (linha poética, embaixo das teclas). Vazia: não aparece.
var _lore: Label
var _keys: HBoxContainer
var _prompt: HBoxContainer
var _sparks: CPUParticles2D
var _motes: CPUParticles2D
var _prompt_timer: Timer

static func open(tree: SceneTree, title: String, description: String, art: Texture2D,
		actions: Array[StringName] = [], lore := "") -> AbilityGetScreen:
	var screen := AbilityGetScreen.new()
	tree.current_scene.add_child(screen)
	screen._build(title, description, art, actions)
	screen._set_lore(lore)
	screen._play()
	return screen

func _build(title: String, description: String, art: Texture2D, actions: Array[StringName]) -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.theme = THEME
	root.size = SCREEN
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_dim = ColorRect.new()
	_dim.color = Color(0.01, 0.02, 0.03, 0.0)
	_dim.size = SCREEN
	root.add_child(_dim)
	_rays = Control.new()
	_rays.size = SCREEN
	_rays.draw.connect(_draw_rays)
	root.add_child(_rays)
	_motes = _particles(70, 3.0, 260.0, Vector2(0, -1), 12.0, 30.0, 0.0)
	_motes.emitting = true
	root.add_child(_motes)
	_emblem = TextureRect.new()
	_emblem.texture = art
	_emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_emblem.size = Vector2.ONE * EMBLEM_SIZE
	_emblem.position = CENTER - _emblem.size / 2.0
	_emblem.pivot_offset = _emblem.size / 2.0
	_emblem.scale = Vector2.ONE * 0.2
	_emblem.modulate.a = 0.0
	root.add_child(_emblem)
	_sparks = _particles(90, 1.1, 0.0, Vector2(0, -1), 220.0, 480.0, 180.0)
	_sparks.one_shot = true
	_sparks.explosiveness = 0.95
	root.add_child(_sparks)
	_kicker = _label("NOVA HABILIDADE", 18, GOLD)
	_kicker.position.y = CENTER.y + EMBLEM_SIZE / 2.0 + 8.0
	root.add_child(_kicker)
	_title = _label(Lang.t(title).to_upper(), 46, TEXT)
	_title.position.y = _kicker.position.y + 24.0
	_title.add_theme_color_override("font_outline_color", Color(0.05, 0.25, 0.25))
	_title.add_theme_constant_override("outline_size", 6)
	root.add_child(_title)
	# os traços dourados saem dos lados do título (nome comprido: começam depois dele, sem riscar as letras)
	var title_half := _title.get_theme_font(&"font").get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x / 2.0
	var line_start := maxf(130.0, title_half + 18.0)
	for side in [-1.0, 1.0]:
		var line := ColorRect.new()
		line.color = GOLD
		line.size = Vector2(0, 2)
		line.position = Vector2(CENTER.x + side * line_start, _title.position.y + 34.0)
		line.set_meta("side", side)
		root.add_child(line)
		_lines.append(line)
	_desc = _label(description, 20, TEXT)
	_desc.position.y = _title.position.y + 64.0
	root.add_child(_desc)
	_keys = HBoxContainer.new()
	_keys.alignment = BoxContainer.ALIGNMENT_CENTER
	_keys.add_theme_constant_override("separation", 8)
	if not actions.is_empty():
		var prompt := ActionPrompt.new()
		prompt.actions = actions
		prompt.glyph_size = 44.0
		_keys.add_child(prompt)
	_keys.size = Vector2(SCREEN.x, 44)
	_keys.position = Vector2(0, _desc.position.y + 34.0)
	_keys.modulate.a = 0.0
	root.add_child(_keys)
	_lore = _label("", 17, LORE_COLOR)
	_lore.position.y = _keys.position.y + 52.0
	_lore.modulate.a = 0.0
	root.add_child(_lore)
	_prompt = ActionPrompt.with_text([&"attack"], "Continuar", 22.0, 16, GOLD, [&"jump"])
	_prompt.size = Vector2(SCREEN.x, 26)
	_prompt.position.y = SCREEN.y - 32.0
	_prompt.modulate.a = 0.0
	root.add_child(_prompt)
	_prompt_timer = Timer.new()
	_prompt_timer.one_shot = true
	_prompt_timer.wait_time = min_show_time
	_prompt_timer.timeout.connect(_on_prompt_timer_timeout)
	add_child(_prompt_timer)

func _set_lore(text: String) -> void:
	_lore.text = "“%s”" % Lang.t(text) if not text.is_empty() else ""

func _label(text: String, font_size: int, color: Color, centered := true) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if centered:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.size = Vector2(SCREEN.x, font_size + 12)
		label.modulate.a = 0.0
	return label

func _particles(amount: int, lifetime: float, spread_x: float, direction: Vector2, v_min: float, v_max: float, spread: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.amount = amount
	p.lifetime = lifetime
	p.position = CENTER
	p.emitting = false
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE if spread_x > 0.0 else CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_rect_extents = Vector2(spread_x, 200)
	p.emission_sphere_radius = 30.0
	p.direction = direction
	p.spread = spread if spread > 0.0 else 25.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = v_min
	p.initial_velocity_max = v_max
	p.damping_min = 40.0 if spread > 0.0 else 0.0
	p.damping_max = 90.0 if spread > 0.0 else 0.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 4.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(TEAL, 0.0))
	ramp.add_point(0.15, Color(0.8, 1.0, 0.95, 0.9))
	ramp.set_color(ramp.get_point_count() - 1, Color(TEAL, 0.0))
	p.color_ramp = ramp
	return p

func _play() -> void:
	get_tree().paused = true
	AudioManager.play(&"ability_get")
	var t := create_tween()
	# 1) escurece e os raios acendem
	t.set_parallel()
	t.tween_property(_dim, "color:a", 0.9, 0.5)
	t.tween_method(_set_rays_alpha, 0.0, 1.0, 0.8)
	# 2) o medalhão surge com um estouro de faíscas
	t.set_parallel(false)
	t.tween_interval(0.15)
	t.tween_callback(_sparks.restart)
	t.tween_callback(GameFeel.shake.bind(5.0, 0.25))
	t.set_parallel()
	t.tween_property(_emblem, "modulate:a", 1.0, 0.25)
	t.tween_property(_emblem, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# 3) nome entre os filetes, depois a descrição e as teclas
	t.set_parallel(false)
	t.tween_property(_kicker, "modulate:a", 1.0, 0.3)
	t.set_parallel()
	t.tween_property(_title, "modulate:a", 1.0, 0.4)
	for line: ColorRect in _lines:
		var side: float = line.get_meta("side")
		var end_x := line.position.x + (0.0 if side > 0.0 else -170.0)
		t.tween_property(line, "size:x", 170.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(line, "position:x", end_x, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.set_parallel(false)
	t.tween_property(_desc, "modulate:a", 1.0, 0.35)
	t.tween_property(_keys, "modulate:a", 1.0, 0.3)
	t.tween_property(_lore, "modulate:a", 1.0, 0.6)
	_prompt_timer.start()

func _process(delta: float) -> void:
	_rays_angle += delta * 0.25
	if _emblem.modulate.a >= 1.0 and not _closing:
		_emblem.scale = Vector2.ONE * (1.0 + 0.02 * sin(Time.get_ticks_msec() * 0.003))
	_rays.queue_redraw()

func _set_rays_alpha(value: float) -> void:
	_rays_alpha = value

## Raios de luz teal girando devagar atrás do medalhão.
func _draw_rays() -> void:
	if _rays_alpha <= 0.0:
		return
	var count := 14
	for i in count:
		var a := _rays_angle + i * TAU / count
		var half := 0.07
		var far := 520.0
		var points := PackedVector2Array([CENTER,
			CENTER + Vector2.from_angle(a - half) * far,
			CENTER + Vector2.from_angle(a + half) * far])
		var colors := PackedColorArray([Color(TEAL, 0.28 * _rays_alpha), Color(TEAL, 0.0), Color(TEAL, 0.0)])
		_rays.draw_polygon(points, colors)
	_rays.draw_circle(CENTER, EMBLEM_SIZE * 0.62, Color(TEAL, 0.08 * _rays_alpha))

## Segurança: saiu da árvore sem fechar (troca de sala): o jogo não fica pausado.
func _exit_tree() -> void:
	get_tree().paused = false

func _on_prompt_timer_timeout() -> void:
	_ready_to_close = true
	var t := create_tween().set_loops()
	t.tween_property(_prompt, "modulate:a", 1.0, 0.6)
	t.tween_property(_prompt, "modulate:a", 0.4, 0.6)

func _unhandled_input(event: InputEvent) -> void:
	if not _ready_to_close or _closing:
		return
	if event.is_action_pressed("attack") or event.is_action_pressed("jump") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		close()

func close() -> void:
	_closing = true
	AudioManager.play(&"ui_confirm")
	AudioManager.fade_sound(&"ability_get", 2.5) # o coro some junto com a visão, sem seguir alto no jogo
	var t := create_tween()
	t.set_parallel()
	for node: CanvasItem in [_emblem, _kicker, _title, _desc, _keys, _lore, _prompt, _motes]:
		t.tween_property(node, "modulate:a", 0.0, 0.35)
	for line: ColorRect in _lines:
		t.tween_property(line, "modulate:a", 0.0, 0.35)
	t.tween_property(_dim, "color:a", 0.0, 0.5)
	t.tween_method(_set_rays_alpha, 1.0, 0.0, 0.4)
	t.set_parallel(false)
	t.tween_callback(_finish)

func _finish() -> void:
	_closing = true
	get_tree().paused = false
	closed.emit()
	queue_free()
