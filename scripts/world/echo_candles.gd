extends Area2D
class_name EchoCandles

## As Velas da Liriel (Fase 7, proposta B): um degrau de velas na Praça do Santuário, uma para cada Último Eco.
## Começa apagado. Ao chegar perto, as velas dos ecos que o player traz acendem uma a uma; parado diante de uma vela
## acesa, a frase daquele Vagante aparece em cima.
## Cada vela acesa é uma marca da história ("vela_<eco>", vai para o save). Em 1, 4, 8, 12 e 16 velas entra a marca
## "velas_<n>", que a Liriel comenta uma vez (TalkingNpc.reaction_flags -> data/dialog/liriel_velas_<n>.tres).
## Origem no chão, no meio do degrau. Arte: tools/art/build_echo_candles.py.

signal candle_lit(echo_id: String)

const SLOTS: int = 16
const FLAG: String = "vela_"
const MILESTONES: Array[int] = [1, 4, 8, 12, 16]
const CANDLE_ART: Texture2D = preload("res://assets/sprites/world/santuario/vela_eco.png")
const STEP_ART: Texture2D = preload("res://assets/sprites/world/santuario/degrau_velas.png")
const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const ART_SCALE: float = 0.5 # a arte tem 2x o tamanho do jogo
const SPACING: float = 11.0
## Degrau de cada vela, da esquerda para a direita, e a altura do piso de cada degrau.
const ROWS: Array[int] = [0, 0, 1, 0, 1, 2, 1, 2, 2, 1, 2, 1, 0, 1, 0, 0]
const ROW_HEIGHT: Array[float] = [15.0, 29.0, 43.0]
## Ordem em que acendem: do meio para as pontas, espalhadas.
const ORDER: Array[int] = [7, 3, 12, 5, 10, 1, 14, 8, 2, 13, 6, 9, 4, 11, 0, 15]
const UNLIT := Color(0.62, 0.64, 0.7)
const NEAR := Color(1.25, 1.2, 1.1)
const COLOR_WORDS := Color(0.9, 0.97, 0.94)
const COLOR_WHO := Color(0.55, 0.88, 0.83)

@export var light_interval: float = 0.55
## Até onde uma vela "ouve" o player (px, na horizontal).
@export var listen_distance: float = 18.0
@export var caption_height: float = 104.0
@export var fade_time: float = 0.25

## Ecos com a vela acesa, na ordem em que acenderam (a posição é ORDER[índice]).
var lit: Array[String] = []
var near_echo: String = ""
var words: Label
var who: Label
var _candles: Array[Sprite2D] = []
var _flames: CandleFlames
var _glow: SantuarioWarmLight
var _caption: Node2D
var _caption_tween: Tween
var _timer: Timer
var _player: Player

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	_build()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	set_physics_process(false)
	# na ordem em que acenderam (a das marcas), para cada eco ficar sempre na mesma vela
	for flag: String in GameManager.story_flags:
		if flag.begins_with(FLAG) and LastEchoes.ALL.has(flag.trim_prefix(FLAG)) and lit.size() < SLOTS:
			_light(flag.trim_prefix(FLAG))

func _build() -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(SPACING * SLOTS + 60.0, 80.0)
	shape.shape = rect
	shape.position = Vector2(0, -40)
	add_child(shape)
	var steps := _sprite(STEP_ART)
	steps.position = Vector2(0, 1)
	add_child(steps)
	# de trás para a frente: o degrau de cima primeiro
	_candles.resize(SLOTS)
	for row: int in [2, 1, 0]:
		for i in SLOTS:
			if ROWS[i] == row:
				var candle := _sprite(CANDLE_ART)
				candle.position = Vector2(slot_x(i), -ROW_HEIGHT[row])
				candle.scale *= Vector2(-1.0 if i % 2 == 1 else 1.0, 0.8 + 0.1 * float((i * 5) % 4))
				candle.modulate = UNLIT
				add_child(candle)
				_candles[i] = candle
	_flames = CandleFlames.new()
	_flames.flame_height = 10.0
	_flames.glow_radius = 15.0
	add_child(_flames)
	_glow = SantuarioWarmLight.new()
	_glow.position = Vector2(0, -50)
	_glow.radius = 130.0
	_glow.base_energy = 0.0
	add_child(_glow)
	_build_caption()
	_timer = Timer.new()
	_timer.wait_time = light_interval
	_timer.timeout.connect(_light_next)
	add_child(_timer)

func _sprite(texture: Texture2D) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = texture
	s.offset = Vector2(0, -texture.get_height() / 2.0)
	s.scale = Vector2.ONE * ART_SCALE
	return s

func _build_caption() -> void:
	# montada 4x maior e reduzida (como o CavernasEchoCrystal), para o texto ficar nítido com o zoom da câmera
	_caption = Node2D.new()
	_caption.scale = Vector2(0.25, 0.25)
	_caption.position = Vector2(0, -caption_height)
	_caption.z_index = 6
	_caption.modulate.a = 0.0
	add_child(_caption)
	words = _label(58, COLOR_WORDS, -190.0, 180.0, VERTICAL_ALIGNMENT_BOTTOM)
	who = _label(44, COLOR_WHO, 0.0, 70.0, VERTICAL_ALIGNMENT_TOP)

func _label(font_size: int, color: Color, top: float, height: float, align: VerticalAlignment) -> Label:
	var label := Label.new()
	label.theme = THEME
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.05, 0.95))
	label.add_theme_constant_override("outline_size", 16)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = align
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size = Vector2(1200, height)
	label.position = Vector2(-600, top)
	_caption.add_child(label)
	return label

static func slot_x(slot: int) -> float:
	return (float(slot) - (SLOTS - 1) / 2.0) * SPACING

# --- Acender ---

func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	_player = body as Player
	set_physics_process(true)
	if not _player.last_echo_added.is_connected(_on_last_echo_added):
		_player.last_echo_added.connect(_on_last_echo_added)
	_start_lighting()

func _on_body_exited(body: Node2D) -> void:
	if body != _player:
		return
	_player.last_echo_added.disconnect(_on_last_echo_added)
	_player = null
	_timer.stop()
	set_physics_process(false)
	_listen("")

func _on_last_echo_added(_echo_id: String) -> void:
	_start_lighting()

func _start_lighting() -> void:
	if _timer.is_stopped() and _next_unlit() != "":
		_timer.start()

func _next_unlit() -> String:
	if _player != null:
		for echo_id in _player.stats.last_echoes:
			if not lit.has(echo_id) and lit.size() < SLOTS:
				return echo_id
	return ""

func _light_next() -> void:
	var echo_id := _next_unlit()
	if echo_id != "":
		GameManager.set_flag(FLAG + echo_id)
		_light(echo_id)
		AudioManager.play(&"anchor_light", to_global(_candles[ORDER[lit.size() - 1]].position), -8.0)
		for n in MILESTONES:
			if lit.size() >= n:
				GameManager.set_flag("velas_%d" % n)
		candle_lit.emit(echo_id)
	if _next_unlit() == "":
		_timer.stop()

func _light(echo_id: String) -> void:
	var candle := _candles[ORDER[lit.size()]]
	lit.append(echo_id)
	candle.modulate = Color.WHITE
	var wick := candle.position + Vector2(0, -CANDLE_ART.get_height() * absf(candle.scale.y) + 1.0)
	_flames.add_flame(wick)
	_glow.base_energy = 0.15 + 0.03 * lit.size()

# --- Ouvir ---

func _physics_process(_delta: float) -> void:
	var x := to_local(_player.global_position).x
	var best := ""
	var best_distance := listen_distance
	for i in lit.size():
		var d := absf(_candles[ORDER[i]].position.x - x)
		if d < best_distance:
			best_distance = d
			best = lit[i]
	_listen(best)

func _listen(echo_id: String) -> void:
	if echo_id == near_echo:
		return
	near_echo = echo_id
	for i in lit.size():
		_candles[ORDER[i]].modulate = NEAR if lit[i] == echo_id else Color.WHITE
	if _caption_tween != null:
		_caption_tween.kill()
	_caption_tween = create_tween()
	_caption_tween.tween_property(_caption, "modulate:a", 0.0, fade_time * _caption.modulate.a)
	if echo_id != "":
		_caption_tween.tween_callback(func() -> void:
			words.text = "\"%s\"" % Lang.t(LastEchoes.words(echo_id))
			who.text = "— " + Lang.t(LastEchoes.who(echo_id))
			_caption.position.x = _candles[ORDER[lit.find(echo_id)]].position.x)
		_caption_tween.tween_property(_caption, "modulate:a", 1.0, fade_time)
