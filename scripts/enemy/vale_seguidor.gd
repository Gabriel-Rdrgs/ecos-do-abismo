extends EnemyBasic
class_name ValeSeguidor

## Seguidor (Vale dos Colossos): aprendiz do Veloz, nunca aprendeu a parar. Anuncia o chefe (inimigos_vale.md, seção 3).
## - Corrida (laranja, não se apara): agacha e raspa o pé `windup_time` s, corre reto até uma parede e bate: tonto por
##   `dizzy_time` s, levando o dobro de postura. Não cai em buraco: freia na beirada.
## - Quem estiver na frente é atropelado, até outro inimigo (`trample_damage`).
## Resposta: pular por cima, pogo nas costas, ou fazê-lo bater. PROVISÓRIO: corpo do Oco até as artes SG1 a SG8.

signal crashed

@export var charge_speed: float = 400.0
## Distância e diferença de altura para começar a correr (px).
@export var charge_range: float = 360.0
@export var charge_height: float = 72.0
## Tempo máximo correndo, se não achar parede (s).
@export var charge_time: float = 2.6
@export var dizzy_time: float = 1.5
@export var trample_damage: int = 80

var is_dizzy: bool = false
var _trampled: Array[Node] = []

func _ready() -> void:
	super._ready()
	attack_hitbox.collision_mask = 4 | 8 # o player e os outros inimigos

func _ai_process(delta: float) -> void:
	match ai_state:
		AiState.CHASE:
			_state_time += delta
			_hunt()
		AiState.ATTACK:
			_state_time += delta
			_charge()
		_:
			super._ai_process(delta)

func _hunt() -> void:
	if target == null:
		_set_ai_state(AiState.PATROL)
		return
	var gap := target.global_position - global_position
	set_facing(1 if gap.x > 0.0 else -1)
	if absf(gap.x) <= charge_range and absf(gap.y) <= charge_height and not _blocked_ahead():
		_start_windup()
	else:
		velocity.x = 0.0 if _blocked_ahead() else chase_speed * facing_direction

func _charge() -> void:
	velocity.x = charge_speed * facing_direction
	if wall_ray.is_colliding():
		_crash()
	elif not ledge_ray.is_colliding():
		velocity.x = 0.0
		_stop_charge(recover_time)

func _crash() -> void:
	is_dizzy = true
	velocity.x = -90.0 * facing_direction
	AudioManager.play(&"seguidor_bate", global_position)
	GameFeel.shake(4.0, 0.2)
	_stop_charge(dizzy_time)
	crashed.emit()

func _stop_charge(rest: float) -> void:
	attack_hitbox.set_deferred("monitoring", false)
	_set_ai_state(AiState.RECOVER)
	state_timer.start(rest)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.WINDUP:
			_trampled.clear()
			_set_ai_state(AiState.ATTACK)
			attack_hitbox.monitoring = true
			state_timer.start(charge_time)
		AiState.ATTACK:
			_stop_charge(recover_time)
		_:
			is_dizzy = false
			super._on_state_timer_timeout()

func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	var other := area.get_parent() as EnemyBase
	if other == null:
		strike(area, attack_damage, false)
	elif other != self and area is HurtBox and not _trampled.has(other):
		_trampled.append(other)
		(area as HurtBox).take_damage(trample_damage, global_position, float(trample_damage))

func _on_hit(parts: Dictionary, source_position: Vector2, posture_damage: float, heavy: bool) -> void:
	super._on_hit(parts, source_position, posture_damage * (2.0 if is_dizzy else 1.0), heavy)

## Correndo, um golpe não o desvia.
func _apply_knockback(source_position: Vector2) -> void:
	if ai_state != AiState.ATTACK:
		super._apply_knockback(source_position)

func _on_stunned() -> void:
	is_dizzy = false
	super._on_stunned()
