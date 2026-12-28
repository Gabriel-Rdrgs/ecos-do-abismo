extends EnemyBase
class_name PantanoAluno

## Aluno Enlouquecido (Pântano da Podridão): o duelista. Ainda está na lição e repete o mesmo gesto, no mesmo compasso.
## Resposta principal: PARRY no compasso (batida, batida, estocada). Números: docs/01_game_design/inimigos_pantano.md (3).
## - Anda devagar lendo (`walk_speed`), dentro de `leash` px de onde nasceu; vendo o jogador, persegue (`chase_speed`).
## - "A lição decorada", sempre igual: duas batidas no livro (`tap_time` s cada, som pantano_aluno_batida, brilho TEAL
##   no estilete) e, `gap_time` s depois, a estocada (`thrust_time` s ativa, alcance `attack_range`). Depois relê
##   `reread_time` s (a janela).
## - Parry NA ESTOCADA: atordoa na hora (deixa cair o livro) → golpe de misericórdia.
## - Golpes leves não interrompem a lição; o PESADO interrompe e tira o dobro de postura.
## - Errou `misses_to_page` estocadas seguidas: vira a página (`page_time` s, sem perigo) e recomeça.
## Visual: PantanoAlunoVisuals. Nós extras: DetectionArea, AttackHitbox, WallRay, LedgeRay, StateTimer.

signal ai_state_changed(state: AiState)

enum AiState { WALK, CHASE, TAP1, TAP2, GAP, THRUST, REREAD, PAGE, CAST }

@export var walk_speed: float = 40.0
@export var chase_speed: float = 60.0
@export var leash: float = 160.0
@export var attack_range: float = 64.0
@export var tap_time: float = 0.25
@export var gap_time: float = 0.15
@export var thrust_time: float = 0.12
@export var reread_time: float = 0.9
@export var page_time: float = 0.6
@export var misses_to_page: int = 3
## De longe ele solta uma faísca do livro. Perto, continua a lição da estocada.
@export var spell_range: float = 240.0
@export var spell_windup: float = 0.5
@export var spell_cooldown: float = 1.6
## Peso do golpe (DifficultyTiers 4.6): estocada 1,0 (77 na F2).
const THRUST_WEIGHT := 1.0
## Magia de longe: 0,8 de um comum (61 na F2).
const SPELL_WEIGHT := 0.8
## Lido pelo teste de faixa. O valor real sai da tabela no _ready.
var spell_damage: int = 61
const LESSON := [AiState.TAP1, AiState.TAP2, AiState.GAP, AiState.THRUST]

@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var wall_ray: RayCast2D = $WallRay
@onready var ledge_ray: RayCast2D = $LedgeRay
@onready var state_timer: Timer = $StateTimer

var ai_state: AiState = AiState.WALK
var target: Player = null
var misses: int = 0
var _home: Vector2
var _walk_dir: int = 1
var _hit_this_thrust: bool = false
var _attack_offset: Vector2
var _wall_offset: Vector2
var _ledge_offset: Vector2
var _spell_cd: float = 0.0
var _spell_fired: bool = false
## Depois de um pogo, o chapéu do golpe não quica de novo por um instante. O dano continua.
var _pogo_lock: float = 0.0
## Após a queda do Rei (pantano_respiracao_parada), os cogumelos caem e o Aluno volta a estudar em paz.
## Ecos invocados por arenas de desafio (PantanoCage) marcam `force_hostile = true` para sempre duelarem.
@export var force_hostile: bool = false
var is_freed: bool = false
var is_studying: bool = false
var _study_timer: float = 3.0

func _ready() -> void:
	is_freed = not force_hostile and GameManager.has_flag(PantanoBreath.STOP_FLAG)
	super._ready()
	tier = DifficultyTiers.Tier.F2
	threat = DifficultyTiers.Threat.COMMON
	spell_damage = CombatCalculator.enemy_damage(tier, threat, SPELL_WEIGHT)
	state_sounds = { AiState.TAP1: &"pantano_aluno_batida", AiState.TAP2: &"pantano_aluno_batida",
		AiState.THRUST: &"pantano_aluno_estocada", AiState.PAGE: &"pantano_aluno_pagina",
		AiState.REREAD: &"pantano_aluno_voz", AiState.CAST: &"pantano_aluno_magia_aviso" }
	_home = global_position
	_attack_offset = attack_shape.position
	_wall_offset = wall_ray.target_position
	_ledge_offset = ledge_ray.position
	attack_hitbox.monitoring = false
	detection_area.body_entered.connect(func(b: Node2D) -> void: if b is Player: target = b as Player)
	detection_area.body_exited.connect(func(b: Node2D) -> void: if b == target: target = null)
	attack_hitbox.area_entered.connect(_on_attack_area_entered)
	state_timer.timeout.connect(_on_state_timer_timeout)
	if is_freed:
		hurt_box.set_deferred("monitoring", false)
		hurt_box.set_deferred("monitorable", false)
		var bar := get_node_or_null("PostureBar") as CanvasItem
		if bar != null:
			bar.visible = false
		_study_timer = randf_range(2.2, 4.2)
	if visual.has_method("setup"):
		visual.call("setup", self)
	_on_facing_changed()

func _ai_process(delta: float) -> void:
	if is_freed:
		_study_timer -= delta
		if _study_timer <= 0.0:
			is_studying = not is_studying
			_study_timer = randf_range(2.6, 4.4) if is_studying else randf_range(2.4, 4.0)
		if is_studying:
			_ease_x(0.0, delta)
		else:
			if _blocked(_walk_dir) or absf(global_position.x + _walk_dir * 4.0 - _home.x) > leash:
				_walk_dir = -_walk_dir
			set_facing(_walk_dir)
			_ease_x(walk_speed * 0.65 * float(_walk_dir), delta)
		return
	_spell_cd = maxf(_spell_cd - delta, 0.0)
	_pogo_lock = maxf(_pogo_lock - delta, 0.0)
	match ai_state:
		AiState.WALK:
			if target != null:
				_set_state(AiState.CHASE)
				return
			if _blocked(_walk_dir) or absf(global_position.x + _walk_dir * 4.0 - _home.x) > leash:
				_walk_dir = -_walk_dir
			set_facing(_walk_dir)
			_ease_x(walk_speed * float(_walk_dir), delta)
		AiState.CHASE:
			if target == null:
				_set_state(AiState.WALK)
				return
			var to := target.global_position - global_position
			set_facing(1 if to.x > 0.0 else -1)
			if absf(to.x) <= attack_range and absf(to.y) < 48.0:
				_ease_x(0.0, delta)
				_start(AiState.TAP1, tap_time)
			elif _can_cast(to):
				_ease_x(0.0, delta)
				_spell_fired = false
				_start(AiState.CAST, spell_windup)
			elif _blocked(facing_direction) or absf(global_position.x + facing_direction * 4.0 - _home.x) > leash:
				_ease_x(0.0, delta)
			else:
				_ease_x(chase_speed * float(facing_direction), delta)
		AiState.CAST:
			_ease_x(0.0, delta)
			if target != null:
				set_facing(1 if target.global_position.x > global_position.x else -1)
			if not _spell_fired and state_timer.time_left <= 0.08:
				_fire_spell()
		_:
			_ease_x(0.0, delta)

## Entra e sai do passo sem cortar a velocidade de uma vez.
func _ease_x(want: float, delta: float) -> void:
	velocity.x = move_toward(velocity.x, want, 480.0 * delta)

func _can_cast(to: Vector2) -> bool:
	return _spell_cd <= 0.0 and absf(to.x) <= spell_range and absf(to.x) > attack_range and absf(to.y) < 64.0

func _fire_spell() -> void:
	_spell_fired = true
	_spell_cd = spell_cooldown
	if target == null or target.is_dead:
		return
	var spark: Node = (preload("res://scripts/projectiles/pantano_aluno_faisca.gd") as GDScript).new()
	spark.set("damage", spell_damage)
	var from := global_position + Vector2(18.0 * float(facing_direction), -40.0)
	spark.call("launch", get_parent(), from, target.global_position + Vector2(0.0, -28.0), self)
	AudioManager.play(&"pantano_aluno_magia", global_position)

## Parede na frente ou buraco no próximo passo.
func _blocked(dir: int) -> bool:
	if dir != facing_direction:
		set_facing(dir)
	wall_ray.force_raycast_update()
	ledge_ray.force_raycast_update()
	return wall_ray.is_colliding() or (is_on_floor() and not ledge_ray.is_colliding())

func _set_state(state: AiState) -> void:
	if state == ai_state:
		return
	ai_state = state
	ai_state_changed.emit(state)
	play_state_sound(state)

func _start(state: AiState, time: float) -> void:
	_set_state(state)
	state_timer.start(time)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.TAP1:
			_start(AiState.TAP2, tap_time)
		AiState.TAP2:
			_start(AiState.GAP, gap_time)
		AiState.GAP:
			_hit_this_thrust = false
			attack_hitbox.monitoring = true
			_start(AiState.THRUST, thrust_time)
		AiState.THRUST:
			attack_hitbox.set_deferred("monitoring", false)
			misses = 0 if _hit_this_thrust else misses + 1
			if misses >= misses_to_page:
				misses = 0
				_start(AiState.PAGE, page_time)
			else:
				_start(AiState.REREAD, reread_time)
		AiState.CAST:
			if not _spell_fired:
				_fire_spell()
			_start(AiState.REREAD, reread_time)
		AiState.REREAD, AiState.PAGE:
			_set_state(AiState.CHASE if target != null else AiState.WALK)

func _on_attack_area_entered(area: Area2D) -> void:
	if ai_state != AiState.THRUST:
		return
	_hit_this_thrust = true
	strike(area, CombatCalculator.enemy_damage(tier, threat, THRUST_WEIGHT))

## Parry na faísca: ela apaga e ele perde postura. A estocada continua sendo o parry que atordoa.
func receive_spell_parry() -> void:
	if is_dead or posture == null:
		return
	posture.take(posture.max_posture * 0.35)

## Parry na estocada: atordoa na hora (deixa cair o livro).
func receive_parry() -> void:
	if is_dead or _ignores_hits():
		return
	if posture == null:
		super.receive_parry()
		return
	parried.emit()
	FallenMemories.on_parried(memory_id)
	_hit_this_thrust = true
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	posture.take(posture.max_posture * 2.0)

## O pogo quica uma vez. O segundo seguido não quica. A trava entra neste quique,
## porque o golpe chama isto depois de `_on_hit`.
func allows_pogo() -> bool:
	if _pogo_lock > 0.0:
		return false
	_pogo_lock = 0.85
	return true

## O pesado interrompe a lição e tira o dobro de postura; os leves não interrompem.
func _on_hit(parts: Dictionary, source_position: Vector2, posture_damage: float, heavy: bool) -> void:
	var player := GameManager.current_player()
	if player != null and player.combat != null and player.combat.attack_direction == Vector2i.DOWN:
		var first := _pogo_lock <= 0.0
		_pogo_lock = 0.85
		if first and not is_dead and not is_stunned and target != null:
			state_timer.stop()
			attack_hitbox.set_deferred("monitoring", false)
			_start(AiState.THRUST, thrust_time)
	if heavy and not is_dead and (ai_state in LESSON or ai_state == AiState.CAST):
		posture_damage *= 2.0
		state_timer.stop()
		attack_hitbox.set_deferred("monitoring", false)
		_start(AiState.REREAD, reread_time)
	super._on_hit(parts, source_position, posture_damage, heavy)

## Na lição não recua (segue o compasso); fora dela, o recuo normal.
func _apply_knockback(source_position: Vector2) -> void:
	if not ai_state in LESSON and ai_state != AiState.CAST:
		super._apply_knockback(source_position)

func _on_damaged(source_position: Vector2) -> void:
	if ai_state in [AiState.WALK, AiState.CHASE] and source_position != Vector2.INF:
		set_facing(1 if source_position.x > global_position.x else -1)

func _on_facing_changed() -> void:
	attack_shape.position = Vector2(_attack_offset.x * facing_direction, _attack_offset.y)
	wall_ray.target_position = Vector2(_wall_offset.x * facing_direction, _wall_offset.y)
	ledge_ray.position = Vector2(_ledge_offset.x * facing_direction, _ledge_offset.y)

func _on_stunned() -> void:
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	_set_state(AiState.REREAD)

func _on_stun_ended() -> void:
	misses = 0
	_set_state(AiState.CHASE if target != null else AiState.WALK)

func _on_died() -> void:
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
