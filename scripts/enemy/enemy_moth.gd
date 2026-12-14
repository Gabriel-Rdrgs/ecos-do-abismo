extends EnemyBase
class_name EnemyMoth

## Mariposa de Cinza: inimigo voador das Ruínas Cinzentas (layout v2).
## IA:
## - HOVER: flutua em onda perto de casa (onde nasceu).
## - Vê o player (dentro da DetectionArea e sem parede no meio) → WINDUP: **recua** um pouco,
##   de costas para ele (é o aviso; não muda de cor).
## - DIVE: mergulha em **linha reta** na direção em que o player estava no fim do aviso.
##   Só machuca durante o mergulho. Para ao bater em parede/chão ou ao levar um golpe.
## - RECOVER: fica parada um instante (janela para bater nela).
## - RETURN: sobe de volta para casa e espera `attack_cooldown` antes de atacar de novo.
## Não tem gravidade; ao morrer, cai.
## As animações ficam em EnemyMothVisuals (nó Visual), que escuta ai_state_changed.
##
## Nós extras: DetectionArea, AttackHitbox, SightRay, StateTimer, CooldownTimer.

signal ai_state_changed(state: AiState)

enum AiState { HOVER, WINDUP, DIVE, RECOVER, RETURN }

## Onda do voo parado: altura (px) e duração de uma volta (s).
@export var hover_amplitude: float = 10.0
@export var hover_period: float = 1.6
## Passeio para os lados enquanto flutua (px a partir de casa) e velocidade.
@export var hover_drift: float = 40.0
@export var hover_speed: float = 30.0
@export var windup_time: float = 0.55
## Velocidade do recuo durante o aviso.
@export var recoil_speed: float = 55.0
@export var dive_speed: float = 340.0
## Duração máxima do mergulho (com 340 px/s, 0,75 s ≈ 255 px ≈ 8 tiles).
@export var dive_time: float = 0.75
@export var recover_time: float = 0.5
@export var return_speed: float = 110.0
@export var attack_cooldown: float = 0.9
@export var attack_damage: int = 30
## Gravidade da queda ao morrer.
@export var death_gravity: float = 700.0

@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var sight_ray: RayCast2D = $SightRay
@onready var state_timer: Timer = $StateTimer
@onready var cooldown_timer: Timer = $CooldownTimer

var ai_state: AiState = AiState.HOVER
var target: Player = null
## Direção do mergulho (fixada no fim do aviso).
var dive_direction: Vector2 = Vector2.DOWN

var _home: Vector2
var _hover_time: float = 0.0
var _drift_direction: int = 1

func _ready() -> void:
	gravity = 0.0
	super._ready()
	_home = global_position
	_hover_time = randf() * hover_period # várias mariposas não batem asas juntas
	attack_hitbox.monitoring = false
	(visual as EnemyMothVisuals).setup(self)

	detection_area.body_entered.connect(_on_detection_body_entered)
	detection_area.body_exited.connect(_on_detection_body_exited)
	attack_hitbox.area_entered.connect(_on_attack_hitbox_area_entered)
	state_timer.timeout.connect(_on_state_timer_timeout)
	cooldown_timer.wait_time = attack_cooldown

func _ai_process(delta: float) -> void:
	match ai_state:
		AiState.HOVER:
			_hover(delta)
			if _can_see_target() and cooldown_timer.is_stopped():
				_start_windup()

		AiState.WINDUP:
			if target != null:
				var away := (global_position - target.global_position).normalized()
				velocity = away * recoil_speed
				set_facing(1 if target.global_position.x > global_position.x else -1)
			else:
				velocity = Vector2.ZERO

		AiState.DIVE:
			# bateu em algo no passo anterior: o mergulho acaba
			if get_slide_collision_count() > 0:
				_start_recover()
				return
			velocity = dive_direction * dive_speed

		AiState.RECOVER:
			velocity = velocity.move_toward(Vector2.ZERO, 900.0 * delta)

		AiState.RETURN:
			var to_home := _home - global_position
			if to_home.length() < 6.0:
				_set_ai_state(AiState.HOVER)
				cooldown_timer.start()
				return
			velocity = to_home.normalized() * return_speed
			set_facing(1 if to_home.x > 0.0 else -1)

## Onda vertical (seno) + passeio lento de um lado para o outro em volta de casa.
func _hover(delta: float) -> void:
	_hover_time += delta
	var wave := sin(_hover_time * TAU / hover_period) * hover_amplitude
	if global_position.x > _home.x + hover_drift:
		_drift_direction = -1
	elif global_position.x < _home.x - hover_drift:
		_drift_direction = 1
	var target_y := _home.y + wave
	velocity = Vector2(_drift_direction * hover_speed, (target_y - global_position.y) * 6.0)
	if target != null:
		set_facing(1 if target.global_position.x > global_position.x else -1)
	else:
		set_facing(_drift_direction)

## Vê o player: ele está na área de detecção e não há parede no meio.
func _can_see_target() -> bool:
	if target == null or target.is_dead:
		return false
	sight_ray.target_position = target.global_position - global_position
	sight_ray.force_raycast_update()
	return not sight_ray.is_colliding()

func _set_ai_state(state: AiState) -> void:
	if state == ai_state:
		return
	ai_state = state
	ai_state_changed.emit(state)

func _start_windup() -> void:
	_set_ai_state(AiState.WINDUP)
	state_timer.start(windup_time)

func _start_dive() -> void:
	if target == null or target.is_dead:
		_start_return()
		return
	# mira no meio do corpo do player, onde ele está AGORA (não persegue depois)
	dive_direction = (target.global_position - global_position).normalized()
	set_facing(1 if dive_direction.x > 0.0 else -1)
	_set_ai_state(AiState.DIVE)
	attack_hitbox.monitoring = true
	state_timer.start(dive_time)

func _start_recover() -> void:
	attack_hitbox.set_deferred("monitoring", false)
	_set_ai_state(AiState.RECOVER)
	state_timer.start(recover_time)

func _start_return() -> void:
	_set_ai_state(AiState.RETURN)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.WINDUP:
			_start_dive()
		AiState.DIVE:
			_start_recover()
		AiState.RECOVER:
			_start_return()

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

## Voadora: o empurrão do golpe vale nos dois eixos (de baixo para cima no pogo, por exemplo).
func _apply_knockback(source_position: Vector2) -> void:
	if source_position == Vector2.INF:
		return
	var away := (global_position - source_position).normalized()
	velocity = away * knockback_speed
	is_knocked_back = true
	knockback_timer.start()

## Levou um golpe no aviso ou no mergulho: o ataque é cancelado (recompensa quem acerta antes).
func _on_damaged(_source_position: Vector2) -> void:
	if ai_state == AiState.WINDUP or ai_state == AiState.DIVE:
		state_timer.stop()
		_start_recover()

## O empurrão termina: freia no ar (a base só freia o eixo x).
func _on_knockback_timeout() -> void:
	super._on_knockback_timeout()
	velocity.y = 0.0

func _on_died() -> void:
	state_timer.stop()
	cooldown_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	gravity = death_gravity # cai até o chão (a máscara já é o Mundo)
