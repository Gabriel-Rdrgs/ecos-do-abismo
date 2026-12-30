extends EnemyBase
class_name CavernasReflexo

## Reflexo de cristal do Eco-Vagante, solto pelo Cristal Vivo (o duelo da luta).
## Anda até o jogador e faz o combo da espada: dois golpes rápidos e o terceiro SEGURADO (de
## `hold_min` a `hold_max` s). Tudo teal (aparável). Parry no terceiro golpe: o reflexo ESTILHAÇA
## (sinal shattered_by_parry: o chefe abre o núcleo). Parry nos outros: só o tranco. Golpes normais
## também o quebram (mas aí o núcleo não abre).
## Nós extras: AttackHitbox, StateTimer.

signal ai_state_changed(state: AiState)
signal shattered_by_parry

enum AiState { APPEAR, WALK, WINDUP, CUT, RECOVER }

@export var walk_speed: float = 165.0
@export var attack_range: float = 44.0
@export var windups: Array[float] = [0.35, 0.22]
@export var hold_min: float = 0.4
@export var hold_max: float = 1.0
@export var cut_active_time: float = 0.1
@export var recover_time: float = 0.8
@export var damage: int = 77
@export var appear_time: float = 0.45

@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var state_timer: Timer = $StateTimer

var ai_state: AiState = AiState.APPEAR
## Golpe atual do combo (0, 1, 2 = o segurado).
var hit_index: int = 0
var rng := RandomNumberGenerator.new()
## Segurado deste reflexo (o chefe põe tempos diferentes nos dois da fase 2).
var hold_time: float = -1.0
var _attack_offset: Vector2

func _ready() -> void:
	super._ready()
	state_sounds = { AiState.APPEAR: &"reflexo_appear", AiState.CUT: &"reflexo_cut" }
	rng.randomize()
	_attack_offset = attack_shape.position
	attack_hitbox.monitoring = false
	attack_hitbox.area_entered.connect(func(a: Area2D) -> void: strike(a, damage))
	state_timer.timeout.connect(_on_state_timer_timeout)
	# O reflexo é feito do mesmo cristal dos pilares: atravessa pilares sem travar (acaba com o cheese).
	for pillar: Node in get_tree().get_nodes_in_group(CavernasCrystalPillar.GROUP):
		if pillar is PhysicsBody2D:
			add_collision_exception_with(pillar)
	if visual.has_method("setup"):
		visual.call("setup", self)
	_start(AiState.APPEAR, appear_time)

func _ai_process(_delta: float) -> void:
	var p := GameManager.current_player()
	if ai_state != AiState.WALK or p == null:
		velocity.x = 0.0
		return
	var dx := p.global_position.x - global_position.x
	set_facing(1 if dx > 0.0 else -1)
	if absf(dx) <= attack_range:
		hit_index = 0
		_start(AiState.WINDUP, windups[0])
	else:
		velocity.x = walk_speed * facing_direction

func is_holding() -> bool:
	return ai_state == AiState.WINDUP and hit_index == 2

func _set_state(s: AiState) -> void:
	ai_state = s
	ai_state_changed.emit(s)
	play_state_sound(s)

func _start(s: AiState, time: float) -> void:
	velocity.x = 0.0
	_set_state(s)
	state_timer.start(time)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.APPEAR, AiState.RECOVER:
			_set_state(AiState.WALK)
		AiState.WINDUP:
			attack_hitbox.monitoring = true
			_start(AiState.CUT, cut_active_time)
		AiState.CUT:
			attack_hitbox.set_deferred("monitoring", false)
			hit_index += 1
			if hit_index < windups.size():
				_start(AiState.WINDUP, windups[hit_index])
			elif hit_index == windups.size():
				var hold := hold_time if hold_time > 0.0 else rng.randf_range(hold_min, hold_max)
				_start(AiState.WINDUP, hold)
			else:
				_start(AiState.RECOVER, recover_time)

## Parry no golpe segurado (o último): estilhaça.
func receive_parry() -> void:
	if is_dead:
		return
	parried.emit()
	if ai_state == AiState.CUT and hit_index == windups.size():
		attack_hitbox.set_deferred("monitoring", false)
		state_timer.stop()
		shattered_by_parry.emit()
		eco_reward = 0
		_on_hurt(current_hp, Vector2.INF)

func _apply_knockback(_source_position: Vector2) -> void:
	pass

func _on_facing_changed() -> void:
	attack_shape.position = Vector2(_attack_offset.x * facing_direction, _attack_offset.y)

func _on_died() -> void:
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	AudioManager.play(&"reflexo_shatter", global_position)
