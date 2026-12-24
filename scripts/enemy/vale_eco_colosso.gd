extends EnemyBase
class_name ValeEcoColosso

## Eco de Colosso (Vale dos Colossos): só o tronco e um braço, de luz gasta, segurando um teto que não existe mais
## (inimigos_vale.md, seção 4). Não sai do lugar e NÃO ataca até levar um golpe: dá para passar por ele em paz.
## Provocado: ergue o punho `warn_time` s (laranja, não se apara), baixa o braço e solta um tremor rente ao chão, que se pula.
## Golpe leve não o interrompe; o pesado quebra a postura. Quem se afasta (`calm_distance`) é esquecido.
## Ao morrer, termina o gesto: solta o teto devagar.

signal state_changed(state: State)

enum State { GESTURE, WARN, FALL, REST, PAUSE }

const WAVE_SCENE: PackedScene = preload("res://scenes/projectiles/guardiao_wave.tscn")

@export var arm_damage: int = 133
@export var tremor_damage: int = 80
@export var warn_time: float = 0.9
@export var fall_time: float = 0.2
## O braço fica no chão: a hora de bater.
@export var rest_time: float = 1.0
@export var pause_time: float = 0.8
@export var attack_range: float = 230.0
@export var calm_distance: float = 420.0
@export var tremor_speed: float = 270.0
@export var tremor_range: float = 330.0

@onready var arm_hitbox: Area2D = $AttackHitbox
@onready var arm_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var state_timer: Timer = $StateTimer

var state: State = State.GESTURE
var awake: bool = false
var _arm_x: float = 0.0

func _ready() -> void:
	super._ready()
	_arm_x = arm_shape.position.x
	arm_hitbox.monitoring = false
	arm_hitbox.area_entered.connect(_on_arm_hit)
	state_timer.timeout.connect(_on_state_timer_timeout)
	(visual as ValeEcoColossoVisuals).setup(self)

func _set_state(next: State, time: float = 0.0) -> void:
	state = next
	if time > 0.0:
		state_timer.start(time)
	state_changed.emit(next)

func _ai_process(_delta: float) -> void:
	velocity.x = 0.0
	if not awake or state != State.GESTURE:
		return
	var player := GameManager.current_player()
	if player == null or player.is_dead or _distance_to(player) > calm_distance:
		awake = false
	elif _distance_to(player) <= attack_range:
		set_facing(1 if player.global_position.x > global_position.x else -1)
		_set_state(State.WARN, warn_time)

func _distance_to(player: Player) -> float:
	return absf(player.global_position.x - global_position.x)

func _on_state_timer_timeout() -> void:
	match state:
		State.WARN:
			_set_state(State.FALL, fall_time)
			arm_hitbox.monitoring = true
		State.FALL:
			arm_hitbox.set_deferred("monitoring", false)
			_tremor()
			_set_state(State.REST, rest_time)
		State.REST:
			_set_state(State.PAUSE, pause_time)
		State.PAUSE:
			_set_state(State.GESTURE)

func _on_arm_hit(area: Area2D) -> void:
	strike(area, arm_damage, false)

## O punho bateu: a onda corre pelo chão, para a frente.
func _tremor() -> void:
	var wave := WAVE_SCENE.instantiate() as GuardiaoWave
	wave.direction = facing_direction
	wave.damage = tremor_damage
	wave.speed = tremor_speed
	wave.max_range = tremor_range
	wave.position = position + Vector2(74.0 * facing_direction, 2.0)
	get_parent().add_child(wave)
	AudioManager.play(&"eco_colosso_braco", wave.global_position)
	GameFeel.shake(7.0, 0.3)

func _on_facing_changed() -> void:
	arm_shape.position.x = _arm_x * facing_direction

func _on_damaged(_source_position: Vector2) -> void:
	awake = true

## Grande demais para ser empurrado.
func _apply_knockback(_source_position: Vector2) -> void:
	pass

func _stop() -> void:
	state_timer.stop()
	arm_hitbox.set_deferred("monitoring", false)
	state = State.GESTURE

func _on_stunned() -> void:
	awake = true
	_stop()

func _on_stun_ended() -> void:
	_set_state(State.PAUSE, pause_time)

func _on_died() -> void:
	_stop()
