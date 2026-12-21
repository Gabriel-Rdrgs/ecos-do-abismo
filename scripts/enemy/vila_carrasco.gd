extends EnemyBase
class_name VilaCarrasco

## Marca da história quando ele cai (os BossGates da arena gravam): abre o "depois do Carrasco" da Vila.
const DEFEATED_FLAG := "carrasco_vencido"

## Carrasco: mini-chefe do Porão do Coletor (Vila Cerrada, sala V4). Grande, encapuzado, machado de cabo
## longo preso a uma corrente. Design: docs/01_game_design/inimigos_vila.md, seção 3.
##
## Golpes:
## 1. Machado por cima (SEGURADO): levanta e segura de windup_min a windup_max s (EnemyBase, sorteado),
##    tremendo; desce e afunda no chão (fica preso `chop_stuck` s: a hora de bater). Aparável: tira ~1/3 da
##    postura e ele recua.
## 2. Varredura baixa (lento que bate rápido): de perto, aviso de só `sweep_windup` s; a lâmina passa rente
##    ao chão (pular por cima). Aparável. Depois fica `sweep_recover` s parado.
## 3. Agarrão (LARANJA): se o player fica colado por mais de `grab_after` s. Não aparável: dash para trás.
## 4. Fase 2 (metade da vida): para `phase_time` s (ajoelha e solta a corrente) e, de longe, arremessa o machado pela corrente na horizontal, na altura do peito (LARANJA),
##    e puxa de volta: pular ou ficar longe do alcance.
## Começa de costas (olhando a pedra do machado); acorda quando o player entra na arena ou bate nele.
## A IA só decide estados e liga/desliga as hitboxes; o visual (VilaCarrascoVisuals) escuta state_changed.
## Nós extras: DetectionArea, ChopHitbox, SweepHitbox, GrabHitbox, ChainHitbox, WallRay, StateTimer,
## HealthBar (BossHealthBar).

signal state_changed(state: State)
signal awakened
signal phase_changed(phase: int)

enum State {
	DORMANT, WALK, TURN,
	CHOP_WINDUP, CHOP, CHOP_STUCK,
	SWEEP_WINDUP, SWEEP, SWEEP_RECOVER,
	GRAB_WINDUP, GRAB, GRAB_RECOVER,
	CHAIN_WINDUP, CHAIN_OUT, CHAIN_BACK, CHAIN_RECOVER,
	PARRIED, STAGGER, DEAD,
	PHASE, # fase 2 chegando: ajoelha, desenrola a corrente e levanta (parado, ainda leva dano)
}
## Avisos de golpes que NÃO podem ser aparados (brilham em laranja: desvie).
const UNPARRYABLE_WINDUPS: Array[State] = [State.GRAB_WINDUP, State.CHAIN_WINDUP]
## Altura do corpo (px): o topo da cabeça fica em global_position.y - BODY_HEIGHT.
const BODY_HEIGHT: float = 104.0

@export var start_facing: int = -1

@export_group("Andar")
@export var walk_speed: float = 60.0
@export var walk_speed_phase2: float = 75.0
@export var turn_time: float = 0.35
@export var think_time: float = 0.45
@export var think_time_phase2: float = 0.3

@export_group("Machado por cima (segurado)")
@export var chop_range: float = 68.0
@export var chop_active: float = 0.18
## Machado cravado no chão: a janela de castigo.
@export var chop_stuck: float = 0.9
@export var chop_damage: int = 101

@export_group("Varredura baixa")
@export var sweep_range: float = 74.0
## Chance de escolher a varredura (em vez do machado por cima) quando está perto.
@export_range(0.0, 1.0) var sweep_chance: float = 0.4
@export var sweep_windup: float = 0.15
@export var sweep_active: float = 0.2
@export var sweep_recover: float = 1.0
@export var sweep_damage: int = 83

@export_group("Agarrão")
## Colado assim (px, na horizontal) conta como "colado".
@export var grab_distance: float = 54.0
## Tempo colado até ele agarrar.
@export var grab_after: float = 1.5
@export var grab_windup: float = 0.35
@export var grab_active: float = 0.2
@export var grab_recover: float = 0.8
@export var grab_damage: int = 110

@export_group("Corrente (fase 2)")
## Longe assim (px), na fase 2, ele arremessa o machado.
@export var chain_min_distance: float = 170.0
@export var chain_reach: float = 330.0
@export var chain_windup: float = 0.6
@export var chain_travel: float = 0.45
@export var chain_recover: float = 0.6
@export var chain_damage: int = 83
@export var chain_cooldown: float = 3.0
## Altura do machado na corrente (px acima do pé dele): o peito do player em pé.
@export var chain_height: float = 34.0
## Pausa da troca de fase (a animação de ajoelhar e soltar a corrente).
@export var phase_time: float = 1.2

@export_group("Parry")
@export var parry_recoil_time: float = 0.6

@onready var detection_area: Area2D = $DetectionArea
@onready var chop_hitbox: Area2D = $ChopHitbox
@onready var sweep_hitbox: Area2D = $SweepHitbox
@onready var grab_hitbox: Area2D = $GrabHitbox
@onready var chain_hitbox: Area2D = $ChainHitbox
@onready var wall_ray: RayCast2D = $WallRay
@onready var state_timer: Timer = $StateTimer
@onready var health_bar: BossHealthBar = $HealthBar

var state: State = State.DORMANT
var phase: int = 1
var target: Player = null
## Ponta da corrente (px à frente dele): o visual desenha a corrente até aqui.
var chain_length: float = 0.0

var _think_left: float = 0.0
var _close_time: float = 0.0
var _chain_ready_at: float = 0.0
var _last_attack: State = State.DORMANT
var _repeat: int = 0
var _hitbox_offsets: Dictionary = {}
var _wall_ray_target: Vector2
## Virou fase 2 atordoado: a pausa da fase vem quando ele se recuperar.
var _phase_pending: bool = false

func _ready() -> void:
	super._ready()
	for box: Area2D in [chop_hitbox, sweep_hitbox, grab_hitbox, chain_hitbox]:
		box.monitoring = false
		box.area_entered.connect(_on_hitbox_area_entered.bind(box))
		_hitbox_offsets[box] = (box.get_child(0) as CollisionShape2D).position
	_wall_ray_target = wall_ray.target_position
	detection_area.body_entered.connect(_on_detection_body_entered)
	state_timer.timeout.connect(_on_state_timer_timeout)
	(visual as VilaCarrascoVisuals).setup(self)
	health_bar.setup(self)
	_on_facing_changed()
	set_facing(start_facing)

# ---------------------------------------------------------------- por quadro
func _ai_process(delta: float) -> void:
	match state:
		State.WALK:
			_walk(delta)
		State.CHAIN_OUT, State.CHAIN_BACK:
			velocity.x = 0.0
			_move_chain()
		_:
			velocity.x = 0.0

func _walk(delta: float) -> void:
	if target == null or not is_instance_valid(target) or target.is_dead:
		velocity.x = 0.0
		return
	var dx := target.global_position.x - global_position.x
	var dist := absf(dx)
	var side := 1 if dx > 0.0 else -1
	if side != facing_direction and dist > 16.0:
		_start(State.TURN, turn_time)
		return
	_close_time = _close_time + delta if dist <= grab_distance else 0.0
	_think_left -= delta
	if _think_left <= 0.0 and _choose_attack(dist):
		return
	var speed := walk_speed_phase2 if phase == 2 else walk_speed
	velocity.x = 0.0 if dist < chop_range * 0.7 or wall_ray.is_colliding() else speed * facing_direction

## Escolhe o golpe pela distância. Devolve true se começou um.
func _choose_attack(dist: float) -> bool:
	if _close_time >= grab_after:
		_close_time = 0.0
		_begin_attack(State.GRAB_WINDUP, grab_windup)
		return true
	var now := Time.get_ticks_msec() / 1000.0
	if phase == 2 and dist >= chain_min_distance and dist <= chain_reach + 40.0 and now >= _chain_ready_at:
		_chain_ready_at = now + chain_cooldown
		_begin_attack(State.CHAIN_WINDUP, chain_windup)
		return true
	if dist <= sweep_range:
		var sweep := randf() < sweep_chance
		if _repeat >= 2:
			sweep = _last_attack != State.SWEEP_WINDUP # nunca o mesmo golpe 3 vezes seguidas
		if sweep and dist <= sweep_range:
			_begin_attack(State.SWEEP_WINDUP, sweep_windup)
			return true
		if dist <= chop_range:
			_begin_attack(State.CHOP_WINDUP, roll_windup(0.8))
			return true
	return false

func _begin_attack(windup: State, time: float) -> void:
	_repeat = _repeat + 1 if windup == _last_attack else 1
	_last_attack = windup
	_start(windup, time)
	if windup == State.CHOP_WINDUP:
		start_hold_tremor(time, 0.2)
	AudioManager.play(&"carrasco_windup", global_position)

func _start(new_state: State, time: float) -> void:
	velocity.x = 0.0
	_set_state(new_state)
	if time > 0.0:
		state_timer.start(time)

func _set_state(new_state: State) -> void:
	if new_state == state:
		return
	state = new_state
	state_changed.emit(new_state)

func _back_to_walk(think: float = -1.0) -> void:
	_think_left = think if think >= 0.0 else (think_time_phase2 if phase == 2 else think_time)
	_set_state(State.WALK)

func _on_state_timer_timeout() -> void:
	match state:
		State.TURN:
			set_facing(-facing_direction)
			_back_to_walk(0.15)
		State.CHOP_WINDUP:
			stop_hold_tremor()
			_strike_with(chop_hitbox, State.CHOP, chop_active)
		State.CHOP:
			_end_strike(chop_hitbox)
			_start(State.CHOP_STUCK, chop_stuck)
			AudioManager.play(&"carrasco_impact", global_position)
			GameFeel.shake(4.0, 0.2)
		State.SWEEP_WINDUP:
			_strike_with(sweep_hitbox, State.SWEEP, sweep_active)
		State.SWEEP:
			_end_strike(sweep_hitbox)
			_start(State.SWEEP_RECOVER, sweep_recover)
		State.GRAB_WINDUP:
			_strike_with(grab_hitbox, State.GRAB, grab_active)
		State.GRAB:
			_end_strike(grab_hitbox)
			_start(State.GRAB_RECOVER, grab_recover)
		State.CHAIN_WINDUP:
			chain_length = 0.0
			_strike_with(chain_hitbox, State.CHAIN_OUT, chain_travel)
			AudioManager.play(&"carrasco_chain", global_position)
		State.CHAIN_OUT:
			_start(State.CHAIN_BACK, chain_travel)
			AudioManager.play(&"carrasco_chain", global_position)
		State.CHAIN_BACK:
			_end_strike(chain_hitbox)
			chain_length = 0.0
			_start(State.CHAIN_RECOVER, chain_recover)
		State.CHOP_STUCK, State.SWEEP_RECOVER, State.GRAB_RECOVER, State.CHAIN_RECOVER, State.PARRIED, \
				State.PHASE:
			_back_to_walk()

func _strike_with(box: Area2D, active_state: State, time: float) -> void:
	box.monitoring = true
	_start(active_state, time)

func _end_strike(box: Area2D) -> void:
	box.set_deferred("monitoring", false)

## A ponta da corrente vai até chain_reach (ou até a parede) e volta, no tempo do StateTimer.
func _move_chain() -> void:
	var t := 1.0 - state_timer.time_left / maxf(chain_travel, 0.01)
	var reach := _chain_limit()
	chain_length = reach * (t if state == State.CHAIN_OUT else 1.0 - t)
	var shape := chain_hitbox.get_child(0) as CollisionShape2D
	shape.position = Vector2(chain_length * facing_direction, -chain_height)

## Até onde a corrente vai sem atravessar a parede.
func _chain_limit() -> float:
	var from := global_position + Vector2(0, -chain_height)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(chain_reach * facing_direction, 0), 16)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return chain_reach
	return maxf(absf((hit["position"] as Vector2).x - from.x) - 14.0, 0.0)

# ---------------------------------------------------------------- dano, fases, parry
func _on_hurt(amount: int, source_position: Vector2) -> void:
	if is_dead:
		return
	if state == State.DORMANT:
		_awaken()
	super._on_hurt(amount, source_position)
	if not is_dead and phase == 1 and current_hp <= max_hp / 2:
		phase = 2
		phase_changed.emit(2)
		_chain_ready_at = 0.0 # o primeiro arremesso pode vir logo
		if is_stunned:
			_phase_pending = true
		elif state != State.DORMANT:
			_start_phase()

func _start_phase() -> void:
	_phase_pending = false
	_cancel_strikes()
	_start(State.PHASE, phase_time)

func _ignores_hits() -> bool:
	return super() or state == State.DEAD

## Chefe não é empurrado pelos golpes do player.
func _apply_knockback(_source_position: Vector2) -> void:
	pass

func _on_hitbox_area_entered(area: Area2D, box: Area2D) -> void:
	strike(area, _damage_of(box), is_parryable())

## Só o machado por cima e a varredura podem ser aparados. Agarrão e corrente são laranja.
func is_parryable() -> bool:
	return state in [State.CHOP, State.SWEEP]

func _damage_of(box: Area2D) -> int:
	if box == chop_hitbox:
		return chop_damage
	if box == sweep_hitbox:
		return sweep_damage
	if box == grab_hitbox:
		return grab_damage
	return chain_damage

func _cancel_strikes() -> void:
	state_timer.stop()
	stop_hold_tremor()
	for box: Area2D in _hitbox_offsets.keys():
		_end_strike(box)
	chain_length = 0.0

func _on_parried() -> void:
	_cancel_strikes()
	_start(State.PARRIED, parry_recoil_time)

func _on_stunned() -> void:
	_cancel_strikes()
	_set_state(State.STAGGER)

func _on_stun_ended() -> void:
	if state == State.STAGGER:
		if _phase_pending:
			_start_phase()
		else:
			_back_to_walk(0.2)

func _on_facing_changed() -> void:
	for box: Area2D in _hitbox_offsets.keys():
		var base: Vector2 = _hitbox_offsets[box]
		(box.get_child(0) as CollisionShape2D).position = Vector2(base.x * facing_direction, base.y)
	if _wall_ray_target != Vector2.ZERO:
		wall_ray.target_position = Vector2(_wall_ray_target.x * facing_direction, _wall_ray_target.y)

func _awaken() -> void:
	if state != State.DORMANT:
		return
	if target == null:
		target = GameManager.current_player()
	_back_to_walk(0.6)
	awakened.emit()
	AudioManager.play(&"carrasco_wake", global_position)
	# luta SEM música (decisão do dev, 18/12): a da área some e fica só o porão (correntes, machado)
	AudioManager.play_music(&"", 2.5)
	AudioManager.play(&"carrasco_chain", global_position)

func _on_detection_body_entered(body: Node2D) -> void:
	if body is Player and target == null:
		target = body as Player
		_awaken()

## Saiu da sala no meio da luta (morreu, voltou à Âncora): a música da área volta.
func _exit_tree() -> void:
	if state != State.DORMANT and not is_dead:
		AudioManager.resume_area_music()

func _die() -> void:
	super._die()
	AudioManager.play(&"carrasco_death", global_position)
	AudioManager.fade_to_area_music(4.0, 4.0)
	GameFeel.shake(8.0, 0.5)

func _on_died() -> void:
	_cancel_strikes()
	_set_state(State.DEAD)
