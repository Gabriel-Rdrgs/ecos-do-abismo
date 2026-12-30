extends EnemyBase
class_name CavernasGolem

## Golem de Cristal (Cavernas de Cristal): "lento que bate rápido". Resposta: distância.
## - Anda e persegue devagar; para virar leva `turn_time` s (pelas costas ele demora a reagir).
## - Jogador nos `attack_range` px da frente: aviso curtíssimo (`windup_time`) e a maça desce (teal:
##   aparável, mas o parry só tira 1/4 da postura). A maça afunda: fica PRESO `stuck_time` s.
## - Armadura: golpe não empurra nem interrompe (sem knockback).
## - Golpe pesado na recuperação (PRESO) ou pelas costas: o dobro de postura.
## - Pogo: depois de `pogo_limit` quiques seguidos nele, sacode os cristais das costas (aviso
##   `shake_windup` s, `shake_damage`, área em cima dele).
## Números: docs/01_game_design/inimigos_cavernas.md (seção 1). Visual: CavernasGolemVisuals.
##
## Nós extras: DetectionArea, AttackHitbox, ShakeHitbox, WallRay, LedgeRay, StateTimer.

signal ai_state_changed(state: AiState)

enum AiState { PATROL, CHASE, TURN, WINDUP, SLAM, STUCK, SHAKE_WINDUP, SHAKE }

@export var patrol_speed: float = 30.0
@export var chase_speed: float = 55.0
@export var turn_time: float = 0.8
@export var attack_range: float = 60.0
@export var windup_time: float = 0.12
@export var slam_active_time: float = 0.1
@export var stuck_time: float = 1.4
@export var attack_damage: int = 92
@export var pogo_limit: int = 2
@export var shake_windup: float = 0.4
@export var shake_active_time: float = 0.12
@export var shake_damage: int = 55
## Abaixo disto (px acima dos pés) o golpe conta como vindo de cima (pogo).
@export var pogo_height: float = 28.0

const SHARD_SCRIPT := preload("res://scripts/projectiles/golem_crystal_shard.gd")

@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var shake_hitbox: Area2D = $ShakeHitbox
@onready var wall_ray: RayCast2D = $WallRay
@onready var ledge_ray: RayCast2D = $LedgeRay
@onready var state_timer: Timer = $StateTimer

var ai_state: AiState = AiState.PATROL
var target: Player = null
## Som da maça no chão (o Golem Espelhado troca).
var slam_sound: StringName = &"golem_slam"
var _pogo_count: int = 0
var _attack_offset: Vector2
var _wall_target: Vector2
var _ledge_offset: Vector2

func _ready() -> void:
	super._ready()
	state_sounds = { AiState.WINDUP: &"golem_windup", AiState.SHAKE_WINDUP: &"golem_windup", AiState.SHAKE: &"golem_shake" }
	_attack_offset = attack_shape.position
	_wall_target = wall_ray.target_position
	_ledge_offset = ledge_ray.position
	attack_hitbox.monitoring = false
	shake_hitbox.monitoring = false
	detection_area.body_entered.connect(func(b: Node2D) -> void: if b is Player: target = b as Player)
	detection_area.body_exited.connect(func(b: Node2D) -> void: if b == target: target = null)
	attack_hitbox.area_entered.connect(func(a: Area2D) -> void: strike(a, attack_damage))
	shake_hitbox.area_entered.connect(func(a: Area2D) -> void: strike(a, shake_damage, false))
	state_timer.timeout.connect(_on_state_timer_timeout)
	if visual.has_method("setup"):
		visual.call("setup", self)
	_on_facing_changed()

func _ai_process(_delta: float) -> void:
	match ai_state:
		AiState.PATROL:
			if target != null:
				_set_state(AiState.CHASE)
			elif _blocked_ahead():
				_start_turn()
			else:
				velocity.x = patrol_speed * facing_direction
		AiState.CHASE:
			if target == null:
				_set_state(AiState.PATROL)
				return
			var to := target.global_position - global_position
			var side := 1 if to.x > 0.0 else -1
			if side != facing_direction and absf(to.x) > 6.0:
				_start_turn()
			elif absf(to.x) <= attack_range and absf(to.y) < 70.0:
				_start(AiState.WINDUP, windup_time)
			elif _blocked_ahead():
				velocity.x = 0.0
			else:
				velocity.x = chase_speed * facing_direction
		_:
			velocity.x = 0.0

func _blocked_ahead() -> bool:
	return wall_ray.is_colliding() or not ledge_ray.is_colliding()

func _set_state(state: AiState) -> void:
	if state == ai_state:
		return
	ai_state = state
	ai_state_changed.emit(state)
	play_state_sound(state)

func _start(state: AiState, time: float) -> void:
	velocity.x = 0.0
	_set_state(state)
	state_timer.start(time)

func _start_turn() -> void:
	_start(AiState.TURN, turn_time)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.TURN:
			if target != null:
				set_facing(1 if target.global_position.x > global_position.x else -1)
			else:
				set_facing(-facing_direction)
			_set_state(AiState.CHASE if target != null else AiState.PATROL)
		AiState.WINDUP:
			attack_hitbox.monitoring = true
			_start(AiState.SLAM, slam_active_time)
			GameFeel.shake(3.0, 0.15)
			AudioManager.play(slam_sound, global_position)
		AiState.SLAM:
			attack_hitbox.set_deferred("monitoring", false)
			_start(AiState.STUCK, stuck_time)
		AiState.SHAKE_WINDUP:
			shake_hitbox.monitoring = true
			_fire_upward_shards()
			_start(AiState.SHAKE, shake_active_time)
		AiState.SHAKE:
			shake_hitbox.set_deferred("monitoring", false)
			_pogo_count = 0
			_set_state(AiState.CHASE if target != null else AiState.PATROL)
		AiState.STUCK:
			_set_state(AiState.CHASE if target != null else AiState.PATROL)

## Dispara 3 estilhaços de cristal em leque para cima (anti-pogo real: impede pogo infinito nas costas).
func _fire_upward_shards() -> void:
	var parent := get_parent()
	if parent == null:
		return
	for deg: float in [-120.0, -90.0, -60.0]:
		var shard := Area2D.new()
		shard.set_script(SHARD_SCRIPT)
		shard.set("damage", shake_damage)
		shard.set("direction", Vector2.RIGHT.rotated(deg_to_rad(deg)))
		shard.global_position = global_position + Vector2(0, -48.0)
		parent.add_child(shard)

## Golpe pesado pelas costas ou com a maça presa: o dobro de postura. Conta os quiques (pogo).
func _on_hit(parts: Dictionary, source_position: Vector2, posture_damage: float, heavy: bool) -> void:
	if is_dead or _ignores_hits():
		return
	var from_above := source_position != Vector2.INF and source_position.y < global_position.y - pogo_height
	if heavy and source_position != Vector2.INF and not from_above:
		var behind := signf(source_position.x - global_position.x) != float(facing_direction)
		if behind or ai_state == AiState.STUCK:
			posture_damage *= 2.0
	super._on_hit(parts, source_position, posture_damage, heavy)
	if is_dead:
		return
	_pogo_count = _pogo_count + 1 if from_above else 0
	if _pogo_count >= pogo_limit and not is_stunned and ai_state in [AiState.PATROL, AiState.CHASE, AiState.TURN, AiState.STUCK]:
		_start(AiState.SHAKE_WINDUP, shake_windup)

## Armadura: não é empurrado.
func _apply_knockback(_source_position: Vector2) -> void:
	pass

func _on_facing_changed() -> void:
	attack_shape.position = Vector2(_attack_offset.x * facing_direction, _attack_offset.y)
	wall_ray.target_position = Vector2(_wall_target.x * facing_direction, _wall_target.y)
	ledge_ray.position = Vector2(_ledge_offset.x * facing_direction, _ledge_offset.y)

func _on_stunned() -> void:
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	shake_hitbox.set_deferred("monitoring", false)
	_set_state(AiState.STUCK)

func _on_stun_ended() -> void:
	_set_state(AiState.CHASE if target != null else AiState.PATROL)

func _on_died() -> void:
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	shake_hitbox.set_deferred("monitoring", false)
