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

@export var walk_speed: float = 55.0
@export var walk_speed_p3: float = 90.0
@export var idle_time_p1: float = 1.2
@export var idle_time_p2: float = 0.9
@export var idle_time_p3: float = 0.55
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

## Onda de esporos do Pisão / Salto (para visual e dano temporário).
var wave_active: bool = false
var wave_origin: Vector2 = Vector2.ZERO
var wave_timer: float = 0.0
var _wave_hit_done: bool = false

var _close_time: float = 0.0
var _gallery_time: float = 0.0
var _last_attack: AiState = AiState.IDLE
var _hit_this_attack: bool = false
var _scepter_offset: Vector2
var _jump_target_x: float = 0.0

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

func _on_health_changed(current: int, maximum: int) -> void:
	if is_dead or current <= 0 or maximum <= 0:
		return
	var ratio := float(current) / float(maximum)
	if not in_phase2 and ratio <= phase2_ratio:
		_begin_phase2()
	elif in_phase2 and not in_phase3 and ratio <= phase3_ratio and ai_state != AiState.PHASE_CHANGE:
		_begin_phase3()

func _begin_phase2() -> void:
	in_phase2 = true
	_disable_all_hitboxes()
	_set_arena_mist(false)
	root_warning = false
	root_flashing = false
	root_active = false
	_crack_throne()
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
	_set_state(AiState.PHASE_CHANGE, 1.2)
	AudioManager.play(&"pantano_rei_fase", global_position)
	phase_changed.emit()

func _ignores_hits() -> bool:
	return in_mercy or ai_state == AiState.PHASE_CHANGE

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
	_set_state(AiState.BREATH_INHALE, 2.0)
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
	_set_state(AiState.ROOT_HOLD, rng.randf_range(0.4, 1.0))

func start_shake() -> void:
	_last_attack = AiState.SHAKE_WINDUP
	_hit_this_attack = false
	_set_state(AiState.SHAKE_WINDUP, 0.3)

func start_scepter() -> void:
	_face_target()
	_last_attack = AiState.SCEPTER_HOLD
	_hit_this_attack = false
	parry_posture_ratio = 0.5
	_set_state(AiState.SCEPTER_HOLD, rng.randf_range(0.4, 1.1))

func start_stomp() -> void:
	_face_target()
	_last_attack = AiState.STOMP_WINDUP
	_hit_this_attack = false
	_set_state(AiState.STOMP_WINDUP, 0.45)
	AudioManager.play(&"pantano_rei_pisao_aviso", global_position)

func start_jump_to_gallery() -> void:
	_face_target()
	_last_attack = AiState.JUMP_WINDUP
	_hit_this_attack = false
	_jump_target_x = target.global_position.x if target != null else global_position.x + 160.0
	_set_state(AiState.JUMP_WINDUP, 0.5)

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
		if dist <= 130.0 and _last_attack != AiState.SCEPTER_HOLD:
			choices.append(start_scepter)
		if _last_attack != AiState.STOMP_WINDUP:
			choices.append(start_stomp)
		if _last_attack != AiState.SCEPTER_HOLD:
			choices.append(start_scepter)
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
			_return_idle()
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
			_return_idle()
		AiState.STOMP_WINDUP:
			stomp_hitbox.monitoring = true
			AudioManager.play(&"pantano_rei_pisao", global_position)
			_set_state(AiState.STOMP_IMPACT, 0.25)
		AiState.STOMP_IMPACT:
			stomp_hitbox.monitoring = false
			_spawn_wave(global_position)
			_set_state(AiState.STOMP_RECOVER, 1.2)
		AiState.STOMP_RECOVER:
			_return_idle()
		AiState.JUMP_WINDUP:
			velocity.y = -520.0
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
	var offsets: Array = [0.0] if in_phase2 else [-96.0, 0.0, 96.0]
	var origin := global_position + Vector2(facing_direction * 20.0, -76.0)
	AudioManager.play(&"pantano_rei_chuva", origin)
	for off: float in offsets:
		var cuspe := PantanoCuspe.new()
		cuspe.damage = CombatCalculator.enemy_damage(tier, threat, RAIN_WEIGHT)
		cuspe.pool_damage = 22
		cuspe.pool_time = 3.0
		cuspe.launch(get_parent(), origin, base_target + Vector2(off, 0.0), 0.75)

func _spawn_teal_orb() -> void:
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
	wave_timer = 0.35
	_wave_hit_done = false
	stomp_wave_spawned.emit(origin)

func _update_wave(delta: float) -> void:
	if not wave_active:
		return
	wave_timer -= delta
	if not _wave_hit_done and target != null:
		var dx := absf(target.global_position.x - wave_origin.x)
		var dy := wave_origin.y - target.global_position.y
		if dx <= 96.0 and dy >= -16.0 and dy <= 34.0:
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
