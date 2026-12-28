extends EnemyBase
class_name PantanoSapo

## Sapo Saltador (Pântano da Podridão): bicho do brejo, gordo de esporos. Salta em arco e agarra com a língua.
## Resposta principal: SAIR DE PERTO (dash para trás, pular por cima); bater na língua presa; pogo no salto.
## Números: docs/01_game_design/inimigos_pantano.md (2).
## - Parado entre ações `rest_min`–`rest_max` s (sorteado; o aviso é sempre o mesmo).
## - Salto (laranja no pouso): agacha `crouch_time` s (som pantano_sapo_agacha) e salta na direção do jogador, até
##   `jump_max_x` px na horizontal e `jump_height` de altura. Cair EM CIMA do jogador machuca (LandHitbox, só na
##   descida). Nunca pousa no lodo nem num buraco: escolhe outro ponto ou não salta.
## - No ar não se defende: o golpe de CIMA (pogo) dá o dano todo e, no pouso, ele fica desequilibrado `offbalance_time` s.
## - Língua (agarrão, laranja, NÃO aparável): com o jogador a até `tongue_range` px na frente, o papo incha
##   `sac_time` s (som pantano_sapo_papo) e a língua sai reta. Pegou: dano, puxa e PRENDE o jogador `grab_time` s.
##   Errou: a língua fica presa no chão `stuck_time` s; golpe na língua (TongueHurtBox) tira o dobro de postura.
## Visual: PantanoSapoVisuals. Nós extras: DetectionArea, LandHitbox, TongueHitbox, TongueHurtBox, StateTimer.

signal ai_state_changed(state: AiState)
## A língua pegou (true) ou errou (false). Para testes.
signal tongue_resolved(caught: bool)

enum AiState { IDLE, CROUCH, JUMP, LAND, SAC, TONGUE, GRAB, STUCK, OFFBALANCE }

@export var rest_min: float = 0.8
@export var rest_max: float = 1.4
@export var crouch_time: float = 0.35
@export var jump_max_x: float = 192.0
@export var jump_height: float = 96.0
@export var land_time: float = 0.3
@export var offbalance_time: float = 0.6
@export var sac_time: float = 0.35
@export var tongue_time: float = 0.14
@export var tongue_range: float = 96.0
@export var grab_time: float = 0.8
@export var stuck_time: float = 1.0
## Pesos (DifficultyTiers 4.6): língua 1,0 (77 na F2); pouso 0,8 (61).
const TONGUE_WEIGHT := 1.0
const LAND_WEIGHT := 0.8
## A língua sai da boca (virado para a direita).
const MOUTH := Vector2(20, -16)
## Distância do jogador ao sapo no agarrão (px).
const GRAB_HOLD := 30.0

@onready var detection_area: Area2D = $DetectionArea
@onready var land_hitbox: Area2D = $LandHitbox
@onready var tongue_hitbox: Area2D = $TongueHitbox
@onready var tongue_shape: CollisionShape2D = $TongueHitbox/CollisionShape2D
@onready var tongue_hurt_box: HurtBox = $TongueHurtBox
@onready var tongue_hurt_shape: CollisionShape2D = $TongueHurtBox/CollisionShape2D
@onready var state_timer: Timer = $StateTimer

var ai_state: AiState = AiState.IDLE
var target: Player = null
## Comprimento atual da língua (px, a partir da boca), para o visual.
var tongue_length: float = 0.0
var _rest_timer: float = 0.0
var _pogoed: bool = false
var _held: Player = null

func _ready() -> void:
	super._ready()
	tier = DifficultyTiers.Tier.F2
	state_sounds = { AiState.CROUCH: &"pantano_sapo_agacha", AiState.SAC: &"pantano_sapo_papo",
		AiState.TONGUE: &"pantano_sapo_lingua" }
	detection_area.body_entered.connect(func(b: Node2D) -> void: if b is Player: target = b as Player)
	detection_area.body_exited.connect(func(b: Node2D) -> void: if b == target: target = null)
	land_hitbox.monitoring = false
	tongue_hitbox.monitoring = false
	tongue_hurt_box.set_deferred("monitorable", false)
	land_hitbox.area_entered.connect(func(a: Area2D) -> void: strike(a, CombatCalculator.enemy_damage(tier, threat, LAND_WEIGHT), false))
	tongue_hitbox.area_entered.connect(_on_tongue_area_entered)
	tongue_hurt_box.hit.connect(_on_tongue_hit)
	state_timer.timeout.connect(_on_state_timer_timeout)
	_rest_timer = randf_range(rest_min, rest_max)
	if visual.has_method("setup"):
		visual.call("setup", self)
	_on_facing_changed()

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if is_dead:
		return
	if ai_state == AiState.JUMP:
		land_hitbox.monitoring = velocity.y > 0.0
		if is_on_floor() and velocity.y >= 0.0:
			_land()
	if ai_state == AiState.TONGUE:
		tongue_length = minf(tongue_length + tongue_range / tongue_time * delta, tongue_range)
		_place_tongue(tongue_length)
	if _held != null:
		_held.global_position = _held.global_position.lerp(
			Vector2(global_position.x + facing_direction * GRAB_HOLD, _held.global_position.y), minf(delta * 14.0, 1.0))

func _ai_process(delta: float) -> void:
	if ai_state == AiState.JUMP:
		return # o arco segue sozinho
	velocity.x = 0.0
	# Depois do Rei, a Margem e o Charco ficam quietos: o sapo não salta.
	if GameManager.has_flag("pantano_respiracao_parada") and _quiet_room():
		return
	if ai_state != AiState.IDLE or target == null:
		return
	var to := target.global_position - global_position
	set_facing(1 if to.x > 0.0 else -1)
	_rest_timer -= delta
	if _rest_timer > 0.0:
		return
	_rest_timer = randf_range(rest_min, rest_max)
	if absf(to.x) <= tongue_range + 8.0 and absf(to.y) < 40.0:
		_start(AiState.SAC, sac_time)
	elif _jump_target(to.x) != INF:
		_start(AiState.CROUCH, crouch_time)

## Onde pousar (deslocamento x) indo na direção `dx`: o mais perto do jogador sem lodo nem buraco; INF = nenhum.
func _jump_target(dx: float) -> float:
	var want := clampf(dx, -jump_max_x, jump_max_x)
	var sign_x := signf(want) if want != 0.0 else float(facing_direction)
	var step := 16.0 * sign_x
	var x := want
	while absf(x) >= 32.0:
		if _safe_landing(x):
			return x
		x -= step
	return INF

## Há chão firme em `dx` (sem lodo, perto da altura atual) e o corpo cabe lá?
func _safe_landing(dx: float) -> bool:
	var spot := global_position + Vector2(dx, 0)
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(spot + Vector2(0, -jump_height), spot + Vector2(0, 40), 16)
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return false
	var ground: Vector2 = hit["position"]
	for mud in get_tree().get_nodes_in_group(&"pantano_mud"):
		var m := mud as Node2D
		if m != null and m.has_method("covers_x") and bool(m.call("covers_x", ground.x, 40.0)):
			return false
	return not test_move(Transform2D(0.0, ground + Vector2(0, -2)), Vector2.ZERO)

func _jump() -> void:
	var dx := _jump_target(target.global_position.x - global_position.x if target != null else facing_direction * 64.0)
	if dx == INF:
		_set_state(AiState.IDLE)
		return
	var vy := -sqrt(2.0 * gravity * jump_height)
	var flight := 2.0 * -vy / gravity
	velocity = Vector2(dx / flight, vy)
	_pogoed = false
	_set_state(AiState.JUMP)
	AudioManager.play(&"pantano_sapo_salto", global_position)

func _land() -> void:
	velocity.x = 0.0
	land_hitbox.set_deferred("monitoring", false)
	AudioManager.play(&"pantano_sapo_pouso", global_position)
	GameFeel.shake(2.0, 0.12)
	if _pogoed:
		_start(AiState.OFFBALANCE, offbalance_time)
	else:
		_start(AiState.LAND, land_time)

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
		AiState.CROUCH:
			_jump()
		AiState.SAC:
			tongue_length = 0.0
			tongue_hitbox.monitoring = true
			_start(AiState.TONGUE, tongue_time)
		AiState.TONGUE:
			tongue_hitbox.set_deferred("monitoring", false)
			tongue_resolved.emit(false)
			tongue_hurt_box.set_deferred("monitorable", true)
			_start(AiState.STUCK, stuck_time)
		AiState.GRAB:
			_release()
			_back_to_idle()
		AiState.STUCK:
			_retract()
			_back_to_idle()
		AiState.LAND, AiState.OFFBALANCE:
			_back_to_idle()

func _back_to_idle() -> void:
	_rest_timer = randf_range(rest_min, rest_max)
	_set_state(AiState.IDLE)

func _place_tongue(length: float) -> void:
	tongue_shape.position = Vector2((MOUTH.x + length * 0.5) * facing_direction, MOUTH.y)
	(tongue_shape.shape as RectangleShape2D).size = Vector2(maxf(length, 4.0), 12.0)
	tongue_hurt_shape.position = Vector2((MOUTH.x + length * 0.5) * facing_direction, -6.0)
	(tongue_hurt_shape.shape as RectangleShape2D).size = Vector2(maxf(length, 4.0), 14.0)

## Língua pegou: dano (agarrão: não aparável), puxa e prende.
func _on_tongue_area_entered(area: Area2D) -> void:
	if ai_state != AiState.TONGUE or not area is HurtBox:
		return
	tongue_hitbox.set_deferred("monitoring", false)
	strike(area, CombatCalculator.enemy_damage(tier, threat, TONGUE_WEIGHT), false)
	var p := area.get_parent() as Player
	tongue_resolved.emit(true)
	if p != null and not p.is_dead:
		_held = p
		p.transition.hold()
	_start(AiState.GRAB, grab_time)

func _release() -> void:
	if _held != null and is_instance_valid(_held):
		_held.transition.release()
	_held = null
	tongue_length = 0.0

func _retract() -> void:
	tongue_hurt_box.set_deferred("monitorable", false)
	tongue_length = 0.0

## Golpe na língua presa: dano normal, postura em dobro.
func _on_tongue_hit(parts: Dictionary, source_position: Vector2, posture_damage: float, heavy: bool) -> void:
	if ai_state != AiState.STUCK:
		return
	_on_hit(parts, source_position, posture_damage * 2.0, heavy)

## No ar: golpe de cima (pogo) marca o desequilíbrio do pouso.
func _on_hit(parts: Dictionary, source_position: Vector2, posture_damage: float, heavy: bool) -> void:
	if ai_state == AiState.JUMP and source_position != Vector2.INF and source_position.y < global_position.y - 20.0:
		_pogoed = true
	super._on_hit(parts, source_position, posture_damage, heavy)

## Recuo só parado no chão (no ar ou agarrando, segue o que fazia).
func _apply_knockback(source_position: Vector2) -> void:
	if ai_state in [AiState.IDLE, AiState.LAND]:
		super._apply_knockback(source_position)

func _on_facing_changed() -> void:
	_place_tongue(tongue_length)
	land_hitbox.position.x = 0.0

func _cancel() -> void:
	state_timer.stop()
	_release()
	_retract()
	tongue_hitbox.set_deferred("monitoring", false)
	land_hitbox.set_deferred("monitoring", false)

func _on_stunned() -> void:
	_cancel()
	velocity.x = 0.0
	_set_state(AiState.IDLE)

func _on_stun_ended() -> void:
	_back_to_idle()

func _quiet_room() -> bool:
	var scene := get_tree().current_scene
	if scene == null:
		return false
	var file := scene.scene_file_path
	return file.contains("pantano_01_margem") or file.contains("pantano_02_charco")

func _on_died() -> void:
	_cancel()
