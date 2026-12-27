extends EnemyBase
class_name PantanoLibelula

## Libélula do Brejo (Pântano da Podridão): inseto grande, não foi aluno. Voa acima da água e do lodo.
## Comum da F2: mergulho 77 (peso 1,0). Aviso: 0,5 s, brilho laranja, som próprio. As asas continuam batendo.
## O mergulho não se apara: sair da linha. No ar, o golpe de cima (pogo) acerta.
## Primeiro encontro: uma só, no Charco (M2), à vista antes de chegar perto.
## Visual: PantanoLibelulaVisuals (folha `pantano_libelula.png`; sem ela, silhueta em código).
## O voo tem inércia: a velocidade não salta, a curva desacelera na volta e o mergulho sai e volta em arco.

signal ai_state_changed(state: AiState)

enum AiState { HOVER, WINDUP, DIVE, RECOVER }

@export var hover_speed: float = 132.0
@export var hover_height: float = 78.0
@export var windup_time: float = 0.5
@export var dive_speed: float = 340.0
@export var dive_time: float = 0.7
@export var recover_time: float = 0.8
@export var aggro_range: float = 320.0
## Quanto ela anda para cada lado do ponto onde nasceu, mesmo sem ver o jogador.
@export var patrol_radius: float = 128.0
## Peso do mergulho: 1,0 de um comum (77 na F2).
const DIVE_WEIGHT := 1.0
## Queda na morte, como a Mariposa: o corpo não fica parado no ar.
const DEATH_GRAVITY := 640.0
## Aceleração do passeio e da caça (px/s²). Baixa o bastante para a curva parecer voo, não teleporte.
const PATROL_ACCEL := 340.0
const HUNT_ACCEL := 480.0
## A mira acompanha o jogador até faltar este tempo. Depois a linha do mergulho trava.
const AIM_LOCK := 0.12

@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var state_timer: Timer = $StateTimer
@onready var detection_area: Area2D = $DetectionArea

var ai_state: AiState = AiState.HOVER
var target: Player = null
var dive_dir: Vector2 = Vector2.RIGHT
var _home: Vector2 = Vector2.ZERO
var _hit_this_dive: bool = false
var _patrol_t: float = 0.0
var _dive_age: float = 0.0
var _dive_frames: int = 0
var _recover_age: float = 0.0
## 0 = passeio em volta de casa. 1 = círculo acima do jogador. Sobe e desce aos poucos.
var _hunt: float = 0.0
var _face_hold: float = 0.0

func _ready() -> void:
	super._ready()
	tier = DifficultyTiers.Tier.F2
	threat = DifficultyTiers.Threat.COMMON
	gravity = 0.0
	immune_to_hazards = true
	mercy_kind = &"mariposa"
	mercy_height = -28.0
	_home = global_position
	_patrol_t = randf() * TAU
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
		return
	var want_hunt := 1.0 if target != null and not target.is_dead else 0.0
	_hunt = move_toward(_hunt, want_hunt, delta / 0.55)
	match ai_state:
		AiState.HOVER:
			_follow_curve(delta, PATROL_ACCEL if _hunt < 0.5 else HUNT_ACCEL)
			if target != null and global_position.distance_to(target.global_position) <= aggro_range:
				_start_windup()
		AiState.WINDUP:
			_windup_flight(delta)
		AiState.DIVE:
			_dive_flight(delta)
		AiState.RECOVER:
			_recover_flight(delta)

## No aviso ela não freia de uma vez: perde velocidade e continua pairando, mirando.
func _windup_flight(delta: float) -> void:
	_patrol_t += delta
	_aim_windup()
	var hover := Vector2(sin(_patrol_t * 4.6) * 26.0, cos(_patrol_t * 5.4) * 14.0)
	hover -= dive_dir * 18.0
	velocity = velocity.move_toward(hover, 300.0 * delta)
	_lift_off_floor()
	_face_target()

## O mergulho ganha velocidade em arco curto e acaba se bater de frente ou chegar no chão/lodo.
func _dive_flight(delta: float) -> void:
	_dive_frames += 1
	if _dive_frames > 2 and _should_pull_up():
		_begin_recover()
		return
	_dive_age += delta
	var ramp := clampf(_dive_age / 0.14, 0.0, 1.0)
	ramp = ramp * ramp * (3.0 - 2.0 * ramp)
	var want := dive_dir * dive_speed * ramp
	velocity = velocity.move_toward(want, 1500.0 * delta)

## Depois do mergulho ela sobe em arco e só então volta a circular.
func _recover_flight(delta: float) -> void:
	_recover_age += delta
	if _recover_age < 0.32:
		var side := float(facing_direction)
		var lift := Vector2(side * 0.62, -1.0).normalized()
		velocity = velocity.move_toward(lift * hover_speed, 720.0 * delta)
		_lift_off_floor()
		return
	_follow_curve(delta, HUNT_ACCEL)

## Segue a curva um pouco à frente. Na volta fechada ela reduz, e a velocidade chega pela aceleração.
func _follow_curve(delta: float, accel: float) -> void:
	_patrol_t += delta
	var goal := _point_at(_patrol_t)
	var ahead := _point_at(_patrol_t + 0.14)
	var tangent := ahead - goal
	if tangent.length() < 0.01:
		tangent = Vector2(float(facing_direction), 0.0)
	else:
		tangent = tangent.normalized()
	var farther := _point_at(_patrol_t + 0.28) - ahead
	var bend := 0.0
	if farther.length() > 0.01:
		bend = absf(tangent.angle_to(farther.normalized()))
	var pace := hover_speed * lerpf(1.0, 0.64, clampf(bend / 0.65, 0.0, 1.0))
	var want := tangent * pace + (goal - global_position) * 1.6
	want = want.limit_length(hover_speed)
	velocity = velocity.move_toward(want, accel * delta)
	_lift_off_floor()
	if _hunt > 0.55:
		_face_target()
	else:
		_face_flight(delta)

## Sem jogador: um oito em volta de casa. Com jogador: um círculo acima dele.
## Os dois se misturam enquanto ela passa a caçar, para a curva não saltar.
func _point_at(t: float) -> Vector2:
	var patrol := _home + Vector2(sin(t * 0.74) * patrol_radius, sin(t * 1.48) * 26.0)
	if _hunt <= 0.001 or target == null or target.is_dead:
		return patrol
	var sway := sin(t * 2.05) * 16.0
	var circle := target.global_position + Vector2(cos(t * 1.02) * 108.0, -hover_height + sway)
	var blend := _hunt * _hunt * (3.0 - 2.0 * _hunt)
	return patrol.lerp(circle, blend)

func _face_target() -> void:
	if target == null:
		return
	set_facing(1 if target.global_position.x >= global_position.x else -1)
	_update_hitbox_side()

## Vira só depois de um instante no novo sentido, para não piscar no meio da curva.
func _face_flight(delta: float) -> void:
	if absf(velocity.x) < 26.0:
		_face_hold = 0.0
		return
	var want := 1 if velocity.x > 0.0 else -1
	if want == facing_direction:
		_face_hold = 0.0
		return
	_face_hold += delta
	if _face_hold >= 0.1:
		set_facing(want)
		_face_hold = 0.0

func _update_hitbox_side() -> void:
	attack_shape.position.x = absf(attack_shape.position.x) * float(facing_direction)

func _on_facing_changed() -> void:
	_update_hitbox_side()

func _start_windup() -> void:
	if target == null:
		return
	_face_target()
	_aim_windup()
	_hit_this_dive = false
	AudioManager.play(&"pantano_libelula_aviso", global_position)
	_set_state(AiState.WINDUP, windup_time)

## Mira no jogador até a trava. O brilho laranja nos olhos continua sendo o sinal.
func _aim_windup() -> void:
	if target == null or target.is_dead:
		return
	if ai_state == AiState.WINDUP and state_timer.time_left <= AIM_LOCK:
		return
	var aim := target.global_position + Vector2(0.0, -8.0) - global_position
	if aim.length() < 1.0:
		dive_dir = Vector2(float(facing_direction), 0.4).normalized()
	else:
		dive_dir = aim.normalized()
	_face_target()

func _on_state_timeout() -> void:
	if is_dead or is_stunned:
		return
	match ai_state:
		AiState.WINDUP:
			attack_hitbox.monitoring = true
			_dive_age = 0.0
			_dive_frames = 0
			AudioManager.play(&"pantano_libelula_mergulho", global_position)
			_set_state(AiState.DIVE, dive_time)
		AiState.DIVE:
			_begin_recover()
		AiState.RECOVER:
			_set_state(AiState.HOVER, 0.0)

func _begin_recover() -> void:
	if ai_state == AiState.RECOVER:
		return
	attack_hitbox.monitoring = false
	_recover_age = 0.0
	# Corta a descida na hora: senão a inércia ainda enfia o corpo no lodo.
	if velocity.y > 0.0:
		velocity.y = -40.0
	_set_state(AiState.RECOVER, recover_time)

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
		_recover_age = 0.0
		_set_state(AiState.RECOVER, recover_time)

func _on_died() -> void:
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	gravity = DEATH_GRAVITY

## Chão sólido à frente do mergulho, ou lodo logo abaixo: ela sobe em vez de atravessar.
func _should_pull_up() -> bool:
	if _hit_head_on():
		return true
	var gap := _solid_gap()
	if gap >= 0.0 and gap < 18.0 and velocity.y > 30.0:
		return true
	# O jogador fica uns 28 px acima do lodo. Sobe antes da superfície, depois de já ter descido até ele.
	for node in get_tree().get_nodes_in_group(&"pantano_mud"):
		var mud := node as Node2D
		if mud != null and mud.has_method("covers_x") and bool(mud.call("covers_x", global_position.x)):
			if global_position.y > mud.global_position.y - 22.0:
				return true
	return false

## Bateu de frente no passo anterior. Raspar de lado não encerra o mergulho.
func _hit_head_on() -> bool:
	for i in get_slide_collision_count():
		if get_slide_collision(i).get_normal().dot(dive_dir) < -0.45:
			return true
	return false

## Distância do pé do corpo até o chão sólido. -1 se não há chão perto.
func _solid_gap() -> float:
	var space := get_world_2d().direct_space_state
	var from := global_position + Vector2(0.0, -17.0)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0.0, 72.0))
	query.collision_mask = 16
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return -1.0
	return float(hit.position.y) - from.y

## No passeio, se o chão ou o lodo chegam perto, ela sobe sem cortar a curva.
func _lift_off_floor() -> void:
	var gap := _solid_gap()
	if gap >= 0.0 and gap < 26.0:
		velocity.y = minf(velocity.y, -70.0)
	for node in get_tree().get_nodes_in_group(&"pantano_mud"):
		var mud := node as Node2D
		if mud != null and mud.has_method("covers_x") and bool(mud.call("covers_x", global_position.x, 8.0)):
			if global_position.y > mud.global_position.y - 36.0:
				velocity.y = minf(velocity.y, -90.0)
