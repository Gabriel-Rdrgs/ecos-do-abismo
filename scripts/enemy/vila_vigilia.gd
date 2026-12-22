extends EnemyBase
class_name VilaVigilia

## Última Vigília (elite da Vila Cerrada, V5): o último Vagante da guarda da ponte.
## (docs/01_game_design/proposta_elites.md, seção 2). Junta as duas lições da Vila: o golpe segurado e o fogo.
##   - Fica de costas, olhando a ponte quebrada, até o player chegar perto (ou bater nele).
##   - Corte segurado: a espada treme por windup_min..windup_max s. Aparável.
##   - Lanterna no chão (laranja, não se apara): o fogo corre `fire_steps` chamas para a frente. Resposta: passar
##     para o outro lado dele.
##   - Na metade da vida acende a lâmina (`ignite_time` s parado, a melhor hora de bater); daí em diante cada
##     corte deixa uma chama no chão.
## Vencido uma vez, não volta (marca DEFEATED_FLAG). Dá para fugir: longe de `leash` ele volta ao posto.
## Visual (VilaVigiliaVisuals) só escuta os sinais.

signal ai_state_changed(state: AiState)

enum AiState { WATCH, TURN, WALK, CUT_WINDUP, CUT, LANTERN_WINDUP, LANTERN, IGNITE, RECOVER }

const DEFEATED_FLAG := "vigilia_vencida"
const FIRE_SCENE: PackedScene = preload("res://scenes/projectiles/vila_fogo.tscn")
## Do centro do corpo ao chão (px).
const FOOT := 38.0

@export var walk_speed: float = 70.0
## Com a lâmina acesa ele tem pressa.
@export var lit_walk_speed: float = 95.0
@export var cut_range: float = 58.0
@export var turn_time: float = 0.6
@export var cut_active: float = 0.16
@export var recover_time: float = 0.75
@export var cut_damage: int = 92
@export var lantern_range: float = 220.0
@export var lantern_windup: float = 0.7
@export var lantern_recover: float = 0.8
@export var lantern_cooldown: float = 4.5
@export var lantern_damage: int = 74
## Chamas da lanterna (2 tiles cada), a primeira a `fire_first` px dele, uma a cada `fire_delay` s.
@export var fire_steps: int = 3
@export var fire_first: float = 52.0
@export var fire_delay: float = 0.12
@export var ignite_time: float = 1.0
## Até onde ele se afasta do posto atrás do player (px).
@export var leash: float = 512.0
## Para que lado ele olha quando está de vigia (a ponte quebrada).
@export var watch_facing: int = -1

@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var state_timer: Timer = $StateTimer
@onready var cooldown_timer: Timer = $LanternCooldown
@onready var fire_timer: Timer = $FireTimer

var ai_state: AiState = AiState.WATCH
var target: Player = null
## A lâmina está acesa (metade da vida).
var is_lit: bool = false
var _home_x: float = 0.0
var _attack_offset: Vector2
var _fire_left: int = 0
var _fire_x: float = 0.0
var _fire_dir: int = 1

func _ready() -> void:
	if GameManager.has_flag(DEFEATED_FLAG):
		is_dead = true # o prêmio (VilaBossDrop) já nasce à vista
		queue_free()
		return
	super._ready()
	_home_x = global_position.x
	_attack_offset = attack_shape.position
	attack_hitbox.monitoring = false
	detection_area.body_entered.connect(_on_detection_body_entered)
	detection_area.body_exited.connect(_on_detection_body_exited)
	attack_hitbox.area_entered.connect(_on_attack_hitbox_area_entered)
	state_timer.timeout.connect(_on_state_timer_timeout)
	fire_timer.timeout.connect(_on_fire_timer_timeout)
	(visual as VilaVigiliaVisuals).setup(self)
	set_facing(watch_facing)
	_on_facing_changed()

func _ai_process(delta: float) -> void:
	match ai_state:
		AiState.WATCH:
			velocity.x = 0.0
			if target != null and absf(target.global_position.x - _home_x) <= leash:
				_start(AiState.TURN, turn_time)
		AiState.WALK:
			_walk()
		AiState.CUT:
			# um passo à frente no começo do golpe, sem cair da ponte
			var pushing := state_timer.time_left > cut_active * 0.5 and not blocked(facing_direction)
			velocity.x = 130.0 * facing_direction if pushing else 0.0
		_:
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)

func _walk() -> void:
	if not is_lit and current_hp * 2 <= max_hp:
		_start(AiState.IGNITE, ignite_time)
		return
	if target == null or absf(target.global_position.x - _home_x) > leash:
		_walk_home()
		return
	var dx := target.global_position.x - global_position.x
	var dist := absf(dx)
	set_facing(1 if dx > 0.0 else -1)
	if dist <= cut_range:
		if cooldown_timer.is_stopped() and randf() < 0.35:
			_start_lantern()
		else:
			_start_cut()
	elif dist <= lantern_range and dist >= cut_range * 1.6 and cooldown_timer.is_stopped():
		_start_lantern()
	else:
		velocity.x = 0.0 if blocked(facing_direction) else _speed() * facing_direction

func _speed() -> float:
	return lit_walk_speed if is_lit else walk_speed

## O player foi embora: volta ao posto e torna a olhar a ponte.
func _walk_home() -> void:
	var dx := _home_x - global_position.x
	if absf(dx) < 6.0 or blocked(1 if dx > 0.0 else -1):
		velocity.x = 0.0
		set_facing(watch_facing)
		_set_ai_state(AiState.WATCH)
		return
	set_facing(1 if dx > 0.0 else -1)
	velocity.x = _speed() * facing_direction

## Parede ou buraco logo ao lado `dir` (-1 esquerda, 1 direita).
func blocked(dir: int) -> bool:
	var space := get_world_2d().direct_space_state
	var from := global_position
	var wall := PhysicsRayQueryParameters2D.create(from, from + Vector2(dir * 26, 0), 16)
	return not space.intersect_ray(wall).is_empty() or not _has_floor(from.x + dir * 24.0)

func _has_floor(x: float) -> bool:
	var top := Vector2(x, global_position.y)
	var ray := PhysicsRayQueryParameters2D.create(top, top + Vector2(0, FOOT + 14.0), 16)
	return not get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

func _start_cut() -> void:
	var hold := roll_windup(0.6)
	_start(AiState.CUT_WINDUP, hold)
	start_hold_tremor(hold, 0.3)

func _start_lantern() -> void:
	cooldown_timer.start(lantern_cooldown)
	_start(AiState.LANTERN_WINDUP, lantern_windup)

func _start(state: AiState, time: float) -> void:
	velocity.x = 0.0
	_set_ai_state(state)
	state_timer.start(time)

func _set_ai_state(state: AiState) -> void:
	if state == ai_state:
		return
	ai_state = state
	ai_state_changed.emit(state)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.CUT_WINDUP:
			stop_hold_tremor()
			_start(AiState.CUT, cut_active)
			attack_hitbox.monitoring = true
		AiState.CUT:
			attack_hitbox.set_deferred("monitoring", false)
			if is_lit:
				_spawn_fire(global_position.x + 62.0 * facing_direction, 0, 2.0)
			_start(AiState.RECOVER, recover_time)
		AiState.LANTERN_WINDUP:
			_start(AiState.LANTERN, lantern_recover)
			_run_fire()
		AiState.IGNITE:
			is_lit = true
			_set_ai_state(AiState.WALK)
		AiState.TURN, AiState.LANTERN, AiState.RECOVER:
			_set_ai_state(AiState.WALK)

## A lanterna bateu no chão: as chamas nascem uma depois da outra, afastando-se dele.
func _run_fire() -> void:
	_fire_dir = facing_direction
	_fire_x = global_position.x + fire_first * _fire_dir
	_fire_left = fire_steps
	GameFeel.shake(3.0, 0.15)
	_on_fire_timer_timeout()

func _on_fire_timer_timeout() -> void:
	if _fire_left <= 0 or not _has_floor(_fire_x):
		return # acabou, ou a ponte acabou
	_spawn_fire(_fire_x, lantern_damage, 3.0)
	_fire_left -= 1
	_fire_x += 62.0 * _fire_dir
	fire_timer.start(fire_delay)

## `burst`: dano da chama nascendo (a onda); depois ela queima como a do Lanterneiro. 0 = só queima.
func _spawn_fire(x: float, burst: int, seconds: float) -> void:
	if not _has_floor(x):
		return
	var fire := FIRE_SCENE.instantiate() as VilaFogo
	fire.duration = seconds
	fire.burst = burst
	fire.position = Vector2(x, global_position.y + FOOT) - (get_parent() as Node2D).global_position
	get_parent().add_child(fire)

func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	strike(area, cut_damage)

func _on_detection_body_entered(body: Node2D) -> void:
	if body is Player:
		target = body as Player

func _on_detection_body_exited(body: Node2D) -> void:
	if body == target:
		target = null

## Apanhou de costas: acorda na hora.
func _on_damaged(source_position: Vector2) -> void:
	if ai_state == AiState.WATCH:
		_start(AiState.TURN, turn_time * 0.5)
	if source_position != Vector2.INF and blocked(1 if velocity.x > 0.0 else -1):
		velocity.x = 0.0 # não é empurrado para fora da ponte

func _on_facing_changed() -> void:
	attack_shape.position = Vector2(_attack_offset.x * facing_direction, _attack_offset.y)

func _cancel() -> void:
	stop_hold_tremor()
	state_timer.stop()
	_fire_left = 0
	attack_hitbox.set_deferred("monitoring", false)

func _on_parried() -> void:
	_cancel()
	_start(AiState.RECOVER, recover_time)

func _on_stunned() -> void:
	_cancel()
	_set_ai_state(AiState.RECOVER)

func _on_stun_ended() -> void:
	_set_ai_state(AiState.WALK)

func _on_died() -> void:
	_cancel()
	GameManager.set_flag(DEFEATED_FLAG)
