extends EnemyBase
class_name PantanoFolha

## Uma Folha Solta (Pântano da Podridão): página arrancada que dorme no chão entre papéis velhos. Vem sempre em
## grupo de 3 (PantanoFolhas, o nó pai, decide quando acordam e a fila do mergulho). Números:
## docs/01_game_design/inimigos_pantano.md (4). Fraca: 25 de vida, sem postura, um golpe de espada.
## - Acordar: sobe `rise_height` px devagar (`wake_time` s). O grupo toca o farfalhar.
## - Flutua acima do jogador, cada uma no seu lugar da fila (`slot`).
## - Mergulho: para no ar e TREME `tremble_time` s (brilho branco-teal na borda: aparável) e mergulha em linha reta
##   até onde o jogador ESTAVA. Aparada: vira pó (morre). Errou: escorrega 1 tile pelo chão e sobe de novo.
## - Com a área expirando (PantanoBreath), o papel pesa: cada uma plana de volta ao lugar onde dormia e dorme
##   (quem está mergulhando termina o mergulho antes). Papel não sofre com lodo nem espinhos (voa e escorrega).
## Visual: PantanoFolhaVisuals. Nós extras: AttackHitbox, StateTimer.

signal ai_state_changed(state: AiState)

enum AiState { SLEEP, WAKE, HOVER, TREMBLE, DIVE, SLIDE, RISE, SETTLE }

@export var rise_height: float = 64.0
@export var wake_time: float = 0.6
@export var hover_speed: float = 90.0
## Altura em que flutua acima do jogador (px) e distância entre as folhas da fila.
@export var hover_height: float = 72.0
@export var slot_gap: float = 30.0
@export var tremble_time: float = 0.4
@export var dive_speed: float = 360.0
@export var max_dive_time: float = 1.2
@export var slide_distance: float = 32.0
@export var slide_time: float = 0.3
@export var rise_time: float = 0.5
## Velocidade com que plana de volta ao lugar onde dormia (px/s).
@export var settle_speed: float = 120.0
## Peso do golpe (DifficultyTiers 4.6): mergulho 1,0 de um fraco (58 na F2).
const DIVE_WEIGHT := 1.0

@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var state_timer: Timer = $StateTimer

var ai_state: AiState = AiState.SLEEP
var target: Player = null
## Lugar na fila (-1, 0, 1): o grupo define.
var slot: int = 0
var dive_direction: Vector2 = Vector2.ZERO
var _rest_point: Vector2
var _settle_pending: bool = false
var _from: Vector2
var _goal: Vector2
var _dive_age: float = 0.0

func _ready() -> void:
	super._ready()
	tier = DifficultyTiers.Tier.F2
	threat = DifficultyTiers.Threat.WEAK
	gravity = 0.0
	immune_to_hazards = true
	state_sounds = { AiState.TREMBLE: &"pantano_folhas_tremor", AiState.DIVE: &"pantano_folhas_mergulho" }
	attack_hitbox.monitoring = false
	attack_hitbox.area_entered.connect(func(a: Area2D) -> void:
		if ai_state == AiState.DIVE: strike(a, CombatCalculator.enemy_damage(tier, threat, DIVE_WEIGHT)))
	state_timer.timeout.connect(_on_state_timer_timeout)
	if visual.has_method("setup"):
		visual.call("setup", self)

func is_awake() -> bool:
	return not ai_state in [AiState.SLEEP, AiState.SETTLE]

func is_idle_in_air() -> bool:
	return ai_state == AiState.HOVER

## O grupo acorda esta folha (com o jogador `p` por perto).
func wake(p: Player) -> void:
	target = p
	_settle_pending = false
	if ai_state != AiState.SLEEP:
		return
	_rest_point = global_position # onde dormia: volta para cá quando o papel pesa
	_from = global_position
	_goal = global_position + Vector2(0, -rise_height)
	_start(AiState.WAKE, wake_time)

## O grupo manda mergulhar (começa pelo tremor).
func dive() -> void:
	if ai_state != AiState.HOVER or target == null:
		return
	_start(AiState.TREMBLE, tremble_time)

## O papel pesa (a área expira): desce e dorme onde está.
func settle() -> void:
	if ai_state in [AiState.SLEEP, AiState.SETTLE]:
		return
	if ai_state in [AiState.DIVE, AiState.SLIDE]:
		_settle_pending = true # termina o mergulho e então desce
		return
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	_begin_settle()

## Plana de volta ao lugar onde dormia, atravessando o que houver no caminho (é papel ao vento).
func _begin_settle() -> void:
	collision_mask = 0
	_set_state(AiState.SETTLE)

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if is_dead:
		velocity = Vector2.ZERO

func _ai_process(delta: float) -> void:
	match ai_state:
		AiState.SLEEP, AiState.TREMBLE:
			velocity = Vector2.ZERO
		AiState.WAKE, AiState.RISE:
			var k := 1.0 - state_timer.time_left / maxf(state_timer.wait_time, 0.01)
			var want := _from.lerp(_goal, k * k * (3.0 - 2.0 * k))
			velocity = (want - global_position) / maxf(delta, 0.001)
		AiState.HOVER:
			if target == null or not is_instance_valid(target):
				velocity = velocity.move_toward(Vector2.ZERO, 420.0 * delta)
				return
			var spot := target.global_position + Vector2(slot * slot_gap, -hover_height + sin(Time.get_ticks_msec() / 400.0 + slot) * 4.0)
			var want := (spot - global_position).limit_length(hover_speed)
			velocity = velocity.move_toward(want, 520.0 * delta)
			set_facing(1 if target.global_position.x >= global_position.x else -1)
		AiState.DIVE:
			_dive_age += delta
			var ramp := clampf(_dive_age / 0.1, 0.0, 1.0)
			velocity = velocity.move_toward(dive_direction * dive_speed * ramp, 2400.0 * delta)
			if get_slide_collision_count() > 0:
				_end_dive()
		AiState.SLIDE:
			var slide := Vector2(dive_direction.x, 0).normalized() * slide_distance / slide_time
			velocity = velocity.move_toward(slide, 900.0 * delta)
		AiState.SETTLE:
			var to := _rest_point - global_position
			if to.length() < 3.0:
				global_position = _rest_point
				velocity = Vector2.ZERO
				collision_mask = 16
				_set_state(AiState.SLEEP)
			else:
				var want := to.normalized() * minf(settle_speed, to.length() / maxf(delta, 0.001))
				velocity = velocity.move_toward(want, 480.0 * delta)

func _set_state(state: AiState) -> void:
	if state == ai_state:
		return
	ai_state = state
	ai_state_changed.emit(state)
	play_state_sound(state)

func _start(state: AiState, time: float) -> void:
	_set_state(state)
	state_timer.start(time)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.WAKE, AiState.RISE:
			_set_state(AiState.HOVER)
		AiState.TREMBLE:
			var aim := target.global_position + Vector2(0, -16) if target != null and is_instance_valid(target) else global_position + Vector2(0, 64)
			dive_direction = (aim - global_position).normalized()
			if dive_direction == Vector2.ZERO:
				dive_direction = Vector2.DOWN
			set_facing(1 if dive_direction.x >= 0.0 else -1)
			attack_hitbox.monitoring = true
			_dive_age = 0.0
			_start(AiState.DIVE, max_dive_time)
		AiState.DIVE:
			_end_dive()
		AiState.SLIDE:
			if _settle_pending:
				_settle_pending = false
				_begin_settle()
				return
			_from = global_position
			_goal = global_position + Vector2(0, -rise_height)
			_start(AiState.RISE, rise_time)

## Errou: escorrega pelo chão e sobe de novo.
func _end_dive() -> void:
	attack_hitbox.set_deferred("monitoring", false)
	_start(AiState.SLIDE, slide_time)

## Aparada: vira pó.
func receive_parry() -> void:
	if is_dead:
		return
	parried.emit()
	FallenMemories.on_parried(memory_id)
	_on_hurt(current_hp, Vector2.INF)

func _apply_knockback(_source_position: Vector2) -> void:
	pass

## Golpeada dormindo: acorda o grupo todo (o pai escuta o sinal `health_changed`).
func _on_died() -> void:
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	velocity = Vector2.ZERO
