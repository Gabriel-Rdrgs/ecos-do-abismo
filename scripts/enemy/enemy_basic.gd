extends EnemyBase
class_name EnemyBasic

## Inimigo básico das Ruínas Cinzentas: o Oco Cinzento.
## IA: patrulha -> persegue ao ver o player -> ataque com aviso -> recuperação (janela de punição).
## As animações ficam em EnemyBasicVisuals (nó Visual), que escuta ai_state_changed.
##
## Nós extras: DetectionArea, AttackHitbox, WallRay, LedgeRay, StateTimer.

signal ai_state_changed(state: AiState)

enum AiState { PATROL, CHASE, WINDUP, ATTACK, RECOVER }

@export var patrol_speed: float = 40.0
## Até onde ele patrulha do lugar onde nasceu (px); 0 = até a parede ou a beirada. Use perto de uma Âncora.
@export var patrol_range: float = 0.0
@export var chase_speed: float = 110.0
## Distância horizontal até o player para começar o ataque.
@export var attack_range: float = 40.0
@export var windup_time: float = 0.45
@export var attack_active_time: float = 0.15
@export var recover_time: float = 0.6
@export var attack_damage: int = 49

@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var wall_ray: RayCast2D = $WallRay
@onready var ledge_ray: RayCast2D = $LedgeRay
@onready var state_timer: Timer = $StateTimer

var ai_state: AiState = AiState.PATROL
var target: Player = null

var _state_time: float = 0.0
var _home_x: float = 0.0
var _attack_shape_offset: Vector2
var _wall_ray_target: Vector2
var _ledge_ray_offset: Vector2

func _ready() -> void:
	super._ready()
	_attack_shape_offset = attack_shape.position
	_wall_ray_target = wall_ray.target_position
	_ledge_ray_offset = ledge_ray.position
	_home_x = global_position.x
	attack_hitbox.monitoring = false
	(visual as EnemyBasicVisuals).setup(self)

	detection_area.body_entered.connect(_on_detection_body_entered)
	detection_area.body_exited.connect(_on_detection_body_exited)
	attack_hitbox.area_entered.connect(_on_attack_hitbox_area_entered)
	state_timer.timeout.connect(_on_state_timer_timeout)
	_on_facing_changed()

## Andou patrol_range para longe de casa (voltando, segue andando).
func _patrol_ended() -> bool:
	var away := (global_position.x - _home_x) * facing_direction
	return patrol_range > 0.0 and away >= patrol_range

func _ai_process(delta: float) -> void:
	_state_time += delta
	match ai_state:
		AiState.PATROL:
			if target != null:
				_set_ai_state(AiState.CHASE)
				return
			if patrol_speed > 0.0 and (_blocked_ahead() or _patrol_ended()): # 0 = fica parado, esperando
				set_facing(-facing_direction)
			velocity.x = patrol_speed * facing_direction

		AiState.CHASE:
			if target == null:
				_set_ai_state(AiState.PATROL)
				return
			var dx := target.global_position.x - global_position.x
			set_facing(1 if dx > 0.0 else -1)
			if absf(dx) <= attack_range:
				_start_windup()
			elif _blocked_ahead():
				velocity.x = 0.0 # não se joga do precipício atrás do player
			else:
				velocity.x = chase_speed * facing_direction

		AiState.ATTACK:
			# Pequeno avanço no início do golpe (sem cair da borda)
			if _state_time < 0.08 and not _blocked_ahead():
				velocity.x = facing_direction * 95.0
			else:
				velocity.x = 0.0

		AiState.WINDUP, AiState.RECOVER:
			velocity.x = 0.0

## Parede à frente ou falta de chão à frente.
func _blocked_ahead() -> bool:
	return wall_ray.is_colliding() or not ledge_ray.is_colliding()

func _set_ai_state(state: AiState) -> void:
	if state == ai_state:
		return
	ai_state = state
	_state_time = 0.0
	ai_state_changed.emit(state)

func _start_windup() -> void:
	_set_ai_state(AiState.WINDUP)
	velocity.x = 0.0
	state_timer.start(windup_time)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.WINDUP:
			_set_ai_state(AiState.ATTACK)
			attack_hitbox.monitoring = true
			state_timer.start(attack_active_time)
		AiState.ATTACK:
			_set_ai_state(AiState.RECOVER)
			attack_hitbox.set_deferred("monitoring", false)
			state_timer.start(recover_time)
		AiState.RECOVER:
			_set_ai_state(AiState.CHASE if target != null else AiState.PATROL)

func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	strike(area, attack_damage) # pode ser aparado (parry)

func _on_detection_body_entered(body: Node2D) -> void:
	if body is Player:
		target = body as Player

func _on_detection_body_exited(body: Node2D) -> void:
	if body == target:
		target = null

## Apanhou pelas costas durante a patrulha: vira para quem bateu.
func _on_damaged(source_position: Vector2) -> void:
	if ai_state == AiState.PATROL and source_position != Vector2.INF:
		set_facing(1 if source_position.x > global_position.x else -1)

func _on_facing_changed() -> void:
	attack_shape.position = Vector2(_attack_shape_offset.x * facing_direction, _attack_shape_offset.y)
	wall_ray.target_position = Vector2(_wall_ray_target.x * facing_direction, _wall_ray_target.y)
	ledge_ray.position = Vector2(_ledge_ray_offset.x * facing_direction, _ledge_ray_offset.y)

## Postura quebrada: o golpe em andamento é cancelado e ele fica cambaleando (pose de recuperação).
func _on_stunned() -> void:
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	_set_ai_state(AiState.RECOVER)

func _on_stun_ended() -> void:
	_set_ai_state(AiState.CHASE if target != null else AiState.PATROL)

func _on_died() -> void:
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
