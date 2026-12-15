extends EnemyBase
class_name BossGuardiao

## Guardião das Sombras: chefe das Ruínas Cinzentas (sala 8, arena).
## Primeiro chefe: ENSINA, não pune. Todo golpe tem uma pose de aviso própria e longa,
## e uma janela de castigo larga depois. Design completo: docs/05_ai_handoffs/prompts_arte_guardiao.md.
##
## Golpes:
## - Golpe largo (perto): varre o chão à frente; a lâmina crava no chão e ele fica ~1 s parado.
## - Investida (longe): atravessa a arena com o ombro; freia derrapando e fica de costas.
## - Corte ascendente (anti-pogo): se o player quica na cabeça dele 2 vezes em 2 s ou fica em cima
##   dele por 0,6 s, o próximo golpe é este (ele OLHA para cima no aviso).
## - Fase 2 (50% da vida): ajoelha (invulnerável), levanta mais rápido. Ganha o combo
##   (golpe largo + revés) e o passo de sombra (some numa poça e sai atrás do player).
##
## A IA só decide estados e liga/desliga as hitboxes; as animações ficam em BossGuardiaoVisuals
## (nó Visual), que escuta state_changed. Hitbox de cada golpe só fica ligada no quadro do golpe.
##
## Nós extras: DetectionArea, SweepHitbox, BackhandHitbox, ChargeHitbox, RiseHitbox,
## WallRay, StateTimer, HealthBar (BossHealthBar).

signal state_changed(state: State)
signal awakened
signal phase_changed(phase: int)

enum State {
	DORMANT, WALK, TURN,
	SWEEP_WINDUP, SWEEP, SWEEP_RECOVER, BACKHAND, BACKHAND_RECOVER,
	CHARGE_WINDUP, CHARGE, CHARGE_STOP,
	RISE_WINDUP, RISE, RISE_RECOVER,
	SINK, HIDDEN, EMERGE,
	PHASE_DOWN, PHASE_UP, DEAD,
}

## Para onde ele olha parado, antes de acordar (a arte olha para a direita).
@export var start_facing: int = -1

@export_group("Andar")
@export var walk_speed: float = 45.0
@export var walk_speed_phase2: float = 58.0
@export var turn_time: float = 0.35
## Tempo mínimo andando entre um golpe e o próximo (fase 1 / fase 2).
@export var think_time: float = 0.7
@export var think_time_phase2: float = 0.45

@export_group("Golpe largo")
## Perto assim (px, na horizontal), escolhe o golpe largo.
@export var sweep_range: float = 105.0
@export var sweep_windup: float = 0.8
@export var sweep_windup_phase2: float = 0.6
@export var sweep_active: float = 0.22
## Lâmina cravada: a janela de castigo.
@export var sweep_recover: float = 1.0
@export var sweep_damage: int = 40
## Fase 2: chance de emendar o revés depois do golpe largo.
@export_range(0.0, 1.0) var combo_chance: float = 0.6
@export var backhand_active: float = 0.22
@export var backhand_recover: float = 1.2
@export var backhand_damage: int = 35

@export_group("Investida")
## Longe assim (px), escolhe a investida.
@export var charge_min_distance: float = 200.0
@export var charge_windup: float = 0.9
@export var charge_speed: float = 330.0
@export var charge_max_time: float = 3.0
## Passa do player por esta distância antes de frear.
@export var charge_overshoot: float = 90.0
@export var charge_stop_time: float = 1.0
@export var charge_damage: int = 35

@export_group("Corte ascendente")
@export var rise_windup: float = 0.6
@export var rise_active: float = 0.22
@export var rise_recover: float = 0.9
@export var rise_damage: int = 35
## Quiques na cabeça dele que disparam o corte, e em quanto tempo.
@export var pogo_limit: int = 2
@export var pogo_window: float = 2.0
## Tempo com o player em cima dele (na vertical) que também dispara.
@export var above_limit: float = 0.6

@export_group("Passo de sombra (fase 2)")
## A cada quantas decisões "longe" ele usa o passo de sombra em vez da investida.
@export var shadow_every: int = 3
@export var sink_time: float = 0.6
## A poça aparece no destino antes de ele sair.
@export var hidden_time: float = 0.7
@export var emerge_time: float = 0.5
## Sai a esta distância (px) atrás do player.
@export var shadow_offset: float = 80.0

@export_group("Fase 2")
@export var phase_down_time: float = 1.3
@export var phase_up_time: float = 1.1

## Altura do corpo (px): o topo da cabeça fica em global_position.y - BODY_HEIGHT.
const BODY_HEIGHT: float = 92.0

@onready var detection_area: Area2D = $DetectionArea
@onready var sweep_hitbox: Area2D = $SweepHitbox
@onready var backhand_hitbox: Area2D = $BackhandHitbox
@onready var charge_hitbox: Area2D = $ChargeHitbox
@onready var rise_hitbox: Area2D = $RiseHitbox
@onready var wall_ray: RayCast2D = $WallRay
@onready var state_timer: Timer = $StateTimer
@onready var health_bar: BossHealthBar = $HealthBar

var state: State = State.DORMANT
var phase: int = 1
var target: Player = null
## Próximo golpe é o corte ascendente (regra anti-pogo).
var rise_pending: bool = false

var _think_left: float = 0.0
var _above_time: float = 0.0
var _pogo_times: Array[float] = []
var _far_decisions: int = 0
var _charge_dir: int = 1
var _charge_time: float = 0.0
var _hitbox_offsets: Dictionary = {} # Area2D -> Vector2 (posição da forma olhando para a direita)
var _wall_ray_target: Vector2

func _ready() -> void:
	super._ready()
	for box: Area2D in [sweep_hitbox, backhand_hitbox, charge_hitbox, rise_hitbox]:
		box.monitoring = false
		box.area_entered.connect(_on_hitbox_area_entered.bind(box))
		var shape := box.get_child(0) as CollisionShape2D
		_hitbox_offsets[box] = shape.position
	_wall_ray_target = wall_ray.target_position
	detection_area.body_entered.connect(_on_detection_body_entered)
	state_timer.timeout.connect(_on_state_timer_timeout)
	(visual as BossGuardiaoVisuals).setup(self)
	health_bar.setup(self)
	_on_facing_changed()
	set_facing(start_facing)

# ---------------------------------------------------------------- por quadro
func _ai_process(delta: float) -> void:
	_track_above(delta)
	match state:
		State.DORMANT:
			velocity.x = 0.0
		State.WALK:
			_walk(delta)
		State.CHARGE:
			_charge(delta)
		_:
			velocity.x = 0.0

func _walk(delta: float) -> void:
	if target == null or not is_instance_valid(target) or target.is_dead:
		velocity.x = 0.0
		return
	var dx := target.global_position.x - global_position.x
	var side := 1 if dx > 0.0 else -1
	if side != facing_direction and absf(dx) > 12.0:
		_set_state(State.TURN)
		velocity.x = 0.0
		state_timer.start(turn_time)
		return
	_think_left -= delta
	if _think_left <= 0.0 and _choose_attack(absf(dx)):
		return
	var speed := walk_speed_phase2 if phase == 2 else walk_speed
	velocity.x = 0.0 if absf(dx) < sweep_range * 0.6 else speed * facing_direction

## Escolhe o golpe pela distância. Devolve true se começou um.
func _choose_attack(distance: float) -> bool:
	if rise_pending:
		if distance <= sweep_range:
			_start(State.RISE_WINDUP, rise_windup)
			return true
		rise_pending = false # o player saiu de cima: o aviso não tem mais motivo
	if distance <= sweep_range:
		_start(State.SWEEP_WINDUP, sweep_windup_phase2 if phase == 2 else sweep_windup)
		return true
	if distance >= charge_min_distance:
		_far_decisions += 1
		if phase == 2 and _far_decisions % shadow_every == 0:
			_start(State.SINK, sink_time)
		else:
			_start(State.CHARGE_WINDUP, charge_windup)
		return true
	return false

func _charge(delta: float) -> void:
	velocity.x = charge_speed * _charge_dir
	_charge_time += delta
	var passed := target == null or (target.global_position.x - global_position.x) * _charge_dir < -charge_overshoot
	if wall_ray.is_colliding() or passed or _charge_time >= charge_max_time:
		_end_strike(charge_hitbox)
		velocity.x = 0.0
		_start(State.CHARGE_STOP, charge_stop_time)
		if wall_ray.is_colliding():
			GameFeel.shake(5.0, 0.2)
			AudioManager.play(&"guardiao_impact", global_position)

## Conta o tempo com o player em cima dele (anti-pogo).
func _track_above(delta: float) -> void:
	if target == null or not is_instance_valid(target) or state == State.DORMANT:
		return
	var rel := target.global_position - global_position
	if absf(rel.x) < 40.0 and rel.y < -BODY_HEIGHT + 10.0 and rel.y > -BODY_HEIGHT - 140.0:
		_above_time += delta
		if _above_time >= above_limit:
			rise_pending = true
	else:
		_above_time = 0.0

## O player quicou (pogo) em algo: se foi na cabeça dele, conta.
func _on_player_pogo(point: Vector2, _precise: bool) -> void:
	if is_dead or state == State.DORMANT:
		return
	var head := global_position + Vector2(0.0, -BODY_HEIGHT)
	if absf(point.x - head.x) > 40.0 or absf(point.y - head.y) > 50.0:
		return
	var now := Time.get_ticks_msec() / 1000.0
	_pogo_times.append(now)
	while not _pogo_times.is_empty() and now - _pogo_times[0] > pogo_window:
		_pogo_times.pop_front()
	if _pogo_times.size() >= pogo_limit:
		rise_pending = true
		_pogo_times.clear()

# ---------------------------------------------------------------- estados com tempo
func _start(next: State, seconds: float) -> void:
	_set_state(next)
	velocity.x = 0.0
	state_timer.start(seconds)

func _set_state(next: State) -> void:
	state = next
	state_changed.emit(next)

func _on_state_timer_timeout() -> void:
	match state:
		State.TURN:
			set_facing(-facing_direction)
			_back_to_walk(0.15)
		State.SWEEP_WINDUP:
			_strike(State.SWEEP, sweep_hitbox, sweep_active)
		State.SWEEP:
			_end_strike(sweep_hitbox)
			AudioManager.play(&"guardiao_impact", global_position + Vector2(50.0 * facing_direction, 0.0))
			GameFeel.shake(3.0, 0.15)
			if phase == 2 and randf() < combo_chance:
				_strike(State.BACKHAND, backhand_hitbox, backhand_active, 0.18)
			else:
				_start(State.SWEEP_RECOVER, sweep_recover)
		State.BACKHAND:
			if backhand_hitbox.monitoring:
				_end_strike(backhand_hitbox)
				_start(State.BACKHAND_RECOVER, backhand_recover)
			else:
				# fim da pausa entre o golpe largo e o revés: agora o revés acerta
				_strike(State.BACKHAND, backhand_hitbox, backhand_active)
		State.SWEEP_RECOVER, State.BACKHAND_RECOVER, State.RISE_RECOVER, State.EMERGE:
			_back_to_walk()
		State.CHARGE_WINDUP:
			_charge_dir = facing_direction
			_charge_time = 0.0
			_set_state(State.CHARGE)
			charge_hitbox.monitoring = true
			AudioManager.play(&"guardiao_strike", global_position)
		State.CHARGE_STOP:
			_back_to_walk() # de costas: o _walk vira para o player (com a animação de virar)
		State.RISE_WINDUP:
			rise_pending = false
			_above_time = 0.0
			_strike(State.RISE, rise_hitbox, rise_active)
		State.RISE:
			_end_strike(rise_hitbox)
			_start(State.RISE_RECOVER, rise_recover)
		State.SINK:
			_hide_and_move()
		State.HIDDEN:
			hurt_box.set_deferred("monitorable", true)
			_start(State.EMERGE, emerge_time)
		State.PHASE_DOWN:
			_start(State.PHASE_UP, phase_up_time)
			AudioManager.play(&"guardiao_phase", global_position)
			GameFeel.shake(7.0, 0.5)
			phase = 2
			phase_changed.emit(2)
		State.PHASE_UP:
			hurt_box.set_deferred("monitorable", true)
			_back_to_walk(0.3)

## Liga a hitbox do golpe. Com `delay` > 0 só espera (a hitbox liga no próximo timeout).
func _strike(next: State, box: Area2D, active: float, delay: float = 0.0) -> void:
	velocity.x = 0.0
	if delay > 0.0:
		_set_state(next)
		state_timer.start(delay)
		return
	box.monitoring = true # antes do sinal: o visual sabe que o golpe já saiu
	_set_state(next)
	AudioManager.play(&"guardiao_strike", global_position)
	state_timer.start(active)

func _end_strike(box: Area2D) -> void:
	box.set_deferred("monitoring", false)

func _back_to_walk(extra_think: float = 0.0) -> void:
	_think_left = (think_time_phase2 if phase == 2 else think_time) + extra_think
	_set_state(State.WALK)

## Passo de sombra: some, e a poça aparece atrás do player (do lado das costas dele).
func _hide_and_move() -> void:
	hurt_box.set_deferred("monitorable", false)
	var dest_x := global_position.x
	if target != null and is_instance_valid(target):
		var back := -target.facing_direction
		dest_x = _free_x(target.global_position, back * shadow_offset)
		if is_equal_approx(dest_x, target.global_position.x):
			dest_x = _free_x(target.global_position, -back * shadow_offset) # parede nas costas: sai na frente
		set_facing(1 if target.global_position.x > dest_x else -1)
	global_position.x = dest_x
	_start(State.HIDDEN, hidden_time)
	AudioManager.play(&"guardiao_sink", global_position)

## x a `offset` px de `from` na horizontal, parando antes de uma parede (Layer 5).
func _free_x(from: Vector2, offset: float) -> float:
	var y := global_position.y - 20.0
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(Vector2(from.x, y), Vector2(from.x + offset + signf(offset) * 24.0, y), 16)
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return from.x + offset
	var room := absf((hit["position"] as Vector2).x - from.x) - 24.0
	return from.x + signf(offset) * maxf(room, 0.0)

# ---------------------------------------------------------------- dano e fases
## Dano normal, mas na fase 1 a vida para na metade e começa a troca de fase.
func _on_hurt(amount: int, source_position: Vector2) -> void:
	if is_dead or state in [State.PHASE_DOWN, State.PHASE_UP, State.HIDDEN]:
		return # ajoelhado na troca de fase ou dentro da poça: invulnerável
	if state == State.DORMANT:
		_awaken()
	if phase == 1:
		var half := max_hp / 2
		if current_hp - amount <= half:
			super._on_hurt(current_hp - half, source_position)
			_start_phase_change()
			return
	super._on_hurt(amount, source_position)

## Chefe não é empurrado pelos golpes do player.
func _apply_knockback(_source_position: Vector2) -> void:
	pass

func _start_phase_change() -> void:
	if state == State.PHASE_DOWN or state == State.PHASE_UP:
		return
	for box: Area2D in _hitbox_offsets.keys():
		_end_strike(box)
	hurt_box.set_deferred("monitorable", false)
	rise_pending = false
	_start(State.PHASE_DOWN, phase_down_time)
	GameFeel.hitstop(0.12)

func _awaken() -> void:
	if state != State.DORMANT:
		return
	if target == null:
		target = GameManager.current_player()
	if target != null and not target.combat.pogo_bounced.is_connected(_on_player_pogo):
		target.combat.pogo_bounced.connect(_on_player_pogo)
	_back_to_walk(0.4)
	awakened.emit()

func _on_detection_body_entered(body: Node2D) -> void:
	if body is Player and target == null:
		target = body as Player
		_awaken()

func _on_hitbox_area_entered(area: Area2D, _box: Area2D) -> void:
	if area is HurtBox:
		(area as HurtBox).take_damage(CombatCalculator.calculate_enemy_damage(_damage_of(_box)), global_position)

func _damage_of(box: Area2D) -> int:
	if box == sweep_hitbox:
		return sweep_damage
	if box == backhand_hitbox:
		return backhand_damage
	if box == charge_hitbox:
		return charge_damage
	return rise_damage

func _on_facing_changed() -> void:
	for box: Area2D in _hitbox_offsets.keys():
		var base: Vector2 = _hitbox_offsets[box]
		(box.get_child(0) as CollisionShape2D).position = Vector2(base.x * facing_direction, base.y)
	if _wall_ray_target != Vector2.ZERO:
		wall_ray.target_position = Vector2(_wall_ray_target.x * facing_direction, _wall_ray_target.y)

func _die() -> void:
	super._die()
	AudioManager.play(&"guardiao_death", global_position)
	GameFeel.shake(8.0, 0.6)

func _on_died() -> void:
	state_timer.stop()
	for box: Area2D in _hitbox_offsets.keys():
		_end_strike(box)
	_set_state(State.DEAD)
