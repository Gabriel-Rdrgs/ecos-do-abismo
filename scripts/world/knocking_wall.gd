extends Area2D
class_name KnockingWall

## Parede com um Vagante perdido atrás (LostVagantes, "Três Batidas"). De tempos em tempos ele bate três vezes: o som
## guia, e a poeira salta da parede a cada batida (a pista de quem joga sem som). De perto, "Bater" responde: três
## batidas suas, uma pausa, três dele mais depressa, e a parede cai por dentro (BreakableWall, que guarda a abertura
## no save). Golpes não abrem. Ele então se vira, fica de pé, diz a frase dele e vai para o Santuário.
## Origem: no chão, no meio da parede. Layer 0 / Mask 1. Montado pelo gerador (`knocking_wall`).

signal opened(lost_id: String)

enum Step { WAITING, ANSWERING, REPLYING, DONE }

const FIGURE: Texture2D = preload("res://assets/sprites/world/vagante_perdido.png")
const FIGURE_SCALE: float = 0.333
const KNOCKS: int = 3

@export var lost_id: String = ""
## Lado em que fica quem está na sala: -1 esquerda da parede, 1 direita.
@export var room_side: int = 1
@export var wall_path: NodePath
## Até onde ele "sente" alguém passar e começa a bater (px).
@export var hear_distance: float = 620.0
@export var cycle_time: float = 4.2
@export var knock_gap: float = 0.34
@export var reply_gap: float = 0.2
@export var reply_pause: float = 0.9
@export var leave_time: float = 1.6

var step: Step = Step.WAITING
var figure: Sprite2D
var _wall: BreakableWall
var _player: Player
var _knocks_left: int = 0
var _timer: Timer
var _dust: CPUParticles2D

@onready var prompt: WorldPrompt = $Prompt

func _ready() -> void:
	_wall = get_node_or_null(wall_path) as BreakableWall
	if LostVagantes.is_found(lost_id) or _wall == null:
		step = Step.DONE
		return
	_wall.lock_hits()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_figure()
	_build_dust()
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer)
	add_child(_timer)
	_knocks_left = KNOCKS
	_timer.start(1.2)

func _build_figure() -> void:
	figure = Sprite2D.new()
	figure.name = "Vagante"
	figure.texture = FIGURE
	figure.hframes = 4 # batendo, punho na parede, percebe, de pé
	figure.offset = Vector2(0, -102)
	figure.scale = Vector2.ONE * FIGURE_SCALE
	figure.position = Vector2(-room_side * 44.0, 0)
	figure.flip_h = room_side < 0
	add_child(figure)

func _build_dust() -> void:
	_dust = CPUParticles2D.new()
	_dust.name = "PoeiraDaBatida"
	_dust.position = Vector2(room_side * 17.0, -44.0)
	_dust.emitting = false
	_dust.one_shot = true
	_dust.explosiveness = 0.95
	_dust.amount = 7
	_dust.lifetime = 0.7
	_dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_dust.emission_rect_extents = Vector2(2, 14)
	_dust.direction = Vector2(room_side, -0.2)
	_dust.spread = 35.0
	_dust.gravity = Vector2(0, 150)
	_dust.initial_velocity_min = 20.0
	_dust.initial_velocity_max = 55.0
	_dust.scale_amount_min = 1.5
	_dust.scale_amount_max = 3.0
	_dust.color = Color(0.74, 0.72, 0.68, 0.85)
	_dust.z_index = 11 # na frente do véu da parede
	add_child(_dust)

# --- Batidas ---

func _on_timer() -> void:
	match step:
		Step.WAITING:
			if _knocks_left == 0:
				_knocks_left = KNOCKS
			if _knocks_left == KNOCKS and not _is_heard():
				_timer.start(0.5)
				return
			_knock(0.0)
			_timer.start(knock_gap if _knocks_left > 0 else cycle_time)
		Step.ANSWERING:
			if _knocks_left > 0:
				_knock(3.0)
				_timer.start(knock_gap if _knocks_left > 0 else reply_pause)
			else:
				step = Step.REPLYING
				_knocks_left = KNOCKS
				_on_timer()
		Step.REPLYING:
			if _knocks_left > 0:
				_knock(1.0)
				_timer.start(reply_gap if _knocks_left > 0 else 0.45)
			else:
				_open()

func _knock(volume: float) -> void:
	_knocks_left -= 1
	AudioManager.play(&"batida", to_global(Vector2(0, -44)), volume)
	_dust.restart()

func _is_heard() -> bool:
	var player := GameManager.current_player()
	return player != null and player.global_position.distance_to(global_position) <= hear_distance

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or step != Step.WAITING or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		answer()

## O jogador bate de volta (também usado pelos testes).
func answer() -> void:
	if step != Step.WAITING:
		return
	step = Step.ANSWERING
	prompt.hide()
	_knocks_left = KNOCKS
	_on_timer()

func _open() -> void:
	step = Step.DONE
	GameManager.set_flag(LostVagantes.FOUND + lost_id)
	_wall.open_from(to_global(Vector2(-room_side * 80.0, -44.0))) # cai para o lado de quem respondeu
	figure.frame = 1
	opened.emit(lost_id)
	var tween := create_tween()
	tween.tween_interval(0.8)
	tween.tween_callback(func() -> void: figure.frame = 2)
	tween.tween_interval(0.7)
	tween.tween_callback(_speak)
	tween.tween_interval(2.6)
	tween.tween_callback(func() -> void: AudioManager.play(&"ultimo_eco_absorve", figure.global_position, -8.0))
	tween.tween_property(figure, "position:x", figure.position.x + room_side * 26.0, leave_time)
	tween.parallel().tween_property(figure, "modulate:a", 0.0, leave_time)
	tween.tween_callback(figure.queue_free)

func _speak() -> void:
	figure.frame = 3
	var player := GameManager.current_player()
	if player == null:
		return
	var house := LostVagantes.house(lost_id)
	NpcVoice.say(self, "vagante_perdido", LostVagantes.words(lost_id))
	LastEchoWords.show_text(player, LostVagantes.words(lost_id), Lang.t("Quem é da casa %d") % house)
	get_tree().call_group("rest_menu", "show_banner", "Três Batidas", "Na Vila, uma janela se acendeu: casa %d" % house)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		if step == Step.WAITING:
			prompt.show_text(Lang.t("Bater"), true)

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		prompt.hide()
