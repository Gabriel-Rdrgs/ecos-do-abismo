extends EnemyBase
class_name CassiaBoss

## Cássia, a Que Voltou Antes — Duelo-teste nas Cavernas de Cristal (npcs_interativos.md §1.1).
## Rival ágil estilo duelista (o parry brilha aqui!):
## - THRUST (teal, aparável, 77 dano): aviso 0,40 s -> estocada veloz 460 px/s.
## - SLASH (teal, aparável, 68 dano x2): dois cortes rápidos avançando.
## - DIVE (laranja, não aparável, 92 dano): salta no ar, paira 0,36 s mirando o player e mergulha na diagonal.
## - Anti-pogo: golpe vindo de cima dispara recuo acrobático + leque ascendente de 3 faíscas pintadas.
## - Aos 50% de vida (YIELD): para a luta, embainha o sabre, avisa o jogador, grava `cassia_teste_cavernas`,
##   emite `test_passed` (liberando a relíquia Eco Transbordante) e desaparece num flash de eco.

signal ai_state_changed(state: AiState)
signal awakened
signal test_passed
signal dive_landed(at: Vector2)

const DEFEATED_FLAG := "cassia_teste_cavernas"

enum AiState {
	DORMANT, CHASE,
	THRUST_WINDUP, THRUST,
	SLASH_WINDUP, SLASH,
	DIVE_JUMP, DIVE_HOLD, DIVE,
	BACKSTEP, RECOVER, PARRIED, YIELD
}

@export var move_speed: float = 135.0
@export var close_range: float = 96.0
@export var thrust_range: float = 220.0
@export var thrust_damage: int = 77
@export var slash_damage: int = 68
@export var dive_damage: int = 92
@export var yield_ratio: float = 0.5

@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var state_timer: Timer = $StateTimer
@onready var health_bar: BossHealthBar = $HealthBar
@onready var visuals: Node2D = $Visual

var ai_state: AiState = AiState.DORMANT
var target: Player = null
var slash_step: int = 0
var _dive_dir: Vector2 = Vector2(1, 1)
var _anti_pogo_cd: float = 0.0
var _pattern_idx: int = 0
var _yielded: bool = false
var _box: DialogBox = null

func _ready() -> void:
	if GameManager.has_flag(DEFEATED_FLAG):
		is_dead = true
		queue_free()
		return
	super._ready()
	max_hp = 720
	current_hp = max_hp
	eco_reward = 280
	knockback_speed = 0.0
	attack_hitbox.monitoring = false
	detection_area.body_entered.connect(_on_detection_entered)
	attack_hitbox.area_entered.connect(_on_attack_hitbox_area_entered)
	state_timer.timeout.connect(_on_state_timer_timeout)
	if health_bar != null:
		health_bar.setup(self)
	if visuals != null and visuals.has_method("setup"):
		visuals.call("setup", self)

func is_unparryable() -> bool:
	return ai_state in [AiState.DIVE_JUMP, AiState.DIVE_HOLD, AiState.DIVE]

func _ai_process(delta: float) -> void:
	_anti_pogo_cd = maxf(_anti_pogo_cd - delta, 0.0)
	match ai_state:
		AiState.DORMANT, AiState.YIELD:
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		AiState.CHASE:
			_chase_logic(delta)
		AiState.THRUST_WINDUP, AiState.SLASH_WINDUP, AiState.RECOVER, AiState.PARRIED:
			velocity.x = move_toward(velocity.x, 0.0, 950.0 * delta)
		AiState.THRUST:
			velocity.x = facing_direction * 460.0
		AiState.SLASH:
			velocity.x = facing_direction * 220.0
		AiState.BACKSTEP:
			velocity.x = -facing_direction * 310.0
		AiState.DIVE_JUMP:
			if velocity.y >= -40.0:
				_set_ai_state(AiState.DIVE_HOLD)
				velocity = Vector2.ZERO
				if target != null:
					set_facing(1 if target.global_position.x >= global_position.x else -1)
					_dive_dir = (target.global_position + Vector2(0, 12) - global_position).normalized()
					if _dive_dir.y < 0.35:
						_dive_dir = Vector2(facing_direction * 0.72, 0.69).normalized()
				else:
					_dive_dir = Vector2(facing_direction * 0.7, 0.71).normalized()
				state_timer.start(0.36)
		AiState.DIVE_HOLD:
			velocity = Vector2.ZERO
		AiState.DIVE:
			velocity = _dive_dir * 520.0
			if is_on_floor():
				attack_hitbox.set_deferred("monitoring", false)
				GameFeel.shake(5.0, 0.18)
				AudioManager.play(&"vale_pedra_quebra", global_position)
				dive_landed.emit(global_position)
				_set_ai_state(AiState.RECOVER)
				state_timer.start(0.58)

func _physics_process(delta: float) -> void:
	if ai_state == AiState.DIVE_HOLD or ai_state == AiState.DIVE:
		# No mergulho ou pairando no ar, a gravidade não puxa fora da trajetória
		if not is_dead and not is_stunned:
			_ai_process(delta)
		move_and_slide()
		return
	super._physics_process(delta)

func _chase_logic(delta: float) -> void:
	if target == null or target.is_dead:
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
		return
	var dx := target.global_position.x - global_position.x
	set_facing(1 if dx >= 0.0 else -1)
	var dist := absf(dx)
	if dist <= close_range:
		_pick_attack(true)
	elif dist <= thrust_range:
		_pick_attack(false)
	else:
		velocity.x = facing_direction * move_speed

func _pick_attack(close: bool) -> void:
	_pattern_idx += 1
	if close and _pattern_idx % 2 == 1:
		slash_step = 0
		_set_ai_state(AiState.SLASH_WINDUP)
		parry_posture_ratio = 0.45
		state_timer.start(0.34)
	elif _pattern_idx % 3 == 0:
		_set_ai_state(AiState.DIVE_JUMP)
		velocity = Vector2(-facing_direction * 110.0, -440.0)
		AudioManager.play(&"jump", global_position)
	else:
		_set_ai_state(AiState.THRUST_WINDUP)
		parry_posture_ratio = 0.55
		state_timer.start(0.40)

func _on_state_timer_timeout() -> void:
	if is_dead or _yielded or is_stunned:
		return
	match ai_state:
		AiState.THRUST_WINDUP:
			_set_ai_state(AiState.THRUST)
			attack_hitbox.monitoring = true
			AudioManager.play(&"dash", global_position)
			state_timer.start(0.24)
		AiState.THRUST:
			attack_hitbox.set_deferred("monitoring", false)
			_set_ai_state(AiState.RECOVER)
			state_timer.start(0.50)
		AiState.SLASH_WINDUP:
			_set_ai_state(AiState.SLASH)
			attack_hitbox.monitoring = true
			AudioManager.play(&"sword_swing", global_position)
			state_timer.start(0.14)
		AiState.SLASH:
			attack_hitbox.set_deferred("monitoring", false)
			if slash_step == 0:
				slash_step = 1
				if target != null:
					set_facing(1 if target.global_position.x >= global_position.x else -1)
				_set_ai_state(AiState.SLASH_WINDUP)
				state_timer.start(0.22)
			else:
				_set_ai_state(AiState.BACKSTEP)
				velocity.y = -180.0
				state_timer.start(0.24)
		AiState.DIVE_HOLD:
			_set_ai_state(AiState.DIVE)
			attack_hitbox.monitoring = true
			AudioManager.play(&"dash", global_position)
			state_timer.start(0.65)
		AiState.DIVE:
			attack_hitbox.set_deferred("monitoring", false)
			_set_ai_state(AiState.RECOVER)
			state_timer.start(0.50)
		AiState.BACKSTEP, AiState.RECOVER, AiState.PARRIED:
			_set_ai_state(AiState.CHASE)

func _on_detection_entered(body: Node2D) -> void:
	if not (body is Player) or ai_state != AiState.DORMANT:
		return
	wake_up(body as Player)

func wake_up(player: Player) -> void:
	if ai_state != AiState.DORMANT or _yielded:
		return
	target = player
	set_facing(1 if target.global_position.x >= global_position.x else -1)
	awakened.emit()
	_set_ai_state(AiState.CHASE)

func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	if _yielded:
		return
	var parryable := not is_unparryable()
	var dmg := thrust_damage
	if ai_state == AiState.SLASH:
		dmg = slash_damage
	elif ai_state == AiState.DIVE:
		dmg = dive_damage
	strike(area, dmg, parryable)

func _on_parried() -> void:
	attack_hitbox.set_deferred("monitoring", false)
	_set_ai_state(AiState.PARRIED)
	velocity.x = -facing_direction * 140.0
	state_timer.start(0.52)

func _on_hit(parts: Dictionary, source_position: Vector2, posture_damage: float, heavy: bool) -> void:
	if _yielded:
		return
	if ai_state == AiState.DORMANT:
		var p := GameManager.current_player()
		if p != null:
			wake_up(p)
	super._on_hit(parts, source_position, posture_damage, heavy)
	if not _yielded and current_hp <= roundi(max_hp * yield_ratio):
		_trigger_yield()

func _on_damaged(source_position: Vector2) -> void:
	super._on_damaged(source_position)
	if not _yielded and not is_dead and not is_stunned and _anti_pogo_cd <= 0.0 and source_position.y < global_position.y - 22.0:
		_anti_pogo_cd = 1.6
		_trigger_anti_pogo()

func _trigger_anti_pogo() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var origin := global_position + Vector2(0, -34.0)
	AudioManager.play(&"sword_swing", origin)
	for deg: float in [-118.0, -90.0, -62.0]:
		var shard := Area2D.new()
		shard.set_script(preload("res://scripts/projectiles/golem_crystal_shard.gd"))
		shard.set("damage", slash_damage)
		shard.set("speed", 420.0)
		shard.set("lifetime", 0.42)
		shard.set("tint", Color(0.50, 0.94, 0.96, 0.95))
		shard.set("direction", Vector2.RIGHT.rotated(deg_to_rad(deg)))
		shard.global_position = origin
		parent.add_child(shard)

## Para a luta na metade da vida: embainha a lâmina, avisa o jogador, salva a flag e desaparece.
func _trigger_yield() -> void:
	if _yielded:
		return
	_yielded = true
	is_dead = true # impede dano/stun adicional durante o desfecho
	current_hp = maxi(current_hp, 1)
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	hurt_box.set_deferred("monitorable", false)
	if health_bar != null:
		health_bar.visible = false
		GameManager.play_log.boss_defeated(health_bar.boss_name)
	GameFeel.hitstop(0.14)
	GameFeel.punch_zoom(0.055, 0.28)
	AudioManager.play(&"parry", global_position)
	_set_ai_state(AiState.YIELD)

	GameManager.set_flag(DEFEATED_FLAG)
	GameManager.save_progress()
	test_passed.emit()

	var data := DialogData.new()
	data.speaker = "Cássia, a Que Voltou Antes"
	data.lines = PackedStringArray([
		"...Chega. Você não recuou.",
		"Eu desci antes de você e lembro de cada rosto que ficou lá embaixo. Quem desce sozinho quebra — mas quem pede ajuda também quebra quando soltam a mão.",
		"Se insiste em continuar, fique com isso. Nos veremos de novo quando as águas subirem."
	])
	_box = DialogBox.open(get_tree(), data)
	if _box != null:
		_box.closed.connect(_depart, CONNECT_ONE_SHOT)
	else:
		_depart()

func _depart() -> void:
	_box = null
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.45)
	tw.tween_callback(queue_free)

func set_facing(dir: int) -> void:
	if dir == 0 or dir == facing_direction:
		return
	facing_direction = dir
	if visuals != null:
		visuals.scale.x = float(dir)
	attack_hitbox.position.x = absf(attack_hitbox.position.x) * float(dir)

func _set_ai_state(new_state: AiState) -> void:
	ai_state = new_state
	ai_state_changed.emit(ai_state)
