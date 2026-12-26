extends EnemyBase
class_name ValeVeloz

## Eco do Colosso Veloz (chefe do Vale, C4; inimigos_vale.md, seção 6). Ele não luta: corre, e você está no caminho.
## A cada golpe fica menor, até ter o tamanho do Vagante. Testa o Dash.
##
## Fase 1, o gigante: só o pé e a mão entram na pista, e ESTE nó vai para onde o membro está (a HurtBox é dele).
##   Três passos (laranja): três sombras, na ordem. Mão que varre (laranja): pular. Palma (teal): o parry prende a mão.
##   Pedras: uma ValeRollingStone de arena rola na pista.
## Fase 2, do seu tamanho: Arrancada e Ida e volta (laranja; na parede ele fica tonto), Punho e Freada (teal).
##
## Não tem golpe de misericórdia: nunca entra no STUNNED_GROUP (o pesado nele atordoado ainda dói 2,5x). A morte é a cena da
## ValeVelozFarewell. Não usa a física do corpo: anda por conta própria entre `arena_left` e `arena_right`, no chão em que nasceu.

signal state_changed(state: State)
signal awakened
signal phase_changed(phase: int)

const DEFEATED_FLAG := "colosso_veloz_vencido"

enum State {
	DORMANT, AWAY, # AWAY: fora da pista, entre um golpe e outro
	STEP_WARN, STEP, STEP_REST,
	SWEEP_WARN, SWEEP, SWEEP_REST,
	PALM_WARN, PALM, PALM_REST, PALM_STUCK,
	STONES,
	SHRINK, STAND,
	RUN_WARN, RUN, RUN_TURN, RUN_REST, CRASH,
	PUNCH_WARN, PUNCH, PUNCH_REST,
	SKID_RUN, SKID_WARN, SKID, SKID_REST,
	STAGGER, DEAD,
}
enum Limb { NONE, FOOT, HAND, PALM, BODY }

## Tamanho de cada membro no chão (px): o que ele acerta e onde se bate nele.
const LIMB_SIZE: Dictionary = {
	Limb.FOOT: Vector2(100, 150), Limb.HAND: Vector2(190, 58), Limb.PALM: Vector2(112, 100), Limb.BODY: Vector2(34, 82),
}
const HIDDEN_STATES: Array[State] = [State.DORMANT, State.AWAY, State.STONES, State.SHRINK, State.DEAD, State.STEP_WARN]
const STEP_GAP := 150.0 # entre um passo e o outro: cabe o Vagante entre os pés
const EDGE := 60.0

@export var arena_left: float = 128.0
@export var arena_right: float = 1664.0

@export_group("Fase 1")
@export var intro_time: float = 2.4
@export var away_time: float = 0.7
@export var step_warn: float = 0.8
@export var step_every: float = 0.42
@export var step_rest: float = 1.2
@export var step_damage: int = 160
@export var sweep_warn: float = 0.7
@export var sweep_speed: float = 620.0
@export var sweep_length: float = 460.0
@export var sweep_rest: float = 1.1
@export var sweep_damage: int = 106
@export var palm_rise: float = 0.35
@export var palm_glint: float = 0.2
@export var palm_rest: float = 0.9
@export var palm_stuck: float = 3.0
@export var palm_damage: int = 133
@export var stone_warn: float = 0.6
@export var stone_damage: int = 86

@export_group("Fase 2")
@export var shrink_time: float = 3.0
@export var think_time: float = 0.4
@export var run_warn: float = 0.5
@export var return_warn: float = 0.6
@export var run_speed: float = 600.0
## Quanto ele passa do jogador antes de frear, se não achar a parede.
@export var run_past: float = 330.0
@export var run_damage: int = 133
@export var crash_time: float = 1.5
@export var punch_warn: float = 0.35
@export var punch_damage: int = 120
@export var skid_warn: float = 0.3
@export var skid_rest: float = 1.2
@export var skid_damage: int = 106

@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var hurt_shape: CollisionShape2D = $HurtBox/CollisionShape2D
@onready var state_timer: Timer = $StateTimer
@onready var health_bar: BossHealthBar = $HealthBar

var state: State = State.DORMANT
var phase: int = 1
var limb: Limb = Limb.NONE
var floor_y: float = 0.0
## Os três passos (x), na ordem; o visual desenha as sombras.
var step_targets: Array[float] = []
var step_index: int = 0
## Para onde ele corre / a mão varre.
var run_direction: int = -1
## A arrancada volta? (as pegadas acendem nos dois sentidos)
var run_returns: bool = false
var _run_goal: float = 0.0
var _last_attack: State = State.DORMANT
var _tired: bool = false # perto da parede: a corrida termina nela
var _shrink_pending: bool = false

func _ready() -> void:
	super._ready()
	floor_y = global_position.y
	attack_hitbox.monitoring = false
	attack_hitbox.area_entered.connect(_on_attack_hit)
	hurt_box.monitorable = false
	detection_area.body_entered.connect(_on_detection_body_entered)
	state_timer.timeout.connect(_on_state_timer_timeout)
	(visual as ValeVelozVisuals).setup(self)
	health_bar.setup(self)

## Tamanho do gigante: 1 com a vida cheia, 0,72 no fim da fase 1.
func giant_scale() -> float:
	return lerpf(0.72, 1.0, clampf(current_hp / float(max_hp) * 2.0 - 1.0, 0.0, 1.0))

# ---------------------------------------------------------------- por quadro
func _physics_process(delta: float) -> void:
	if is_dead or is_stunned:
		return
	match state:
		State.SWEEP:
			if _advance(sweep_speed * delta):
				_end_strike()
				_set_state(State.SWEEP_REST, sweep_rest)
		State.PALM_WARN: # a mão procura o jogador até o lampejo; depois desce onde está
			var player := _player()
			if player != null and state_timer.time_left > palm_glint:
				global_position.x = move_toward(global_position.x, _clamp_x(player.global_position.x), 330.0 * delta)
		State.RUN:
			if _advance(run_speed * delta):
				_run_ended()
		State.SKID_RUN:
			if _advance(run_speed * 0.8 * delta):
				_set_state(State.SKID_WARN, skid_warn)
		State.PUNCH:
			global_position.x = _clamp_x(global_position.x + facing_direction * 330.0 * delta, 20.0)

## Anda para `run_direction` até `_run_goal`. true = chegou.
func _advance(step: float) -> bool:
	global_position.x = move_toward(global_position.x, _run_goal, step)
	return is_equal_approx(global_position.x, _run_goal)

func _player() -> Player:
	var player := GameManager.current_player()
	return player if player != null and not player.is_dead else null

func _clamp_x(x: float, margin: float = EDGE) -> float:
	return clampf(x, arena_left + margin, arena_right - margin)

# ---------------------------------------------------------------- estados
func _set_state(next: State, time: float = 0.0) -> void:
	state = next
	if time > 0.0:
		state_timer.start(time)
	hurt_box.set_deferred("monitorable", not (next in HIDDEN_STATES) and next != State.PALM_WARN)
	state_changed.emit(next)

func _take_limb(which: Limb) -> void:
	limb = which
	var size: Vector2 = LIMB_SIZE[which] * (giant_scale() if which != Limb.BODY else 1.0)
	_resize(hurt_shape, size)
	_resize(attack_shape, size - Vector2(12, 0))

func _resize(shape: CollisionShape2D, size: Vector2, ahead: float = 0.0) -> void:
	(shape.shape as RectangleShape2D).size = size
	shape.position = Vector2(ahead * facing_direction, -size.y / 2.0)

func _strike() -> void:
	attack_hitbox.monitoring = true

func _end_strike() -> void:
	attack_hitbox.set_deferred("monitoring", false)

func _on_state_timer_timeout() -> void:
	match state:
		State.AWAY:
			_choose_giant_attack()
		State.STEP_WARN, State.STEP:
			_next_step()
		State.SWEEP_WARN:
			_strike()
			_set_state(State.SWEEP)
		State.PALM_WARN:
			_strike()
			_set_state(State.PALM, 0.16)
		State.PALM:
			_end_strike()
			GameFeel.shake(6.0, 0.25)
			AudioManager.play(&"veloz_palma", global_position)
			_set_state(State.PALM_REST, palm_rest)
		State.STONES:
			_drop_stone()
			_leave(0.9)
		State.STEP_REST, State.SWEEP_REST, State.PALM_REST, State.PALM_STUCK:
			_leave()
		State.SHRINK:
			_take_limb(Limb.BODY)
			_set_state(State.STAND, 0.7)
		State.STAND:
			_choose_small_attack()
		State.RUN_WARN:
			_start_run()
		State.RUN_TURN:
			_strike()
			_set_state(State.RUN)
		State.PUNCH_WARN:
			_resize(attack_shape, Vector2(58, 56), 34.0)
			attack_shape.position.y -= 14.0
			_strike()
			_set_state(State.PUNCH, 0.16)
		State.PUNCH:
			_end_strike()
			_set_state(State.PUNCH_REST, 0.7)
		State.SKID_WARN:
			_resize(attack_shape, Vector2(150, 54))
			_strike()
			AudioManager.play(&"veloz_freada", global_position)
			_set_state(State.SKID, 0.18)
		State.SKID:
			_end_strike()
			_set_state(State.SKID_REST, skid_rest)
		State.RUN_REST, State.CRASH, State.PUNCH_REST, State.SKID_REST:
			_stand()

# ---------------------------------------------------------------- fase 1: o gigante
func _leave(time: float = away_time) -> void:
	_end_strike()
	limb = Limb.NONE
	if _shrink_pending:
		_start_shrink()
	else:
		_set_state(State.AWAY, time)

func _choose_giant_attack() -> void:
	var player := _player()
	if player == null:
		_set_state(State.AWAY, 1.0)
		return
	var options: Array[State] = [State.STEP_WARN, State.STEP_WARN, State.SWEEP_WARN, State.PALM_WARN, State.PALM_WARN]
	if get_tree().get_nodes_in_group(ValeRollingStone.ARENA_GROUP).is_empty():
		options.append(State.STONES)
	while options.has(_last_attack):
		options.erase(_last_attack)
	begin_attack(options.pick_random())

## Começa um golpe (o sorteio e o teste entram por aqui).
func begin_attack(attack: State) -> void:
	var player := _player()
	if player == null:
		return
	_last_attack = attack
	var x := player.global_position.x
	match attack:
		State.STEP_WARN:
			run_direction = 1 if randf() < 0.5 else -1
			set_facing(run_direction)
			var middle := _clamp_x(x, EDGE + STEP_GAP)
			step_targets = [middle - STEP_GAP * run_direction, middle, middle + STEP_GAP * run_direction]
			step_index = -1
			AudioManager.play(&"vale_tremor")
			_set_state(State.STEP_WARN, step_warn)
		State.SWEEP_WARN:
			run_direction = -1 if x > (arena_left + arena_right) / 2.0 else 1 # vem do lado do fundo da pista
			if randf() < 0.5 and x - arena_left > 330.0 and arena_right - x > 330.0:
				run_direction = -run_direction
			set_facing(run_direction)
			global_position.x = _clamp_x(x - run_direction * 260.0, 100.0)
			_run_goal = _clamp_x(global_position.x + run_direction * sweep_length, 100.0)
			_take_limb(Limb.HAND)
			AudioManager.play(&"veloz_mao_warn", global_position)
			_set_state(State.SWEEP_WARN, sweep_warn)
		State.PALM_WARN:
			set_facing(1 if x > (arena_left + arena_right) / 2.0 else -1)
			global_position.x = _clamp_x(x)
			_take_limb(Limb.PALM)
			AudioManager.play(&"veloz_mao_warn", global_position)
			_set_state(State.PALM_WARN, palm_rise + roll_windup(0.6))
		State.STONES:
			run_direction = 1 if x > (arena_left + arena_right) / 2.0 else -1 # sai do lado do fundo, na direção dele
			ValeRollingStone.dust(get_parent(), _stone_point(), 30, stone_warn)
			AudioManager.play(&"vale_tremor")
			GameFeel.shake(2.0, stone_warn)
			_set_state(State.STONES, stone_warn)

func _next_step() -> void:
	step_index += 1
	if step_index >= step_targets.size():
		_set_state(State.STEP_REST, step_rest) # o último pé fica: a hora de bater
		_end_strike()
		return
	global_position.x = step_targets[step_index]
	_end_strike()
	_take_limb(Limb.FOOT)
	_set_state(State.STEP, step_every)
	_stomp.call_deferred()

## O pé acabou de mudar de lugar: só acerta 1 quadro depois (senão acertaria onde estava).
func _stomp() -> void:
	await get_tree().physics_frame
	if state != State.STEP or is_dead:
		return
	_strike()
	var close := create_tween() # só o impacto machuca; o pé parado é uma parede de luz
	close.tween_interval(0.14)
	close.tween_callback(_end_strike)
	AudioManager.play(&"vale_passo", global_position)
	GameFeel.shake(6.0, 0.25)
	ValeRollingStone.dust(get_parent(), Vector2(global_position.x, floor_y - 6.0), 14, 0.0)

func _stone_point() -> Vector2:
	var x := _player().global_position.x if _player() != null else global_position.x
	return Vector2(_clamp_x(x - run_direction * 340.0), floor_y - 210.0)

func _drop_stone() -> void:
	ValeRollingStone.spawn_in_arena(get_parent(), _stone_point(), run_direction, stone_damage)

# ---------------------------------------------------------------- fase 2: do seu tamanho
func _start_shrink() -> void:
	_shrink_pending = false
	_end_strike()
	phase = 2
	phase_changed.emit(2)
	limb = Limb.NONE
	var player := _player()
	var x := player.global_position.x if player != null else global_position.x
	var side := 1.0 if x < (arena_left + arena_right) / 2.0 else -1.0
	global_position.x = _clamp_x(x + side * 230.0) # longe dele, mas na tela
	set_facing(-int(side))
	_set_state(State.SHRINK, shrink_time)

func _stand(time: float = think_time) -> void:
	_end_strike()
	_take_limb(Limb.BODY)
	_face_player()
	_set_state(State.STAND, time)

func _face_player() -> void:
	var player := _player()
	if player != null:
		set_facing(1 if player.global_position.x > global_position.x else -1)

func _choose_small_attack() -> void:
	var player := _player()
	if player == null:
		_set_state(State.STAND, 1.0)
		return
	var near := absf(player.global_position.x - global_position.x) < 120.0
	var options: Array[State] = [State.RUN_WARN, State.PUNCH_WARN, State.PUNCH_WARN, State.SKID_RUN] if near \
		else [State.RUN_WARN, State.RUN_WARN, State.SKID_RUN]
	while options.has(_last_attack) and options.any(func(o: State) -> bool: return o != _last_attack):
		options.erase(_last_attack)
	begin_small_attack(options.pick_random(), randf() < 0.4)

func begin_small_attack(attack: State, returns: bool = false) -> void:
	var player := _player()
	if player == null:
		return
	_last_attack = attack
	_face_player()
	_take_limb(Limb.BODY)
	run_direction = facing_direction
	match attack:
		State.RUN_WARN:
			run_returns = returns
			AudioManager.play(&"veloz_agacha", global_position)
			_set_state(State.RUN_WARN, return_warn if returns else run_warn)
		State.PUNCH_WARN:
			AudioManager.play(&"veloz_punho_warn", global_position)
			_set_state(State.PUNCH_WARN, punch_warn)
		State.SKID_RUN:
			_run_goal = _clamp_x(player.global_position.x - run_direction * 70.0, 20.0)
			if (_run_goal - global_position.x) * run_direction < 0.0:
				_run_goal = global_position.x # já está perto
			_set_state(State.SKID_RUN)

func _start_run() -> void:
	_aim_run()
	AudioManager.play(&"veloz_corre", global_position)
	_strike()
	_set_state(State.RUN)

## Corre até passar do jogador; se a parede estiver logo depois, vai até ela.
func _aim_run() -> void:
	var wall := (arena_right if run_direction > 0 else arena_left) - run_direction * 20.0
	var player := _player()
	var x := player.global_position.x if player != null else global_position.x
	_run_goal = maxf(x * run_direction, global_position.x * run_direction) * run_direction + run_past * run_direction
	_tired = (wall - _run_goal) * run_direction <= 90.0
	if _tired:
		_run_goal = wall

func _run_ended() -> void:
	_end_strike()
	if run_returns: # volta: se estava na parede, ela o empurra
		run_returns = false
		run_direction = -run_direction
		set_facing(run_direction)
		_aim_run()
		_set_state(State.RUN_TURN, 0.3)
	elif _tired:
		AudioManager.play(&"veloz_bate", global_position)
		GameFeel.shake(8.0, 0.35)
		ValeRollingStone.dust(get_parent(), global_position + Vector2(run_direction * 16.0, -44.0), 26, 0.0)
		_set_state(State.CRASH, crash_time)
	else:
		_set_state(State.RUN_REST, 0.7)

# ---------------------------------------------------------------- dano, parry, fim
func _on_hurt(amount: int, source_position: Vector2) -> void:
	if phase == 1: # nenhum golpe pula a fase 2
		amount = mini(amount, current_hp - int(max_hp * 0.45))
	super._on_hurt(maxi(amount, 0), source_position)
	if not is_dead and phase == 1 and current_hp <= max_hp / 2 and not _shrink_pending:
		_shrink_pending = true
		if not is_stunned:
			state_timer.stop()
			_end_strike()
			_leave.call_deferred()

func _ignores_hits() -> bool:
	return super() or limb == Limb.NONE or (_shrink_pending and not is_stunned)

func _apply_knockback(_source_position: Vector2) -> void:
	pass

## Palma, punho e freada se aparam. Pé, mão que varre e corrida, não (laranja).
func is_parryable() -> bool:
	return state in [State.PALM, State.PUNCH, State.SKID]

func current_damage() -> int:
	match state:
		State.STEP: return step_damage
		State.SWEEP: return sweep_damage
		State.PALM: return palm_damage
		State.PUNCH: return punch_damage
		State.SKID: return skid_damage
	return run_damage

func _on_attack_hit(area: Area2D) -> void:
	strike(area, current_damage(), is_parryable())

func _on_parried() -> void:
	_end_strike()
	if phase == 1:
		_set_state(State.PALM_STUCK, palm_stuck) # a mão fica presa no chão
	else:
		_set_state(State.PUNCH_REST, 1.0)

## Sem golpe de misericórdia: ele termina de outro jeito.
func _on_posture_broken() -> void:
	super._on_posture_broken()
	remove_from_group(STUNNED_GROUP)

func _on_stunned() -> void:
	state_timer.stop()
	_end_strike()
	_set_state(State.STAGGER)

func _on_stun_ended() -> void:
	if phase == 1:
		_leave()
	else:
		_stand(0.2)

func _on_died() -> void:
	state_timer.stop()
	_end_strike()
	_set_state(State.DEAD)

func _on_detection_body_entered(body: Node2D) -> void:
	if body is Player and state == State.DORMANT:
		_awaken()

## Ele passa correndo ao fundo: só depois a luta começa.
func _awaken() -> void:
	_set_state(State.AWAY, intro_time)
	awakened.emit()
	var camera := get_viewport().get_camera_2d() as GameCamera
	if camera != null:
		camera.scene_zoom(0.86) # abre: ele é grande e corre para longe
	AudioManager.play(&"vale_tremor")
	ValeGiantRun.spawn(owner if owner != null else get_parent(), -1, floor_y)
