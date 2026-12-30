extends EnemyBase
class_name CavernasLapidario

## Lapidário: mini-chefe da Mina dos Lapidários (sala K2). Cortava memórias com duas lâminas.
## Golpes (números em docs/01_game_design/inimigos_cavernas.md, seção 4):
## 1. Lapidação: 4 cortes teal (aparáveis) no ritmo rápido, rápido, PAUSA, final forte. Parry no último
##    tira 1/3 da postura e ele recua; nos outros, pouca.
## 2. Estocada (laranja, não aparável): recua meio passo, aviso curto, atravessa `thrust_distance` px.
##    Depois fica de costas `exposed_time` s.
## 3. Corte em X (segurado): cruza as lâminas e segura de 0,4 a 1,1 s (sorteado). Parry atordoa na hora.
## 4. Da metade da vida para baixo, "lapidar a sala": 3 pontos laranja no chão, lascas caem do teto.
## Depois de levar 3 golpes, dá um passo rápido para trás.
## Acorda quando o jogador entra na arena (DetectionArea): fecha a tranca (arena_lock_path). Ao morrer
## grava DEFEATED_FLAG, abre a tranca e o portão de cristal (gate_path) e não volta mais (save).
##
## Nós extras: DetectionArea, AttackHitbox, StateTimer, HealthBar (BossHealthBar), Music.

signal ai_state_changed(state: AiState)
signal awakened
## Chegou na metade da vida (passa a lapidar a sala).
signal phase_changed

const DEFEATED_FLAG := "lapidario_vencido"

enum AiState { DORMANT, CHASE, CUT_WINDUP, CUT, RECOVER, THRUST_BACK, THRUST_WINDUP, THRUST, EXPOSED,
	X_HOLD, X_CUT, CARVE, BACKSTEP, PARRIED }

@export var walk_speed: float = 90.0
@export var close_range: float = 88.0
@export var thrust_min_range: float = 115.0
@export var thrust_max_range: float = 240.0
## Tempo antes de cada corte da lapidação: o primeiro aviso, rápido, rápido, PAUSA.
@export var cut_windups: Array[float] = [0.35, 0.2, 0.2, 0.6]
@export var cut_damages: Array[int] = [64, 64, 64, 92]
@export var cut_active_time: float = 0.08
@export var recover_time: float = 0.7
@export var thrust_back_time: float = 0.2
@export var thrust_windup: float = 0.15
@export var thrust_distance: float = 160.0
@export var thrust_speed: float = 640.0
@export var thrust_damage: int = 92
@export var exposed_time: float = 0.8
@export var x_hold_min: float = 0.4
@export var x_hold_max: float = 1.1
@export var x_damage: int = 110
@export var shard_damage: int = 55
@export var shard_warn: float = 1.2
@export var shard_spacing: float = 88.0
@export var hits_to_backstep: int = 3
@export var backstep_speed: float = 380.0
@export var backstep_time: float = 0.2
@export var arena_lock_path: NodePath
@export var gate_path: NodePath

@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var state_timer: Timer = $StateTimer
@onready var health_bar: BossHealthBar = $HealthBar

var ai_state: AiState = AiState.DORMANT
var target: Player = null
## Corte atual da lapidação (0..3).
var cut_index: int = 0
var in_phase2: bool = false
var rng := RandomNumberGenerator.new()
var _hits_taken: int = 0
var _attacks_since_carve: int = 0
var _attack_offset: Vector2

func _ready() -> void:
	super._ready()
	state_sounds = { AiState.CUT_WINDUP: &"lapidario_windup", AiState.THRUST_WINDUP: &"lapidario_windup", AiState.CUT: &"lapidario_cut", AiState.X_CUT: &"lapidario_cut", AiState.THRUST: &"lapidario_thrust" }
	if GameManager.has_flag(DEFEATED_FLAG):
		queue_free() # já vencido (o save também o apaga da sala)
		return
	_attack_offset = attack_shape.position
	attack_hitbox.monitoring = false
	health_bar.setup(self)
	detection_area.body_entered.connect(_on_detection_body_entered)
	attack_hitbox.area_entered.connect(_on_attack_area_entered)
	state_timer.timeout.connect(_on_state_timer_timeout)
	if visual.has_method("setup"):
		visual.call("setup", self)
	_on_facing_changed()

func awaken(player: Player) -> void:
	if ai_state != AiState.DORMANT:
		return
	target = player
	var lock := get_node_or_null(arena_lock_path)
	if lock != null:
		lock.call("close")
	_set_state(AiState.CHASE)
	awakened.emit()
	AudioManager.play(&"lapidario_windup", global_position)

func _on_detection_body_entered(body: Node2D) -> void:
	if body is Player:
		awaken(body as Player)

func _ai_process(_delta: float) -> void:
	match ai_state:
		AiState.DORMANT:
			velocity.x = 0.0
		AiState.CHASE:
			if target == null or target.is_dead:
				velocity.x = 0.0
				return
			var dx := target.global_position.x - global_position.x
			set_facing(1 if dx > 0.0 else -1)
			var dist := absf(dx)
			if in_phase2 and _attacks_since_carve >= 2:
				start_carve()
			elif dist > thrust_min_range and dist < thrust_max_range and rng.randf() < 0.02:
				start_thrust()
			elif dist <= close_range:
				if rng.randf() < 0.6:
					start_lapidation()
				else:
					start_x()
			else:
				velocity.x = walk_speed * facing_direction
		AiState.THRUST_BACK:
			velocity.x = -facing_direction * walk_speed * 1.3
		AiState.THRUST:
			velocity.x = facing_direction * thrust_speed
			if is_on_wall():
				_end_thrust()
		AiState.BACKSTEP:
			velocity.x = -facing_direction * backstep_speed
		_:
			velocity.x = 0.0

# ---------------------------------------------------------------- golpes (públicos para os testes)
func start_lapidation() -> void:
	_attacks_since_carve += 1
	cut_index = 0
	_start(AiState.CUT_WINDUP, cut_windups[0])

func start_thrust() -> void:
	_attacks_since_carve += 1
	_start(AiState.THRUST_BACK, thrust_back_time)

func start_x() -> void:
	_attacks_since_carve += 1
	_start(AiState.X_HOLD, rng.randf_range(x_hold_min, x_hold_max))
	AudioManager.play(&"lapidario_windup", global_position)

## Lapidar a sala: três pontos no chão em volta do jogador (um em cima dele).
func start_carve() -> void:
	_attacks_since_carve = 0
	_start(AiState.CARVE, 0.5)
	var cx := target.global_position.x if target != null else global_position.x
	var room: Node = get_tree().current_scene if get_tree().current_scene != null else get_parent()
	for i in 3:
		CavernasGroundHazard.spawn(room, Vector2(cx + (i - 1) * shard_spacing, global_position.y),
			shard_damage, shard_warn, true)

func _set_state(state: AiState) -> void:
	if state == ai_state:
		return
	ai_state = state
	ai_state_changed.emit(state)
	play_state_sound(state)

func _start(state: AiState, time: float) -> void:
	velocity.x = 0.0
	_set_state(state)
	state_timer.start(time)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.CUT_WINDUP:
			attack_hitbox.monitoring = true
			_start(AiState.CUT, cut_active_time)
		AiState.CUT:
			attack_hitbox.set_deferred("monitoring", false)
			cut_index += 1
			if cut_index < cut_windups.size():
				_start(AiState.CUT_WINDUP, cut_windups[cut_index])
			else:
				_start(AiState.RECOVER, recover_time)
		AiState.THRUST_BACK:
			_start(AiState.THRUST_WINDUP, thrust_windup)
		AiState.THRUST_WINDUP:
			attack_hitbox.monitoring = true
			_start(AiState.THRUST, thrust_distance / thrust_speed)
		AiState.THRUST:
			_end_thrust()
		AiState.EXPOSED:
			if target != null:
				set_facing(1 if target.global_position.x > global_position.x else -1)
			_back_to_chase()
		AiState.X_HOLD:
			attack_hitbox.monitoring = true
			_start(AiState.X_CUT, cut_active_time)
		AiState.X_CUT:
			attack_hitbox.set_deferred("monitoring", false)
			_start(AiState.RECOVER, recover_time)
		AiState.CARVE, AiState.RECOVER, AiState.BACKSTEP, AiState.PARRIED:
			_back_to_chase()

func _end_thrust() -> void:
	attack_hitbox.set_deferred("monitoring", false)
	set_facing(-facing_direction) # passou do jogador: fica de costas
	_start(AiState.EXPOSED, exposed_time)

func _back_to_chase() -> void:
	if _hits_taken >= hits_to_backstep:
		_hits_taken = 0
		_start(AiState.BACKSTEP, backstep_time)
		return
	_set_state(AiState.CHASE)

func _on_attack_area_entered(area: Area2D) -> void:
	match ai_state:
		AiState.CUT:
			strike(area, cut_damages[cut_index])
		AiState.THRUST:
			strike(area, thrust_damage, false)
		AiState.X_CUT:
			strike(area, x_damage)

## Parry: no corte final tira 1/3 e ele recua; nos outros, pouco (a sequência segue); no X, atordoa.
func receive_parry() -> void:
	if is_dead or _ignores_hits() or posture == null:
		return
	if ai_state == AiState.X_CUT:
		parried.emit()
		attack_hitbox.set_deferred("monitoring", false)
		state_timer.stop()
		posture.take(posture.max_posture * 2.0)
		return
	var final_cut := ai_state == AiState.CUT and cut_index == cut_windups.size() - 1
	parry_posture_ratio = 0.34 if final_cut else 0.08
	super.receive_parry()

func _on_parried() -> void:
	if ai_state == AiState.CUT and cut_index == cut_windups.size() - 1:
		attack_hitbox.set_deferred("monitoring", false)
		_start(AiState.PARRIED, 0.6)

func _on_damaged(source_position: Vector2) -> void:
	if ai_state == AiState.DORMANT:
		awaken(GameManager.current_player())
	_hits_taken += 1
	if not in_phase2 and current_hp <= max_hp / 2:
		in_phase2 = true
		_attacks_since_carve = 2 # o próximo golpe já lapida a sala
		phase_changed.emit()
	# Anti-pogo: golpe vindo de cima dispara um corte ascendente em leque de 3 lascas de cristal + recuo.
	var from_above := source_position != Vector2.INF and source_position.y < global_position.y - 24.0
	if from_above and not is_stunned:
		_trigger_anti_pogo()
		if ai_state in [AiState.CHASE, AiState.RECOVER, AiState.EXPOSED]:
			_hits_taken = 0
			_start(AiState.BACKSTEP, backstep_time)
			return
	if _hits_taken >= hits_to_backstep and ai_state in [AiState.CHASE, AiState.RECOVER, AiState.EXPOSED]:
		_hits_taken = 0
		_start(AiState.BACKSTEP, backstep_time)

## Corte ascendente não aparável (3 estilhaços para cima) que impede matar o Lapidário só no pogo.
func _trigger_anti_pogo() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var origin := global_position + Vector2(0, -44.0)
	AudioManager.play(&"lapidario_cut", origin)
	for deg: float in [-118.0, -90.0, -62.0]:
		var shard := Area2D.new()
		shard.set_script(preload("res://scripts/projectiles/golem_crystal_shard.gd"))
		shard.set("damage", shard_damage)
		shard.set("speed", 440.0)
		shard.set("lifetime", 0.5)
		shard.set("direction", Vector2.RIGHT.rotated(deg_to_rad(deg)))
		shard.global_position = origin
		parent.add_child(shard)

## Mini-chefe: não é empurrado.
func _apply_knockback(_source_position: Vector2) -> void:
	pass

func _on_facing_changed() -> void:
	attack_shape.position = Vector2(_attack_offset.x * facing_direction, _attack_offset.y)

func _on_stunned() -> void:
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	_set_state(AiState.RECOVER)

func _on_stun_ended() -> void:
	_back_to_chase()

func _on_died() -> void:
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	GameManager.set_flag(DEFEATED_FLAG)
	for path: NodePath in [arena_lock_path, gate_path]:
		var door := get_node_or_null(path)
		if door != null:
			door.call("open")
	var player := GameManager.current_player()
	if player != null:
		GameManager.register_collected(self, player)
