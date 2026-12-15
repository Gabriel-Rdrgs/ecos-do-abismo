extends CharacterBody2D
class_name EnemyBase

## Base de todo inimigo: HP, gravidade, dano recebido pela HurtBox, knockback,
## flash, faísca de acerto e morte. A IA fica nas classes filhas (_ai_process).
##
## Nós esperados na cena: Visual (Node2D), HurtBox, HitFlashTimer, KnockbackTimer, DeathTimer.

signal died
signal health_changed(current: int, maximum: int)

const HIT_VFX: PackedScene = preload("res://scenes/vfx/vfx_hit.tscn")

@export var max_hp: int = 90
@export var gravity: float = 980.0
@export var knockback_speed: float = 140.0
## Eco que o player ganha ao matar este inimigo.
@export var eco_reward: int = 0
## Sem animação de morte: fica semitransparente até sumir. Com animação, desligue.
@export var fade_on_death: bool = true
## Som da morte (id do AudioManager): cada inimigo pode ter o seu.
@export var death_sound: StringName = &"enemy_death"
## Abismo e espinhos matam na hora (decisão de 15/12). O chefe liga isto: a arena é dele.
@export var immune_to_hazards: bool = false

@onready var visual: Node2D = $Visual
@onready var hurt_box: HurtBox = $HurtBox
@onready var hit_flash_timer: Timer = $HitFlashTimer
@onready var knockback_timer: Timer = $KnockbackTimer
@onready var death_timer: Timer = $DeathTimer

var current_hp: int
var facing_direction: int = 1
var is_dead: bool = false
var is_knocked_back: bool = false

func _ready() -> void:
	current_hp = max_hp
	hurt_box.hurt.connect(_on_hurt)
	hit_flash_timer.timeout.connect(_on_hit_flash_timeout)
	knockback_timer.timeout.connect(_on_knockback_timeout)
	death_timer.timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	if is_dead:
		velocity.x = 0.0
	elif is_knocked_back:
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
	else:
		_ai_process(delta)

	move_and_slide()

## Sobrescreva nas classes filhas: decide velocity.x e ataques.
func _ai_process(_delta: float) -> void:
	velocity.x = 0.0

## Chamado quando leva dano e continua vivo. Filhas podem reagir (ex.: virar para o player).
func _on_damaged(_source_position: Vector2) -> void:
	pass

func set_facing(direction: int) -> void:
	if direction == 0 or direction == facing_direction:
		return
	facing_direction = direction
	visual.scale.x = facing_direction
	_on_facing_changed()

## Sobrescreva para espelhar hitboxes/raycasts.
func _on_facing_changed() -> void:
	pass

func _on_hurt(amount: int, source_position: Vector2) -> void:
	if is_dead:
		return

	current_hp = maxi(current_hp - amount, 0)
	health_changed.emit(current_hp, max_hp)
	_flash()
	_spawn_hit_vfx()

	if current_hp <= 0:
		_die()
		return

	_apply_knockback(source_position)
	_on_damaged(source_position)

func _apply_knockback(source_position: Vector2) -> void:
	if source_position == Vector2.INF:
		return
	var direction := 1 if global_position.x >= source_position.x else -1
	velocity.x = knockback_speed * direction
	is_knocked_back = true
	knockback_timer.start()

func _on_knockback_timeout() -> void:
	is_knocked_back = false

func _flash() -> void:
	visual.modulate = Color(2.0, 2.0, 2.0, 1.0)
	hit_flash_timer.start()

func _on_hit_flash_timeout() -> void:
	visual.modulate = Color(1, 1, 1, visual.modulate.a)

func _spawn_hit_vfx() -> void:
	var vfx := HIT_VFX.instantiate() as Node2D
	vfx.global_position = hurt_box.global_position + Vector2(randf_range(-8, 8), randf_range(-10, 6))
	get_parent().add_child.call_deferred(vfx)

## Morre: para de receber dano e se apaga quando o DeathTimer acaba.
func _die() -> void:
	is_dead = true
	hurt_box.set_deferred("monitorable", false)
	if fade_on_death:
		visual.modulate = Color(1, 1, 1, 0.4)
	_on_died()
	died.emit()
	AudioManager.play(death_sound, global_position)
	GameFeel.hitstop(0.08) # o golpe final pesa um pouco mais
	GameFeel.shake(4.0, 0.18)
	GameManager.on_enemy_killed(self)
	death_timer.start()

## Chamado pelo abismo (KillZone) e pelos espinhos quando a HurtBox encosta neles: morte na hora.
## O player ainda ganha o eco (empurrar o inimigo para o buraco também é uma vitória).
func die_by_hazard() -> void:
	if is_dead or immune_to_hazards:
		return
	current_hp = 0
	health_changed.emit(current_hp, max_hp)
	_flash()
	_die()

## Sobrescreva para desligar ataques etc.
func _on_died() -> void:
	pass
