extends EnemyBase
class_name PantanoLibelula

## Libélula do Brejo (Pântano da Podridão): inseto grande, não foi aluno. Voa acima da água e do lodo.
## Comum da F2: mergulho 77 (peso 1,0). Aviso: as asas param 0,5 s, brilho laranja, som próprio.
## O mergulho não se apara: sair da linha. No ar, o golpe de cima (pogo) acerta.
## Primeiro encontro: uma só, no Charco (M2), à vista antes de chegar perto.
## Visual: PantanoLibelulaVisuals (folha `pantano_libelula.png`; sem ela, silhueta em código).

signal ai_state_changed(state: AiState)

enum AiState { HOVER, WINDUP, DIVE, RECOVER }

@export var hover_speed: float = 70.0
@export var hover_height: float = 78.0
@export var windup_time: float = 0.5
@export var dive_speed: float = 340.0
@export var dive_time: float = 0.7
@export var recover_time: float = 0.8
@export var aggro_range: float = 220.0
## Peso do mergulho: 1,0 de um comum (77 na F2).
const DIVE_WEIGHT := 1.0

@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var state_timer: Timer = $StateTimer
@onready var detection_area: Area2D = $DetectionArea

var ai_state: AiState = AiState.HOVER
var target: Player = null
var dive_dir: Vector2 = Vector2.RIGHT
var _home: Vector2 = Vector2.ZERO
var _hit_this_dive: bool = false

func _ready() -> void:
	super._ready()
	tier = DifficultyTiers.Tier.F2
	threat = DifficultyTiers.Threat.COMMON
	gravity = 0.0
	immune_to_hazards = true
	mercy_kind = &"mariposa"
	mercy_height = -28.0
	_home = global_position
	attack_hitbox.monitoring = false
	attack_hitbox.area_entered.connect(_on_dive_hit)
	_update_hitbox_side()
	detection_area.body_entered.connect(_on_seen)
	detection_area.body_exited.connect(_on_left)
	state_timer.timeout.connect(_on_state_timeout)
	if visual != null and visual.has_method("setup"):
		visual.call("setup", self)
	_set_state(AiState.HOVER, 0.0)

func _on_seen(body: Node2D) -> void:
	if body is Player:
		target = body as Player

func _on_left(body: Node2D) -> void:
	if body == target:
		target = null

func _ai_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return
	match ai_state:
		AiState.HOVER:
			_hover(delta)
			if target != null and global_position.distance_to(target.global_position) <= aggro_range:
				_start_windup()
		AiState.WINDUP:
			velocity = velocity.move_toward(Vector2.ZERO, 400.0 * delta)
		AiState.DIVE:
			velocity = dive_dir * dive_speed
		AiState.RECOVER:
			_hover(delta)

func _hover(_delta: float) -> void:
	var goal := _home
	if target != null:
		goal = target.global_position + Vector2(-facing_direction * 36.0, -hover_height)
		_face_target()
	var to_goal := goal - global_position
	velocity = to_goal.limit_length(hover_speed)
	if absf(to_goal.x) > 4.0:
		facing_direction = 1 if to_goal.x > 0.0 else -1
		_update_hitbox_side()

func _face_target() -> void:
	if target == null:
		return
	facing_direction = 1 if target.global_position.x >= global_position.x else -1
	_update_hitbox_side()

func _update_hitbox_side() -> void:
	attack_shape.position.x = absf(attack_shape.position.x) * float(facing_direction)

func _start_windup() -> void:
	if target == null:
		return
	_face_target()
	dive_dir = (target.global_position + Vector2(0.0, -8.0) - global_position).normalized()
	if dive_dir == Vector2.ZERO:
		dive_dir = Vector2(facing_direction, 0.4).normalized()
	_hit_this_dive = false
	AudioManager.play(&"pantano_libelula_aviso", global_position)
	_set_state(AiState.WINDUP, windup_time)

func _on_state_timeout() -> void:
	if is_dead or is_stunned:
		return
	match ai_state:
		AiState.WINDUP:
			attack_hitbox.monitoring = true
			AudioManager.play(&"pantano_libelula_mergulho", global_position)
			_set_state(AiState.DIVE, dive_time)
		AiState.DIVE:
			attack_hitbox.monitoring = false
			_set_state(AiState.RECOVER, recover_time)
		AiState.RECOVER:
			_set_state(AiState.HOVER, 0.0)

func _on_dive_hit(area: Area2D) -> void:
	if _hit_this_dive or ai_state != AiState.DIVE:
		return
	_hit_this_dive = true
	strike(area, CombatCalculator.enemy_damage(tier, threat, DIVE_WEIGHT), false)

func _set_state(next: AiState, duration: float) -> void:
	ai_state = next
	if duration > 0.0:
		state_timer.start(duration)
	else:
		state_timer.stop()
	ai_state_changed.emit(ai_state)

func _on_stunned() -> void:
	attack_hitbox.monitoring = false
	state_timer.stop()

func _on_stun_ended() -> void:
	if not is_dead:
		_set_state(AiState.RECOVER, recover_time)
