extends Area2D
class_name Checkpoint

## Âncora de Eco (o "checkpoint"). Com o player perto, aperte "interact" (tecla E):
##   1. o Eco-Vagante se ajoelha virado para a Âncora (PlayerRest);
##   2. primeira vez: a Âncora DESPERTA (luz se junta, a chama nasce, letreiro na tela);
##      outras vezes: a chama pulsa;
##   3. o descanso acontece (rest()): vida, stamina, mana e âmbar cheios, vira o ponto de
##      renascimento, os inimigos voltam e o jogo salva;
##   4. o menu da Âncora surge (RestMenu, grupo "rest_menu"); ao sair, o player levanta.
## rest() sozinho só descansa (com o efeito), sem ajoelhar nem abrir o menu.
## Nós: SpawnPoint (Marker2D, onde o player renasce), Prompt (placa + tecla + texto),
## Visual (Altar, Flame), SequenceTimer. O despertar usa scenes/vfx/vfx_ancora_despertar.tscn
## (6 quadros: 0–2 a luz se juntando, 3–5 a chama nascendo; o quadro 5 é igual à Flame).

signal rested_here

const REST_VFX: PackedScene = preload("res://scenes/vfx/vfx_descanso.tscn")
const AWAKEN_VFX: PackedScene = preload("res://scenes/vfx/vfx_ancora_despertar.tscn")
## Base da chama (no topo da bacia do altar): quantos px abaixo do centro da Flame. Assim um altar
## de outro tamanho (a Âncora principal do Santuário) só precisa mudar a posição da Flame.
const FLAME_BASE_BELOW: float = 13.0
## Distância, na folha do despertar, do centro do quadro até a base da chama (px).
const AWAKEN_BASE_OFFSET: float = 59.0
const FLAME_SCALE: float = 0.22

## Tempo de ajoelhar antes de a Âncora reagir.
@export var kneel_time: float = 0.4
## Primeira vez: a luz se juntando antes da chama nascer.
@export var awaken_time: float = 1.1
## Primeira vez: tempo do letreiro "Âncora de Eco desperta" antes do menu (o letreiro dura 1,6 s).
@export var banner_time: float = 1.9
## Outras vezes: o pulso da chama antes do menu.
@export var flare_time: float = 0.55

enum Step { NONE, KNEEL, AWAKEN, BANNER, FLARE }

@onready var spawn_point: Marker2D = $SpawnPoint
@onready var prompt: Node2D = $Prompt
@onready var visual: Node2D = $Visual
@onready var flame: SpriteVfx = $Visual/Flame
@onready var sequence_timer: Timer = $SequenceTimer

var is_lit: bool = false
var _player: Player = null
## Jogador que está descansando agora (fica mesmo se _player mudar).
var _rester: Player = null
var _step: Step = Step.NONE

func _ready() -> void:
	prompt.visible = false
	flame.visible = false # só aparece depois do primeiro descanso
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	sequence_timer.one_shot = true
	sequence_timer.timeout.connect(_on_sequence_timer_timeout)

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _step != Step.NONE or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_start_rest_sequence()

## Descansa de fato (também usado direto pelos testes). Com efeito de despertar
## na primeira vez e de pulso nas outras.
func rest() -> void:
	var player := _rester if _rester != null else _player
	if player == null:
		return
	var first_time := not is_lit
	GameManager.rest_at(player, spawn_point.global_position, self)
	light()
	if first_time:
		_play_ignite()
	else:
		_play_flare()
	rested_here.emit()

## Acende a chama sem clarão nem efeito (usado também ao carregar o save).
func light() -> void:
	is_lit = true
	flame.visible = true

# --- Sequência do descanso (um Timer, um passo por vez) ---

func _start_rest_sequence() -> void:
	_rester = _player
	prompt.visible = false
	_rester.rester.begin(global_position.x)
	_next(Step.KNEEL, kneel_time)

func _on_sequence_timer_timeout() -> void:
	match _step:
		Step.KNEEL:
			if is_lit:
				rest()
				_next(Step.FLARE, flare_time)
			else:
				_play_gather()
				_next(Step.AWAKEN, awaken_time)
		Step.AWAKEN:
			rest()
			get_tree().call_group("rest_menu", "show_banner", "Âncora de Eco desperta")
			_next(Step.BANNER, banner_time)
		Step.BANNER, Step.FLARE:
			_step = Step.NONE
			_open_menu()

func _next(step: Step, time: float) -> void:
	_step = step
	sequence_timer.start(time)

func _open_menu() -> void:
	var menu := get_tree().get_first_node_in_group("rest_menu") as RestMenu
	if menu == null:
		_on_menu_closed() # fase sem menu: só levanta
		return
	menu.closed.connect(_on_menu_closed, CONNECT_ONE_SHOT)
	menu.open(_rester, flame.global_position)

func _on_menu_closed() -> void:
	if is_instance_valid(_rester):
		_rester.rester.stand_up()
	_rester = null
	if _player != null:
		prompt.visible = true

# --- Efeitos (Tweens: só visual) ---

## Despertar, parte 1: pontos de luz teal giram e se juntam onde a chama vai nascer
## (quadros 0–2, maiores, ocupando todo o awaken_time) e o altar vai clareando.
func _play_gather() -> void:
	var swirl := _spawn_awaken_vfx(0, 2, 3.0 / awaken_time, 0.45)
	swirl.modulate = Color(1.2, 1.3, 1.3, 2.2) # os pontos da arte são fracos no céu claro
	var tween := create_tween()
	tween.tween_property(visual, "modulate", Color(1.5, 1.6, 1.6), awaken_time)

## Despertar, parte 2: a chama explode para cima e se acalma (quadros 3–5); no fim a
## Flame (em loop) assume no mesmo lugar. Clarão forte e anel de luz grande.
func _play_ignite() -> void:
	_spawn_awaken_vfx(3, 5, 9.0, FLAME_SCALE)
	AudioManager.play(&"anchor_light", flame.global_position)
	flame.scale = Vector2.ZERO
	var tween := create_tween().set_parallel()
	tween.tween_property(flame, "scale", Vector2.ONE * FLAME_SCALE, 0.08).set_delay(0.3)
	visual.modulate = Color(2.4, 2.4, 2.4)
	tween.tween_property(visual, "modulate", Color(1, 1, 1), 0.9)
	_spawn_rest_vfx(1.6)

## Descanso numa Âncora já acesa: a chama incha e volta, clarão leve e anel de luz.
func _play_flare() -> void:
	AudioManager.play(&"anchor_rest", flame.global_position)
	flame.scale = Vector2.ONE * FLAME_SCALE
	var grow := create_tween()
	grow.tween_property(flame, "scale", Vector2.ONE * FLAME_SCALE * 1.4, 0.15)
	grow.tween_property(flame, "scale", Vector2.ONE * FLAME_SCALE, 0.35)
	visual.modulate = Color(1.6, 1.6, 1.6)
	create_tween().tween_property(visual, "modulate", Color(1, 1, 1), 0.45)
	_spawn_rest_vfx(1.0)

## Pedaço da folha do despertar, com a base da chama sempre no mesmo ponto do altar.
func _spawn_awaken_vfx(first: int, last: int, fps: float, size: float) -> SpriteVfx:
	var vfx := AWAKEN_VFX.instantiate() as SpriteVfx
	vfx.first_frame = first
	vfx.last_frame = last
	vfx.fps = fps
	vfx.scale = Vector2.ONE * size
	vfx.position = Vector2(0, flame.position.y + FLAME_BASE_BELOW - AWAKEN_BASE_OFFSET * size)
	add_child(vfx)
	return vfx

func _spawn_rest_vfx(size: float) -> void:
	var vfx := REST_VFX.instantiate() as Node2D
	vfx.position = Vector2(0, -26)
	vfx.scale *= size
	add_child(vfx)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		prompt.visible = _step == Step.NONE and _rester == null

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		prompt.visible = false
