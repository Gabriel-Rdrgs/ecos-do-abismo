extends EnemyBase
class_name PantanoRei

## Rei dos Esporos — chefe do Pântano da Podridão (sala M8, Trono dos Esporos).
## Era o Reitor da academia, o primeiro a apagar a própria memória; é o pulmão do Pântano.
## Números e golpes: docs/01_game_design/inimigos_pantano.md (§6).
## - Fase 1 (100% -> 2/3): sentado no trono (não anda). Chuva de 3 esporos (laranja), Esporo teal (aparável,
##   devolve 1/3 da postura), Respirar (inspira 2 s -> expira 4 s de névoa no chão inteiro), Raiz segurada
##   (marca teal no chão, segura 0,4–1,0 s, lampejo branco 0,2 s, aparável 1/4 postura) e Sacudida (se o
##   jogador colar por > 1 s).
## - Fase 2 (<= 2/3): arranca as raízes (2 s invulnerável), racha o trono, levanta e usa a arena inteira.
##   Cetro segurado (0,4–1,1 s + lampejo 0,2 s, aparável 1/2 postura), Pisão + onda de esporos (laranja,
##   janela de 1,2 s depois), Salto até a galeria (se ficar > 1,5 s no alto), Respirar curto (3 s) e chuva
##   de 1 esporo entre golpes.
## - Fase 3 (<= 1/3): anda mais rápido, a respiração dura mais, três raízes seguidas e salto pela arena.
##   O dano não sobe: o mais forte continua 110.
## - Vencido: grava `rei_dos_esporos_vencido` e chama `PantanoBreath.of(self).stop()` (`pantano_respiracao_parada`),
##   para a música, abre o portão da arena e revela o Pulo Duplo + Fragmento da Chama I.

signal ai_state_changed(state: AiState)
signal awakened
signal phase_changed
signal teal_orb_spawned(orb: PantanoEsporo)
signal root_struck(pos: Vector2)
signal stomp_wave_spawned(origin: Vector2)

enum AiState {
	DORMANT, IDLE,
	RAIN_WINDUP, RAIN_CAST,
	TEAL_WINDUP, TEAL_CAST,
	BREATH_INHALE, BREATH_EXHALE,
	ROOT_HOLD, ROOT_FLASH, ROOT_STRIKE,
	SHAKE_WINDUP, SHAKE,
	PHASE_CHANGE,
	RITUAL,
	SCEPTER_HOLD, SCEPTER_FLASH, SCEPTER_STRIKE,
	STOMP_WINDUP, STOMP_IMPACT, STOMP_RECOVER,
	JUMP_WINDUP, JUMP_AIR,
}

const DEFEATED_FLAG := "rei_dos_esporos_vencido"
const SCEPTER_WEIGHT := 1.2 # 110 na F2 STRONG
const ROOT_WEIGHT := 1.0 # 92
const STOMP_WEIGHT := 1.0 # 92
const JUMP_WEIGHT := 0.9 # 83
const RAIN_WEIGHT := 0.8 # 74
const TEAL_WEIGHT := 0.8 # 74
const SHAKE_WEIGHT := 0.6 # 55

@export var walk_speed: float = 85.0
@export var walk_speed_p3: float = 135.0
@export var idle_time_p1: float = 0.85
@export var idle_time_p2: float = 0.6
@export var idle_time_p3: float = 0.35
@export var phase2_ratio: float = 2.0 / 3.0
@export var phase3_ratio: float = 1.0 / 3.0
@export var phase_change_time: float = 2.0
@export var gate_path: NodePath = NodePath("")
@export var throne_path: NodePath = NodePath("")
@export var arena_mist_path: NodePath = NodePath("")

@onready var detection_area: Area2D = $DetectionArea
@onready var scepter_hitbox: Area2D = $ScepterHitbox
@onready var scepter_shape: CollisionShape2D = $ScepterHitbox/CollisionShape2D
@onready var shake_hitbox: Area2D = $ShakeHitbox
@onready var stomp_hitbox: Area2D = $StompHitbox
@onready var state_timer: Timer = $StateTimer
@onready var health_bar: BossHealthBar = $HealthBar

var ai_state: AiState = AiState.DORMANT
var target: Player = null
var in_phase2: bool = false
var in_phase3: bool = false
var _roots_left: int = 0
var rng := RandomNumberGenerator.new()

## Posição marcada pela Raiz segurada e se ela está ativa (para visual e hitbox).
var root_pos: Vector2 = Vector2.ZERO
var root_active: bool = false
var root_warning: bool = false
var root_flashing: bool = false

## Onda de esporos do Pisão / Salto (se expande pela arena para obrigar a pular).
var wave_active: bool = false
var wave_origin: Vector2 = Vector2.ZERO
var wave_radius: float = 0.0
var wave_timer: float = 0.0
var _wave_hit_done: bool = false

var _close_time: float = 0.0
var _gallery_time: float = 0.0
var _last_attack: AiState = AiState.IDLE
var _hit_this_attack: bool = false
var _scepter_offset: Vector2
var _jump_target_x: float = 0.0
var _pending_ritual: int = 0
var _ritual_next: int = 0
var _ritual_cut: bool = false
var _throne_open: float = 0.0
var _repeat_dir: int = 0
var _repeat_count: int = 0
var _scepter_again: bool = false
var _ritual_spit: float = 0.0
var _gallery_dropped: bool = false
var _breath_pressured: bool = false

func _ready() -> void:
	if GameManager.has_flag(DEFEATED_FLAG):
		is_dead = true
		_crack_throne()
		_set_gate(false)
		queue_free()
		return
	super._ready()
	rng.randomize()
	tier = DifficultyTiers.Tier.F2
	threat = DifficultyTiers.Threat.STRONG
	knockback_speed = 0.0
	immune_to_hazards = true
	mercy_kind = &"guardiao"
	facing_direction = 1
	_scepter_offset = scepter_shape.position
	_disable_all_hitboxes()
	health_bar.setup(self)
	detection_area.body_entered.connect(_on_detection)
	scepter_hitbox.area_entered.connect(_on_scepter_hit)
	shake_hitbox.area_entered.connect(_on_shake_hit)
	stomp_hitbox.area_entered.connect(_on_stomp_hit)
	state_timer.timeout.connect(_on_state_timeout)
	health_changed.connect(_on_health_changed)
	if visual != null and visual.has_method("setup"):
		visual.call("setup", self)
	_make_throne_root()

func _on_detection(body: Node2D) -> void:
	if body is Player:
		awaken(body as Player)

func awaken(player: Player) -> void:
	if ai_state != AiState.DORMANT or is_dead:
		return
	target = player
	_set_gate(true)
	_set_state(AiState.IDLE, 1.0)
	AudioManager.play(&"pantano_rei_despertar", global_position)
	AudioManager.play_music(&"rei_esporos_1")
	awakened.emit()

func _ai_process(delta: float) -> void:
	if ai_state == AiState.DORMANT or is_dead:
		velocity.x = 0.0
		return
	if target == null:
		target = GameManager.current_player()

	_update_wave(delta)
	_throne_open = maxf(_throne_open - delta, 0.0)
	if _pending_ritual > 0 and ai_state != AiState.PHASE_CHANGE and ai_state != AiState.RITUAL and not is_dead:
		_start_ritual(_pending_ritual)
	if ai_state == AiState.RITUAL:
		_ritual_spit -= delta
		if _ritual_spit <= 0.0:
			_ritual_spit = 0.7
			_ritual_wall_spit()
	elif ai_state == AiState.BREATH_EXHALE and in_phase2 and not _breath_pressured and state_timer.time_left <= 1.8:
		_breath_pressured = true
		_spawn_teal_orb()
	_drag_player(delta)

	if ai_state == AiState.PHASE_CHANGE:
		velocity.x = 0.0
		return

	if in_phase2 and ai_state == AiState.IDLE and target != null:
		_face_target()
		var dx := target.global_position.x - global_position.x
		var speed := walk_speed_p3 if in_phase3 else walk_speed
		var want := signf(dx) * speed if absf(dx) > 48.0 else 0.0
		velocity.x = move_toward(velocity.x, want, 420.0 * delta)
	elif ai_state == AiState.JUMP_AIR:
		velocity.x = clampf((_jump_target_x - global_position.x) * 3.5, -280.0, 280.0)
		if is_on_floor() and velocity.y >= 0.0:
			velocity.x = 0.0
			_spawn_wave(global_position)
			_set_state(AiState.STOMP_RECOVER, 1.0)
			return
	else:
		velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)

	# Contadores reativos (sacudida na fase 1; salto até galeria na fase 2)
	if target != null and ai_state == AiState.IDLE:
		if not in_phase2:
			if absf(target.global_position.x - global_position.x) <= 72.0 and absf(target.global_position.y - global_position.y) <= 80.0:
				_close_time += delta
				if _close_time >= 1.0:
					_close_time = 0.0
					start_shake()
					return
			else:
				_close_time = maxf(_close_time - delta, 0.0)
		else:
			var high := target.global_position.y < global_position.y - 72.0
			var far := in_phase3 and absf(target.global_position.x - global_position.x) > 220.0
			if high or far:
				_gallery_time += delta
				if _gallery_time >= (1.0 if in_phase3 else 1.5):
					_gallery_time = 0.0
					start_jump_to_gallery()
					return
			else:
				_gallery_time = maxf(_gallery_time - delta, 0.0)

	# Raiz ativa: checa acerto no jogador
	if root_active and not _hit_this_attack and target != null:
		var rrect := Rect2(root_pos.x - 24.0, root_pos.y - 68.0, 48.0, 68.0)
		if rrect.has_point(target.global_position + Vector2(0.0, -24.0)):
			_hit_this_attack = true
			parry_posture_ratio = 0.25
			if target.hurt_box.try_parry(self):
				receive_parry()
				root_active = false
			else:
				target.hurt_box.take_damage(CombatCalculator.enemy_damage(tier, threat, ROOT_WEIGHT), root_pos)
				# Na galeria, a raiz puxa de volta ao chão.
				if target.global_position.y < global_position.y - 48.0:
					target.velocity.y = 420.0
					target.global_position.y += 28.0

func _on_health_changed(current: int, maximum: int) -> void:
	if is_dead or current <= 0 or maximum <= 0:
		return
	var ratio := float(current) / float(maximum)
	if not in_phase2 and ratio <= phase2_ratio and _pending_ritual == 0 and ai_state != AiState.RITUAL:
		_start_ritual(2)
	elif in_phase2 and not in_phase3 and ratio <= phase3_ratio and _pending_ritual == 0 and ai_state != AiState.RITUAL and ai_state != AiState.PHASE_CHANGE:
		_start_ritual(3)

func _begin_phase2() -> void:
	in_phase2 = true
	_disable_all_hitboxes()
	_set_arena_mist(false)
	root_warning = false
	root_flashing = false
	root_active = false
	_crack_throne()
	_drop_gallery()
	_darken_arena(true)
	_set_state(AiState.PHASE_CHANGE, phase_change_time)
	AudioManager.play(&"pantano_rei_fase", global_position)
	AudioManager.play_music(&"rei_esporos_2")
	phase_changed.emit()

func _begin_phase3() -> void:
	in_phase3 = true
	_disable_all_hitboxes()
	_set_arena_mist(false)
	root_warning = false
	root_flashing = false
	root_active = false
	_raise_mist()
	_darken_arena(true)
	_set_state(AiState.PHASE_CHANGE, 1.2)
	AudioManager.play(&"pantano_rei_fase", global_position)
	phase_changed.emit()

func _ignores_hits() -> bool:
	return in_mercy or ai_state == AiState.PHASE_CHANGE

func allows_mercy() -> bool:
	return _ritual_cut

## Chamado pelo PantanoEsporo quando o jogador devolve o esporo teal com parry.
func on_teal_orb_reflected(ratio: float) -> void:
	if is_dead:
		return
	if posture != null:
		posture.take(posture.max_posture * ratio)
	_flash()

func _on_stunned() -> void:
	_disable_all_hitboxes()
	_set_arena_mist(false)
	root_warning = false
	root_flashing = false
	root_active = false
	state_timer.stop()

func _on_stun_ended() -> void:
	if not is_dead:
		_set_state(AiState.IDLE, 0.6)

# ---------------------------------------------------------------- ataques (públicos para os testes)
func start_rain() -> void:
	_face_target()
	_last_attack = AiState.RAIN_WINDUP
	_set_state(AiState.RAIN_WINDUP, 0.6)
	AudioManager.play(&"pantano_rei_incha", global_position)

func start_teal_orb() -> void:
	_face_target()
	_last_attack = AiState.TEAL_WINDUP
	_set_state(AiState.TEAL_WINDUP, 0.5)

func start_breath() -> void:
	_face_target()
	_last_attack = AiState.BREATH_INHALE
	_breath_pressured = false
	_set_state(AiState.BREATH_INHALE, 1.8 if in_phase3 else 2.0)
	AudioManager.play(&"pantano_inspira", global_position)

func start_root() -> void:
	_face_target()
	_last_attack = AiState.ROOT_HOLD
	if _roots_left <= 0:
		_roots_left = 3 if in_phase3 else 1
	root_pos = target.global_position if target != null else global_position + Vector2(128.0, 0.0)
	root_warning = true
	root_flashing = false
	root_active = false
	_hit_this_attack = false
	_set_state(AiState.ROOT_HOLD, rng.randf_range(0.35, 0.85 if in_phase3 else 1.0))

func start_shake() -> void:
	_last_attack = AiState.SHAKE_WINDUP
	_hit_this_attack = false
	_set_state(AiState.SHAKE_WINDUP, 0.3)

func start_scepter() -> void:
	_face_target()
	_last_attack = AiState.SCEPTER_HOLD
	_scepter_again = false
	_hit_this_attack = false
	parry_posture_ratio = 0.5
	_set_state(AiState.SCEPTER_HOLD, rng.randf_range(0.35, 0.85 if in_phase3 else 1.0))

func start_stomp() -> void:
	_face_target()
	_last_attack = AiState.STOMP_WINDUP
	_hit_this_attack = false
	_set_state(AiState.STOMP_WINDUP, 0.4 if in_phase3 else 0.45)
	AudioManager.play(&"pantano_rei_pisao_aviso", global_position)

func start_jump_to_gallery() -> void:
	_face_target()
	_last_attack = AiState.JUMP_WINDUP
	_hit_this_attack = false
	_jump_target_x = target.global_position.x if target != null else global_position.x + 160.0
	_set_state(AiState.JUMP_WINDUP, 0.42 if in_phase3 else 0.5)

func _pick_next_attack() -> void:
	if target == null:
		_set_state(AiState.IDLE, 0.8)
		return
	var choices: Array[Callable] = []
	if not in_phase2:
		if _last_attack != AiState.RAIN_WINDUP:
			choices.append(start_rain)
		if _last_attack != AiState.TEAL_WINDUP:
			choices.append(start_teal_orb)
		if _last_attack != AiState.ROOT_HOLD or in_phase3:
			choices.append(start_root)
		if _last_attack != AiState.BREATH_INHALE:
			choices.append(start_breath)
	else:
		var dist := absf(target.global_position.x - global_position.x)
		if dist <= 140.0 and _last_attack != AiState.SCEPTER_HOLD:
			choices.append(start_scepter)
			choices.append(start_scepter)
		if dist > 180.0 and _last_attack != AiState.JUMP_WINDUP:
			choices.append(start_jump_to_gallery)
		if dist > 150.0 and _last_attack != AiState.TEAL_WINDUP:
			choices.append(start_teal_orb)
		if _last_attack != AiState.STOMP_WINDUP:
			choices.append(start_stomp)
		if _last_attack != AiState.BREATH_INHALE:
			choices.append(start_breath)
		if _last_attack != AiState.RAIN_WINDUP:
			choices.append(start_rain)
		if in_phase3 and _last_attack != AiState.ROOT_HOLD:
			choices.append(start_root)
	if choices.is_empty():
		start_rain()
	else:
		choices[rng.randi() % choices.size()].call()

func _on_state_timeout() -> void:
	if is_dead or is_stunned:
		return
	match ai_state:
		AiState.IDLE:
			_pick_next_attack()
		AiState.RAIN_WINDUP:
			_spawn_rain()
			_set_state(AiState.RAIN_CAST, 0.45)
		AiState.RAIN_CAST:
			_return_idle()
		AiState.TEAL_WINDUP:
			_spawn_teal_orb()
			_set_state(AiState.TEAL_CAST, 0.45)
		AiState.TEAL_CAST:
			_return_idle()
		AiState.BREATH_INHALE:
			_set_arena_mist(true)
			AudioManager.play(&"pantano_expira", global_position)
			_set_state(AiState.BREATH_EXHALE, 4.5 if in_phase3 else (3.0 if in_phase2 else 4.0))
		AiState.BREATH_EXHALE:
			_set_arena_mist(false)
			_return_idle()
		AiState.ROOT_HOLD:
			root_flashing = true
			AudioManager.play(&"pantano_rei_raiz_lampejo", root_pos)
			_set_state(AiState.ROOT_FLASH, 0.2)
		AiState.ROOT_FLASH:
			root_warning = false
			root_flashing = false
			root_active = true
			root_struck.emit(root_pos)
			AudioManager.play(&"pantano_rei_raiz", root_pos)
			_set_state(AiState.ROOT_STRIKE, 0.28)
		AiState.ROOT_STRIKE:
			root_active = false
			_roots_left -= 1
			if _roots_left > 0 and not is_dead:
				start_root()
			else:
				_return_idle()
		AiState.SHAKE_WINDUP:
			shake_hitbox.monitoring = true
			_set_state(AiState.SHAKE, 0.28)
		AiState.SHAKE:
			shake_hitbox.monitoring = false
			_return_idle()
		AiState.PHASE_CHANGE:
			_darken_arena(false)
			AudioManager.play(&"pantano_rei_incha", global_position)
			_return_idle()
		AiState.RITUAL:
			_finish_ritual()
		AiState.SCEPTER_HOLD:
			AudioManager.play(&"pantano_rei_raiz_lampejo", global_position)
			_set_state(AiState.SCEPTER_FLASH, 0.2)
		AiState.SCEPTER_FLASH:
			_update_scepter_side()
			scepter_hitbox.monitoring = true
			AudioManager.play(&"pantano_rei_cetro", global_position)
			_set_state(AiState.SCEPTER_STRIKE, 0.22)
		AiState.SCEPTER_STRIKE:
			scepter_hitbox.monitoring = false
			if not _scepter_again:
				_scepter_again = true
				_hit_this_attack = false
				_set_state(AiState.SCEPTER_HOLD, 0.28 if in_phase3 else 0.35)
			elif in_phase3:
				_scepter_again = false
				start_stomp() # Fase 3: fecha o combo do cetro com pisão e onda expansiva
			else:
				_scepter_again = false
				_return_idle()
		AiState.STOMP_WINDUP:
			stomp_hitbox.monitoring = true
			AudioManager.play(&"pantano_rei_pisao", global_position)
			_set_state(AiState.STOMP_IMPACT, 0.25)
		AiState.STOMP_IMPACT:
			stomp_hitbox.monitoring = false
			_spawn_wave(global_position)
			_set_state(AiState.STOMP_RECOVER, 0.55 if in_phase3 else 0.85)
		AiState.STOMP_RECOVER:
			_return_idle()
		AiState.JUMP_WINDUP:
			velocity.y = -540.0
			_set_state(AiState.JUMP_AIR, 2.0)
		AiState.JUMP_AIR:
			_return_idle()

func _return_idle() -> void:
	var idle := idle_time_p1
	if in_phase3:
		idle = idle_time_p3
	elif in_phase2:
		idle = idle_time_p2
	_set_state(AiState.IDLE, idle)

func _set_state(next: AiState, duration: float) -> void:
	ai_state = next
	if duration > 0.0:
		state_timer.start(duration)
	else:
		state_timer.stop()
	ai_state_changed.emit(ai_state)

func _spawn_rain() -> void:
	if get_parent() == null:
		return
	var base_target := target.global_position if target != null else global_position + Vector2(220.0, 0.0)
	var offsets: Array = [-96.0, 0.0, 96.0] if (not in_phase2 or in_phase3) else [-56.0, 56.0]
	var origin := global_position + Vector2(facing_direction * 20.0, -76.0)
	AudioManager.play(&"pantano_rei_chuva", origin)
	for off: float in offsets:
		var cuspe := PantanoCuspe.new()
		cuspe.damage = CombatCalculator.enemy_damage(tier, threat, RAIN_WEIGHT)
		cuspe.pool_damage = 22
		cuspe.pool_time = 3.0
		cuspe.launch(get_parent(), origin, base_target + Vector2(off, 0.0), 0.72)
	# Fase 3: a chuva também cai na galeria, se o jogador estiver no alto.
	if in_phase3 and target != null and target.global_position.y < global_position.y - 48.0:
		var high := PantanoCuspe.new()
		high.damage = CombatCalculator.enemy_damage(tier, threat, RAIN_WEIGHT)
		high.pool_damage = 22
		high.pool_time = 2.4
		high.launch(get_parent(), origin, target.global_position, 0.68)

func _spawn_teal_orb() -> void:
	_fire_single_teal_orb()
	if in_phase3 and not is_dead:
		get_tree().create_timer(0.28).timeout.connect(func() -> void:
			if is_instance_valid(self) and not is_dead and not is_stunned:
				_fire_single_teal_orb())

func _fire_single_teal_orb() -> void:
	if get_parent() == null:
		return
	var orb := PantanoEsporo.new()
	orb.damage = CombatCalculator.enemy_damage(tier, threat, TEAL_WEIGHT)
	var origin := global_position + Vector2(facing_direction * 28.0, -52.0)
	var goal := target.global_position + Vector2(0.0, -24.0) if target != null else origin + Vector2(200.0, 0.0)
	orb.launch(get_parent(), origin, goal, self)
	AudioManager.play(&"pantano_rei_esporo", origin)
	teal_orb_spawned.emit(orb)

func _spawn_wave(origin: Vector2) -> void:
	wave_active = true
	wave_origin = origin
	wave_radius = 28.0
	wave_timer = 0.88 if in_phase3 else 0.72
	_wave_hit_done = false
	stomp_wave_spawned.emit(origin)

func _update_wave(delta: float) -> void:
	if not wave_active:
		return
	wave_timer -= delta
	wave_radius += (380.0 if in_phase3 else 310.0) * delta
	if not _wave_hit_done and target != null:
		var dx := absf(target.global_position.x - wave_origin.x)
		var dy := wave_origin.y - target.global_position.y
		if absf(dx - wave_radius) <= 32.0 and dy >= -16.0 and dy <= 34.0:
			_wave_hit_done = true
			var w := STOMP_WEIGHT if ai_state != AiState.JUMP_AIR else JUMP_WEIGHT
			target.hurt_box.take_damage(CombatCalculator.enemy_damage(tier, threat, w), wave_origin)
	if wave_timer <= 0.0:
		wave_active = false

func _on_scepter_hit(area: Area2D) -> void:
	if _hit_this_attack or not area is HurtBox:
		return
	_hit_this_attack = true
	var hb := area as HurtBox
	parry_posture_ratio = 0.5
	if hb.try_parry(self):
		receive_parry()
		scepter_hitbox.monitoring = false
		return
	hb.take_damage(CombatCalculator.enemy_damage(tier, threat, SCEPTER_WEIGHT), global_position)

func _on_shake_hit(area: Area2D) -> void:
	if _hit_this_attack or not area is HurtBox:
		return
	_hit_this_attack = true
	(area as HurtBox).take_damage(CombatCalculator.enemy_damage(tier, threat, SHAKE_WEIGHT), global_position)

func _on_stomp_hit(area: Area2D) -> void:
	if _hit_this_attack or not area is HurtBox:
		return
	_hit_this_attack = true
	(area as HurtBox).take_damage(CombatCalculator.enemy_damage(tier, threat, STOMP_WEIGHT), global_position)

func _face_target() -> void:
	if target == null:
		return
	var d := 1 if target.global_position.x >= global_position.x else -1
	if d != facing_direction:
		facing_direction = d
		_update_scepter_side()

func _update_scepter_side() -> void:
	scepter_shape.position = Vector2(_scepter_offset.x * facing_direction, _scepter_offset.y)

func _disable_all_hitboxes() -> void:
	scepter_hitbox.monitoring = false
	shake_hitbox.monitoring = false
	stomp_hitbox.monitoring = false

func _set_gate(closed: bool) -> void:
	if gate_path.is_empty():
		return
	var gate := get_node_or_null(gate_path)
	if gate == null:
		return
	if gate.has_method("set_closed"):
		gate.call("set_closed", closed)
	else:
		gate.visible = true
		var sprite := gate.get_node_or_null("Sprite2D") as Sprite2D
		if sprite != null:
			var art := "pantano_portao.png" if closed else "pantano_portao_aberto.png"
			sprite.texture = load("res://assets/sprites/world/pantano/" + art)
		for c in gate.get_children():
			if c is CollisionShape2D:
				(c as CollisionShape2D).set_deferred("disabled", not closed)

func _crack_throne() -> void:
	if throne_path.is_empty():
		return
	var throne := get_node_or_null(throne_path) as Sprite2D
	if throne != null:
		throne.texture = load("res://assets/sprites/world/pantano/pantano_trono_rachado.png")

func _set_arena_mist(active: bool) -> void:
	if arena_mist_path.is_empty():
		return
	var mist := get_node_or_null(arena_mist_path)
	if mist != null and mist.has_method("set_boss_active"):
		mist.call("set_boss_active", active)

func _on_hurt(amount: int, source_position: Vector2) -> void:
	var ritual_was_on := ai_state == AiState.RITUAL
	if not in_phase2 and _throne_open <= 0.0:
		amount = maxi(1, int(round(amount * 0.5)))
	if ai_state == AiState.BREATH_EXHALE:
		amount = maxi(1, int(round(amount * 0.35)))
	super._on_hurt(amount, source_position)
	_note_repeat()
	if ritual_was_on and not is_dead:
		_interrupt_ritual()

func _note_repeat() -> void:
	var player := GameManager.current_player()
	if player == null or player.combat == null:
		return
	var dir := int(player.combat.attack_direction.x) + int(player.combat.attack_direction.y) * 3
	if dir == _repeat_dir:
		_repeat_count += 1
	else:
		_repeat_dir = dir
		_repeat_count = 1
	if _repeat_count >= 3 and ai_state == AiState.IDLE and not is_dead and not in_mercy:
		_repeat_count = 0
		start_root()

func _start_ritual(which: int) -> void:
	_pending_ritual = 0
	_disable_all_hitboxes()
	_set_arena_mist(false)
	velocity.x = 0.0
	AreaTitle.show_title(self, "Ele chama a aula", "o ritual só fecha se ninguém cortar")
	AudioManager.play(&"pantano_rei_incha", global_position)
	_ritual_spit = 0.2
	_ritual_next = which
	_set_state(AiState.RITUAL, 3.2)

func _interrupt_ritual() -> void:
	var which := _ritual_next
	_ritual_next = 0
	_ritual_cut = true
	state_timer.stop()
	if which == 3:
		_begin_phase3()
	else:
		_begin_phase2()

func _finish_ritual() -> void:
	var which := _ritual_next
	_ritual_next = 0
	# A cura só fecha com o jogador no chão. Na galeria, o ritual falha sozinho.
	if target != null and target.is_on_floor() and target.global_position.y >= global_position.y - 40.0:
		current_hp = mini(max_hp, current_hp + int(round(max_hp * 0.08)))
		health_changed.emit(current_hp, max_hp)
	if which == 3:
		_begin_phase3()
	else:
		_begin_phase2()

func _ritual_wall_spit() -> void:
	if get_parent() == null or target == null:
		return
	for side: float in [-1.0, 1.0]:
		var cuspe := PantanoCuspe.new()
		cuspe.damage = CombatCalculator.enemy_damage(tier, threat, RAIN_WEIGHT)
		cuspe.pool_damage = 22
		cuspe.pool_time = 2.0
		var origin := global_position + Vector2(side * 280.0, -40.0)
		cuspe.launch(get_parent(), origin, target.global_position, 0.8)
	AudioManager.play(&"pantano_fungo_cuspe", global_position, -4.0)

func _drag_player(delta: float) -> void:
	if target == null or not target.is_on_floor():
		return
	if ai_state != AiState.BREATH_INHALE and ai_state != AiState.RITUAL:
		return
	var pull := signf(global_position.x - target.global_position.x) * 70.0 * delta
	target.global_position.x += pull

func _make_throne_root() -> void:
	var root := Area2D.new()
	root.name = "RaizDoTrono"
	root.collision_layer = 8
	root.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(36, 28)
	shape.shape = rect
	shape.position = Vector2(28, -16)
	root.add_child(shape)
	add_child(root)
	root.area_entered.connect(_on_throne_root_hit)

func _on_throne_root_hit(area: Area2D) -> void:
	if in_phase2 or is_dead:
		return
	if area.get_parent() is Player or (area.owner is Player):
		_throne_open = 3.5
		AudioManager.play(&"pantano_rei_raiz", global_position, -6.0)

func _drop_gallery() -> void:
	if _gallery_dropped or get_parent() == null:
		return
	_gallery_dropped = true
	var room := get_parent().get_parent()
	if room == null:
		return
	for node in room.find_children("*", "StaticBody2D", true, false):
		var body := node as StaticBody2D
		if body == null or body == self:
			continue
			pass
	# As galerias são o próprio terreno. A do meio, cols 22–29, cai na fase 2.
	var terrain := room.get_node_or_null("Terrain") as TileMapLayer
	if terrain == null:
		return
	for c in range(22, 30):
		terrain.erase_cell(Vector2i(c, 13))
	AudioManager.play(&"queda_cristal_fall", global_position)

func _raise_mist() -> void:
	if arena_mist_path.is_empty():
		return
	var mist := get_node_or_null(arena_mist_path)
	if mist != null and mist.has_method("set_height_tiles"):
		mist.call("set_height_tiles", 3)

func _darken_arena(on: bool) -> void:
	var room := get_parent().get_parent() if get_parent() != null else null
	if room == null:
		return
	var shade := room.get_node_or_null("EscuroDaFase") as CanvasModulate
	if shade == null:
		shade = CanvasModulate.new()
		shade.name = "EscuroDaFase"
		room.add_child(shade)
	shade.color = Color(0.45, 0.5, 0.48) if on else Color.WHITE

func _on_died() -> void:
	_disable_all_hitboxes()
	_set_arena_mist(false)
	root_warning = false
	root_flashing = false
	root_active = false
	wave_active = false
	GameManager.set_flag(DEFEATED_FLAG)
	var breath := PantanoBreath.of(self)
	if breath != null:
		breath.stop()
	else:
		GameManager.set_flag(PantanoBreath.STOP_FLAG)
	_set_gate(false)
	_crack_throne()
	AudioManager.resume_area_music(1.5)
	super._on_died()
