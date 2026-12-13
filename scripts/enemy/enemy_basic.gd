extends EnemyBase
class_name EnemyBasic

## Inimigo básico das Ruínas Cinzentas (visual provisório).
## IA: patrulha -> persegue ao ver o player -> ataque com aviso -> recuperação (janela de punição).
##
## Nós extras: DetectionArea, AttackHitbox, AttackVisual, WallRay, LedgeRay, StateTimer.

enum AiState { PATROL, CHASE, WINDUP, ATTACK, RECOVER }

@export var patrol_speed: float = 40.0
@export var chase_speed: float = 90.0
## Distância horizontal até o player para começar o ataque.
@export var attack_range: float = 44.0
@export var windup_time: float = 0.45
@export var attack_active_time: float = 0.15
@export var recover_time: float = 0.6
@export var attack_damage: int = 40
@export var windup_color: Color = Color(1.6, 0.8, 0.4, 1.0)

@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var attack_visual: Node2D = $Visual/AttackVisual
@onready var wall_ray: RayCast2D = $WallRay
@onready var ledge_ray: RayCast2D = $LedgeRay
@onready var state_timer: Timer = $StateTimer

var ai_state: AiState = AiState.PATROL
var target: Player = null

var _attack_shape_offset: Vector2
var _wall_ray_target: Vector2
var _ledge_ray_offset: Vector2

func _ready() -> void:
	super._ready()
	_attack_shape_offset = attack_shape.position
	_wall_ray_target = wall_ray.target_position
	_ledge_ray_offset = ledge_ray.position
	attack_hitbox.monitoring = false
	attack_visual.visible = false

	detection_area.body_entered.connect(_on_detection_body_entered)
	detection_area.body_exited.connect(_on_detection_body_exited)
	attack_hitbox.area_entered.connect(_on_attack_hitbox_area_entered)
	state_timer.timeout.connect(_on_state_timer_timeout)
	_on_facing_changed()

func _ai_process(_delta: float) -> void:
	match ai_state:
		AiState.PATROL:
			if target != null:
				ai_state = AiState.CHASE
				return
			if _blocked_ahead():
				set_facing(-facing_direction)
			velocity.x = patrol_speed * facing_direction

		AiState.CHASE:
			if target == null:
				ai_state = AiState.PATROL
				return
			var dx := target.global_position.x - global_position.x
			set_facing(1 if dx > 0.0 else -1)
			if absf(dx) <= attack_range:
				_start_windup()
			elif _blocked_ahead():
				velocity.x = 0.0 # não se joga do precipício atrás do player
			else:
				velocity.x = chase_speed * facing_direction

		AiState.WINDUP, AiState.ATTACK, AiState.RECOVER:
			velocity.x = 0.0

## Parede à frente ou falta de chão à frente.
func _blocked_ahead() -> bool:
	return wall_ray.is_colliding() or not ledge_ray.is_colliding()

func _start_windup() -> void:
	ai_state = AiState.WINDUP
	velocity.x = 0.0
	visual.modulate = windup_color # aviso: brilha laranja antes de bater
	state_timer.start(windup_time)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.WINDUP:
			ai_state = AiState.ATTACK
			visual.modulate = Color(1, 1, 1, 1)
			attack_visual.visible = true
			attack_hitbox.monitoring = true
			state_timer.start(attack_active_time)
		AiState.ATTACK:
			ai_state = AiState.RECOVER
			attack_visual.visible = false
			attack_hitbox.set_deferred("monitoring", false)
			state_timer.start(recover_time)
		AiState.RECOVER:
			ai_state = AiState.CHASE if target != null else AiState.PATROL

func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	if area is HurtBox:
		var damage := CombatCalculator.calculate_enemy_damage(attack_damage)
		(area as HurtBox).take_damage(damage, global_position)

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

func _on_died() -> void:
	state_timer.stop()
	attack_visual.visible = false
	attack_hitbox.set_deferred("monitoring", false)
