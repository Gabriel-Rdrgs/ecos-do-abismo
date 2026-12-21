extends EnemyBase
class_name VilaLanterneiro

## Lanterneiro Oco (Vila Cerrada): um Partido que ainda carrega a lanterna da vigília. O de longe.
## (docs/01_game_design/inimigos_vila.md, seção 2)
##   - Arremessa o frasco de óleo (VilaFrasco, laranja: não se apara) em arco quando o player está a
##     throw_min..throw_max px; aviso de `throw_windup` s (a lanterna brilha mais). Onde cai, fogo (VilaFogo).
##   - Foge andando de costas se o player chega a menos de `flee_distance`. Encurralado (parede ou buraco
##     atrás), dá um golpe fraco com a lanterna (aparável; o parry só tira um pouco de postura).
##   - Longe demais (> keep_max), chega um pouco mais perto. Prefere ficar a 5–8 tiles.
## Resposta: dash para fechar a distância entre um frasco e outro; golpe para baixo por cima do fogo.
## Visual (VilaLanterneiroVisuals) só escuta ai_state_changed.
## Nós: Visual, CollisionShape2D, HurtBox, DetectionArea, AttackHitbox, timers, Posture, PostureBar.

signal ai_state_changed(state: AiState)

enum AiState { IDLE, WALK, THROW_WINDUP, THROW_RECOVER, SWING_WINDUP, SWING, RECOVER }

const FLASK_SCENE: PackedScene = preload("res://scenes/projectiles/vila_frasco.tscn")
const FLASK_GRAVITY := 900.0
## De onde o frasco sai (em relação ao pé, virado para a direita).
const HAND := Vector2(12, -40)

@export var walk_speed: float = 35.0
@export var flee_speed: float = 55.0
## Distâncias horizontais (px). 32 px = 1 tile.
@export var flee_distance: float = 128.0
@export var melee_range: float = 56.0
@export var throw_min: float = 128.0
@export var throw_max: float = 288.0
@export var keep_max: float = 256.0
@export var throw_windup: float = 0.6
@export var throw_recover: float = 0.5
@export var throw_cooldown: float = 1.8
@export var swing_windup: float = 0.45
@export var swing_active: float = 0.15
@export var swing_recover: float = 0.7
@export var swing_damage: int = 77
## Dano do frasco (laranja, não se apara): 80% do golpe, como ataque de longe.
@export var flask_damage: int = 61

@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var state_timer: Timer = $StateTimer
@onready var cooldown_timer: Timer = $ThrowCooldown

var ai_state: AiState = AiState.IDLE
var target: Player = null
var _attack_shape_offset: Vector2

func _ready() -> void:
	super._ready()
	state_sounds = { AiState.SWING: &"lanterneiro_swing" }
	_attack_shape_offset = attack_shape.position
	attack_hitbox.monitoring = false
	detection_area.body_entered.connect(_on_detection_body_entered)
	detection_area.body_exited.connect(_on_detection_body_exited)
	attack_hitbox.area_entered.connect(_on_attack_hitbox_area_entered)
	state_timer.timeout.connect(_on_state_timer_timeout)
	(visual as VilaLanterneiroVisuals).setup(self)
	_on_facing_changed()

func _ai_process(_delta: float) -> void:
	if ai_state != AiState.IDLE and ai_state != AiState.WALK:
		velocity.x = 0.0
		return
	if target == null:
		velocity.x = 0.0
		_set_ai_state(AiState.IDLE)
		return
	var dx := target.global_position.x - global_position.x
	var dist := absf(dx)
	set_facing(1 if dx > 0.0 else -1)
	if dist < flee_distance:
		var away := -facing_direction
		if dist <= melee_range or blocked(away):
			_start(AiState.SWING_WINDUP, swing_windup)
		else:
			velocity.x = flee_speed * away # recua de costas, olhando o player
			_set_ai_state(AiState.WALK)
	elif dist <= throw_max and dist >= throw_min and cooldown_timer.is_stopped():
		_start(AiState.THROW_WINDUP, throw_windup)
		AudioManager.play(&"vila_lanterna_aviso", global_position)
	elif dist > keep_max and not blocked(facing_direction):
		velocity.x = walk_speed * facing_direction
		_set_ai_state(AiState.WALK)
	else:
		velocity.x = 0.0
		_set_ai_state(AiState.IDLE)

## Parede ou buraco logo ao lado `dir` (-1 esquerda, 1 direita).
func blocked(dir: int) -> bool:
	var space := get_world_2d().direct_space_state
	var wall := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -10), global_position + Vector2(dir * 22, -10), 16)
	if not space.intersect_ray(wall).is_empty():
		return true
	var foot := global_position + Vector2(dir * 18, 0)
	var ledge := PhysicsRayQueryParameters2D.create(foot, foot + Vector2(0, 44), 16)
	return space.intersect_ray(ledge).is_empty()

func _start(state: AiState, time: float) -> void:
	velocity.x = 0.0
	_set_ai_state(state)
	state_timer.start(time)

func _set_ai_state(state: AiState) -> void:
	if state == ai_state:
		return
	ai_state = state
	ai_state_changed.emit(state)
	play_state_sound(state)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.THROW_WINDUP:
			throw_flask()
			_start(AiState.THROW_RECOVER, throw_recover)
		AiState.SWING_WINDUP:
			_set_ai_state(AiState.SWING)
			attack_hitbox.monitoring = true
			state_timer.start(swing_active)
		AiState.SWING:
			attack_hitbox.set_deferred("monitoring", false)
			_start(AiState.RECOVER, swing_recover)
		AiState.THROW_RECOVER, AiState.RECOVER:
			_set_ai_state(AiState.IDLE)

## Joga o frasco em arco no pé do player (ou, sem player, para a frente). Devolve o frasco (para o teste).
func throw_flask() -> VilaFrasco:
	cooldown_timer.start(throw_cooldown)
	var from := global_position + Vector2(HAND.x * facing_direction, HAND.y)
	var aim := from + Vector2(facing_direction * 200.0, 60.0)
	if target != null:
		aim = target.global_position + Vector2(0, 20)
	var flight := clampf(absf(aim.x - from.x) / 300.0, 0.55, 1.1)
	var flask := FLASK_SCENE.instantiate() as VilaFrasco
	flask.damage = flask_damage
	flask.fall_gravity = FLASK_GRAVITY
	flask.velocity = VilaFrasco.launch_velocity(from, aim, flight, FLASK_GRAVITY)
	flask.global_position = from
	get_parent().add_child(flask)
	AudioManager.play(&"vila_arremesso", global_position)
	return flask

func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	strike(area, swing_damage) # pode ser aparado

func _on_detection_body_entered(body: Node2D) -> void:
	if body is Player:
		target = body as Player

func _on_detection_body_exited(body: Node2D) -> void:
	if body == target:
		target = null

func _on_damaged(source_position: Vector2) -> void:
	if ai_state == AiState.IDLE and source_position != Vector2.INF:
		set_facing(1 if source_position.x > global_position.x else -1)

func _on_facing_changed() -> void:
	attack_shape.position = Vector2(_attack_shape_offset.x * facing_direction, _attack_shape_offset.y)

func _cancel() -> void:
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)

func _on_parried() -> void:
	_cancel()
	_start(AiState.RECOVER, swing_recover)

func _on_stunned() -> void:
	_cancel()
	_set_ai_state(AiState.RECOVER)

func _on_stun_ended() -> void:
	_set_ai_state(AiState.IDLE)

func _on_died() -> void:
	_cancel()
	cooldown_timer.stop()
