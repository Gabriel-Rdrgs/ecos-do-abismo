extends CavernasGolem
class_name CavernasGolemEspelhado

## Golem Espelhado (elite das Cavernas, K6): um Golem que os Lapidários cobriram com placas do teto do Salão dos Espelhos.
## (docs/01_game_design/proposta_elites.md, seção 3). O que muda em relação ao Golem comum (CavernasGolem):
##   - Placas: a magia que vem pela FRENTE volta (CavernasMirror). Pelas costas ela entra.
##   - Fileira de cristais (laranja, não se apara): de longe, bate a maça e o chão brilha em `row_count` pontos, um depois do
##     outro; cada um sobe `row_warn` s depois do brilho. Resposta: pular ou dash no ritmo.
##   - Na metade da vida as placas caem: não reflete mais, mas se vira mais rápido (`broken_turn_time`).
##   - A maça dele abre a parede rachada do beco (o segredo do Coração de Âmbar).
## Espera no lugar dele até o player chegar perto; a mais de `leash` px do posto, desiste e volta: dá para fugir.
## Vencido uma vez, não volta (marca DEFEATED_FLAG).

signal plates_broken

const ROW_STRIP: Texture2D = preload("res://assets/sprites/enemy/golem_fileira_cristal.png")
const DEFEATED_FLAG := "golem_espelhado_vencido"

@export var row_min_range: float = 96.0
@export var row_max_range: float = 300.0
@export var row_cooldown: float = 4.0
@export var row_windup: float = 0.55
@export var row_count: int = 3
@export var row_first: float = 76.0
@export var row_spacing: float = 64.0
## Entre o brilho de um ponto e o do seguinte (s).
@export var row_delay: float = 0.28
@export var row_warn: float = 0.4
@export var row_damage: int = 74
@export var broken_turn_time: float = 0.45
## Parado enquanto as placas caem (s): a melhor hora de bater.
@export var break_time: float = 1.1
@export var leash: float = 480.0

@onready var mirror: CavernasMirror = $Mirror
@onready var row_cooldown_timer: Timer = $RowCooldown
@onready var row_timer: Timer = $RowTimer

## O golpe atual é a fileira (o aviso é laranja).
var is_row: bool = false
var has_plates: bool = true
var _home_x: float = 0.0
var _row_left: int = 0
var _row_x: float = 0.0
var _row_dir: int = 1
var _mirror_offset: Vector2

func _ready() -> void:
	if GameManager.has_flag(DEFEATED_FLAG):
		is_dead = true
		queue_free()
		return
	_mirror_offset = mirror.position
	super._ready()
	slam_sound = &"golem_espelhado_slam"
	state_sounds[AiState.WINDUP] = &"golem_espelhado_windup"
	_home_x = global_position.x
	row_timer.timeout.connect(_on_row_timer_timeout)
	mirror.reflected.connect(func(_shot: Node2D) -> void: AudioManager.play(&"golem_espelhado_reflete", global_position))

func _ai_process(delta: float) -> void:
	if ai_state == AiState.PATROL and (target == null or not _in_leash(target.global_position.x)):
		_go_home()
		return
	if ai_state == AiState.CHASE:
		if has_plates and current_hp * 2 <= max_hp:
			_break_plates()
			return
		if target != null and not _in_leash(target.global_position.x):
			_set_state(AiState.PATROL)
			return
		if _wants_row():
			is_row = true
			_start(AiState.WINDUP, row_windup)
			AudioManager.play(&"golem_espelhado_fileira_warn", global_position)
			return
	super._ai_process(delta)

func _in_leash(x: float) -> bool:
	return absf(x - _home_x) <= leash

## Sem ninguém por perto ele não ronda: volta ao posto e fica.
func _go_home() -> void:
	var dx := _home_x - global_position.x
	if absf(dx) < 8.0:
		velocity.x = 0.0
		return
	var side := 1 if dx > 0.0 else -1
	if side != facing_direction:
		set_facing(side)
	velocity.x = patrol_speed * side

func _wants_row() -> bool:
	if target == null or not row_cooldown_timer.is_stopped():
		return false
	var to := target.global_position - global_position
	return signf(to.x) == float(facing_direction) and absf(to.x) >= row_min_range and absf(to.x) <= row_max_range and absf(to.y) < 110.0

func _on_state_timer_timeout() -> void:
	if ai_state == AiState.WINDUP and is_row:
		_start(AiState.SLAM, slam_active_time) # a maça bate no chão perto dele: quem machuca são os cristais
		GameFeel.shake(3.5, 0.2)
		AudioManager.play(slam_sound, global_position)
		_row_left = row_count
		_row_dir = facing_direction
		_row_x = global_position.x + row_first * _row_dir
		_on_row_timer_timeout()
		row_cooldown_timer.start(row_cooldown)
		return
	super._on_state_timer_timeout()
	if ai_state == AiState.SLAM:
		_crack_walls()
	elif ai_state != AiState.STUCK:
		is_row = false

func _on_row_timer_timeout() -> void:
	if _row_left <= 0 or is_dead:
		return
	var crystal := CavernasGroundHazard.spawn(get_parent(), Vector2(_row_x, global_position.y) - (get_parent() as Node2D).global_position, row_damage, row_warn, false)
	crystal.strip = ROW_STRIP
	crystal.strike_sound = &"golem_espelhado_fileira"
	_row_left -= 1
	_row_x += row_spacing * _row_dir
	if _row_left > 0:
		row_timer.start(row_delay)

## A maça acertou uma parede rachada: ela quebra (quem não viu o segredo o descobre lutando).
func _crack_walls() -> void:
	var rect := (attack_shape.shape as RectangleShape2D).size
	var hit := Rect2(attack_shape.global_position - rect / 2.0, rect).grow(6.0)
	var room := owner if owner != null else get_parent().get_parent()
	for wall: Node in room.find_children("*", "BreakableWall", true, false):
		if hit.intersects((wall as BreakableWall).global_rect()):
			(wall as BreakableWall).open_from(global_position)

func _break_plates() -> void:
	has_plates = false
	mirror.active = false
	turn_time = broken_turn_time
	is_row = false
	_start(AiState.STUCK, break_time)
	AudioManager.play(&"golem_espelhado_quebra", global_position)
	GameFeel.shake(5.0, 0.3)
	plates_broken.emit()

func _on_facing_changed() -> void:
	super._on_facing_changed()
	mirror.position = Vector2(_mirror_offset.x * facing_direction, _mirror_offset.y)

## Atordoado, as placas não seguram nada: a magia entra dos dois lados.
func _on_stunned() -> void:
	_row_left = 0
	is_row = false
	mirror.active = false
	super._on_stunned()

func _on_stun_ended() -> void:
	mirror.active = has_plates
	super._on_stun_ended()

func _on_died() -> void:
	_row_left = 0
	mirror.active = false
	super._on_died()
	GameManager.set_flag(DEFEATED_FLAG)
