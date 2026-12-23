extends EnemyBase
class_name BossGuardiao

## Marca da história quando ele cai (BossGate): abre falas e sidequests (roteiro_subtexto.md, seção 3.7).
const DEFEATED_FLAG := "guardiao_vencido"

## Guardião das Sombras: chefe das Ruínas Cinzentas (sala 8, arena).
## Todo golpe tem uma pose de aviso própria (dá para ler), mas não dá para fugir só andando para trás:
## o golpe largo avança e alcança longe, e perto ele sorteia entre o golpe largo e a investida. Design completo: docs/05_ai_handoffs/prompts_arte_guardiao.md.
##
## Golpes:
## - Golpe largo: no aviso ele vai chegando; no golpe dá um passo longo à frente e a lâmina varre
##   ~6 tiles de chão (o arco do corte mostra o alcance). Fuga: pular por cima ou dash através.
##   A lâmina crava no chão e ele fica parado um instante (castigo).
## - Investida: atravessa a arena com o ombro; freia derrapando e fica de costas. Longe é sempre
##   ela; perto, é sorteada com o golpe largo (nunca o mesmo golpe 3 vezes seguidas).
##   Fase 2: às vezes vira e investe de novo logo depois de frear (investida dupla).
## - Golpe largo carregado (perto ou longe): aviso próprio e mais longo — fica parado, a armadura
##   brilha teal e o eco converge na glaive (som de coro subindo). No golpe, além do corte, solta
##   uma onda de energia (GuardiaoWave) que corre rente ao chão pela arena. Fuga: pular ou dash.
## - Sorteio: perto = golpe largo / carregado / investida; longe = carregado / investida.
## - Corte ascendente (anti-pogo): se o player quica na cabeça dele 2 vezes em 2 s ou fica em cima
##   dele por 0,6 s, o próximo golpe é este (ele OLHA para cima no aviso).
## - Fase 2 (50% da vida): ajoelha (invulnerável), levanta mais rápido. Ganha o combo
##   (golpe largo + revés) e o passo de sombra: some numa poça que persegue o player por um
##   instante, trava perto dele (atrás, se der) e ele sai dela JÁ golpeando.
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
	ENERGY_WINDUP, ENERGY,
	STAGGER, # postura quebrada (atordoado)
	PARRIED, # golpe aparado (sem quebrar a postura): recua um instante
}
## Avisos de golpes que NÃO podem ser aparados (brilham em laranja: desvie com o dash).
const UNPARRYABLE_WINDUPS: Array[State] = [State.CHARGE_WINDUP, State.RISE_WINDUP, State.ENERGY_WINDUP]

const WAVE_SCENE: PackedScene = preload("res://scenes/projectiles/guardiao_wave.tscn")

## Para onde ele olha parado, antes de acordar (a arte olha para a direita).
@export var start_facing: int = -1

@export_group("Andar")
@export var walk_speed: float = 95.0
@export var walk_speed_phase2: float = 120.0
@export var turn_time: float = 0.28
## Tempo mínimo andando entre um golpe e o próximo (fase 1 / fase 2).
@export var think_time: float = 0.3
@export var think_time_phase2: float = 0.15
## Nunca repete o mesmo golpe mais que isto seguido.
@export var max_repeat: int = 2

@export_group("Golpe largo")
## Perto assim (px, na horizontal): sorteio "perto"; mais longe que charge_min_distance: sorteio "longe".
@export var sweep_range: float = 170.0
## Pesos do sorteio perto (golpe largo, golpe carregado, investida).
@export var close_weights: Vector3 = Vector3(0.45, 0.2, 0.35)
## Pesos do sorteio longe (golpe carregado, investida).
@export var far_weights: Vector2 = Vector2(0.4, 0.6)
@export var sweep_windup: float = 0.65
@export var sweep_windup_phase2: float = 0.5
## Durante o aviso ele vai chegando perto (px/s), para andar para trás não bastar.
@export var windup_creep_speed: float = 60.0
## No golpe, dá um passo à frente de até tantos px (o que faltar para alcançar o player).
@export var sweep_lunge_max: float = 180.0
@export var sweep_active: float = 0.26
## Lâmina cravada: a janela de castigo.
@export var sweep_recover: float = 0.6
@export var sweep_damage: int = 70
## Fase 2: chance de emendar o revés depois do golpe largo.
@export_range(0.0, 1.0) var combo_chance: float = 0.75
@export var backhand_active: float = 0.22
@export var backhand_recover: float = 0.7
@export var backhand_damage: int = 60

@export_group("Golpe largo carregado (onda)")
@export var energy_windup: float = 0.8
@export var energy_windup_phase2: float = 0.65
@export var energy_active: float = 0.26
@export var energy_recover: float = 0.7
@export var wave_damage: int = 55
@export var wave_speed: float = 320.0

@export_group("Investida")
## Longe assim (px), escolhe a investida.
@export var charge_min_distance: float = 200.0
@export var charge_windup: float = 0.6
## Aviso da 2ª investida da investida dupla (fase 2).
@export var charge_windup_again: float = 0.35
@export var charge_speed: float = 480.0
@export var charge_max_time: float = 3.0
## Passa do player por esta distância antes de frear.
@export var charge_overshoot: float = 90.0
@export var charge_stop_time: float = 0.6
@export var charge_damage: int = 65
## Fase 2: chance de virar e investir de novo logo depois de frear.
@export_range(0.0, 1.0) var double_charge_chance: float = 0.5

@export_group("Corte ascendente")
## Perto assim (px) ele usa o corte ascendente pendente (o player está quase em cima dele).
@export var rise_range: float = 110.0
@export var rise_windup: float = 0.5
@export var rise_active: float = 0.22
@export var rise_recover: float = 0.7
@export var rise_damage: int = 60
## Quiques na cabeça dele que disparam o corte, e em quanto tempo.
@export var pogo_limit: int = 2
@export var pogo_window: float = 2.0
## Tempo com o player em cima dele (na vertical) que também dispara.
@export var above_limit: float = 0.6
## Player parado numa plataforma (mais alto que isto, em px, acima dos pés dele): fora do alcance
## dos outros golpes. Depois de perch_limit segundos lá em cima, ele vai para baixo do player e
## corta para cima (decisão do dev, 15/12: a plataforma não pode ser um lugar seguro para sempre).
@export var perch_height: float = 60.0
@export var perch_limit: float = 1.0
## Quão perto (px, na horizontal) ele chega embaixo do player antes do corte.
@export var perch_rise_range: float = 36.0

@export_group("Parry")
## Golpe aparado sem quebrar a postura: tempo (s) recuando antes de voltar a andar (janela para punir).
@export var parry_recoil_time: float = 0.55
@export_group("Passo de sombra (fase 2)")
## A cada quantas decisões "longe" ele usa o passo de sombra em vez da investida.
@export var shadow_every: int = 3
@export var sink_time: float = 0.6
## Tempo dentro da poça. Nos primeiros pool_track_time s a poça persegue o player (no mínimo a
## pool_speed, mais rápido se precisar para chegar); depois trava: é o aviso de onde ele vai sair.
@export var hidden_time: float = 0.7
@export var pool_track_time: float = 0.45
@export var pool_speed: float = 320.0
## Sai da poça e o golpe largo vem logo em seguida.
@export var emerge_time: float = 0.4
## A poça trava a esta distância (px) do player, nas costas dele (ou na frente, se houver parede).
@export var shadow_offset: float = 70.0

@export_group("Fase 2")
@export var phase_down_time: float = 1.3
@export var phase_up_time: float = 1.1
## Ao acordar (sala 8): começa ajoelhado como uma estátua e levanta neste tempo (invulnerável, sem golpe).
@export var wake_time: float = 1.4
## Acorda quando o player chega a esta distância (px, na horizontal). A DetectionArea (maior) só o nota antes:
## assim dá para vê-lo ajoelhado na tela antes de ele levantar. 0 = acorda ao entrar na DetectionArea.
@export var wake_distance: float = 300.0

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
var _perch_time: float = 0.0
var _pogo_times: Array[float] = []
var _far_decisions: int = 0
var _charge_dir: int = 1
var _charge_time: float = 0.0
var _charge_again: bool = false # esta investida já é a 2ª da investida dupla
var _lunge_speed: float = 0.0
var _last_attack: State = State.DORMANT
var _repeat: int = 0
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
			if target != null and is_instance_valid(target) and wake_distance > 0.0 \
					and absf(target.global_position.x - global_position.x) <= wake_distance:
				_awaken()
		State.WALK:
			_walk(delta)
		State.CHARGE:
			_charge(delta)
		State.SWEEP_WINDUP:
			# vai chegando no aviso (sem passar por cima do player nem entrar na parede)
			var close := target != null and absf(target.global_position.x - global_position.x) < 80.0
			velocity.x = 0.0 if close or wall_ray.is_colliding() else windup_creep_speed * facing_direction
		State.SWEEP:
			velocity.x = 0.0 if wall_ray.is_colliding() else _lunge_speed * facing_direction
		State.HIDDEN:
			_move_pool(delta)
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
	# indo cortar o player da plataforma: chega até embaixo dele (senão para na distância do golpe largo)
	var stop := perch_rise_range * 0.5 if rise_pending and is_player_perched() else sweep_range * 0.6
	velocity.x = 0.0 if absf(dx) < stop else speed * facing_direction

## Escolhe o golpe pela distância. Devolve true se começou um.
func _choose_attack(distance: float) -> bool:
	if rise_pending:
		var perched := is_player_perched()
		if distance <= (perch_rise_range if perched else rise_range):
			_start(State.RISE_WINDUP, rise_windup)
			return true
		if perched:
			return false # ainda indo para baixo dele: nenhum outro golpe
		rise_pending = false # o player saiu de cima: o aviso não tem mais motivo
	if distance <= sweep_range:
		_begin_attack(_pick([State.SWEEP_WINDUP, State.ENERGY_WINDUP, State.CHARGE_WINDUP],
			[close_weights.x, close_weights.y, close_weights.z]))
		return true
	if distance >= charge_min_distance:
		_far_decisions += 1
		if phase == 2 and _far_decisions % shadow_every == 0:
			_start(State.SINK, sink_time)
		else:
			_begin_attack(_pick([State.ENERGY_WINDUP, State.CHARGE_WINDUP], [far_weights.x, far_weights.y]))
		return true
	return false

## Sorteio com pesos; o golpe que já saiu max_repeat vezes seguidas fica de fora desta vez.
func _pick(options: Array[State], weights: Array[float]) -> State:
	var total := 0.0
	for i in options.size():
		if options[i] == _last_attack and _repeat >= max_repeat:
			weights[i] = 0.0
		total += weights[i]
	var roll := randf() * total
	for i in options.size():
		roll -= weights[i]
		if roll < 0.0 and weights[i] > 0.0:
			return options[i]
	for i in options.size(): # (pesos zerados no inspetor) o primeiro que pode
		if weights[i] > 0.0:
			return options[i]
	return options[0]

## Começa o aviso de um golpe e conta as repetições (para não repetir demais).
func _begin_attack(windup: State) -> void:
	_repeat = _repeat + 1 if windup == _last_attack else 1
	_last_attack = windup
	match windup:
		State.SWEEP_WINDUP:
			_start(State.SWEEP_WINDUP, sweep_windup_phase2 if phase == 2 else sweep_windup)
		State.CHARGE_WINDUP:
			_charge_again = false
			_start(State.CHARGE_WINDUP, charge_windup)
		State.ENERGY_WINDUP:
			_start(State.ENERGY_WINDUP, energy_windup_phase2 if phase == 2 else energy_windup)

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

## O player está parado numa plataforma acima do chão do chefe (fora do alcance dos golpes)?
func is_player_perched() -> bool:
	if target == null or not is_instance_valid(target) or target.is_dead:
		return false
	return target.is_on_floor() and global_position.y - target.global_position.y > perch_height

## Conta o tempo com o player em cima dele (anti-pogo) ou numa plataforma (anti-esconderijo).
func _track_above(delta: float) -> void:
	if target == null or not is_instance_valid(target) or state == State.DORMANT:
		return
	if is_player_perched():
		_perch_time += delta
		if _perch_time >= perch_limit:
			rise_pending = true
	else:
		_perch_time = 0.0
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
			_lunge_speed = _lunge_distance() / sweep_active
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
		State.SWEEP_RECOVER, State.BACKHAND_RECOVER, State.RISE_RECOVER:
			_back_to_walk()
		State.PARRIED:
			_back_to_walk(0.1)
		State.EMERGE:
			# saiu da poça: já golpeia (com o passo à frente, se o player se afastou)
			_lunge_speed = _lunge_distance() / sweep_active
			_strike(State.SWEEP, sweep_hitbox, sweep_active)
		State.ENERGY_WINDUP:
			_strike(State.ENERGY, sweep_hitbox, energy_active)
			_spawn_wave()
		State.ENERGY:
			_end_strike(sweep_hitbox)
			GameFeel.shake(3.0, 0.15)
			_start(State.SWEEP_RECOVER, energy_recover)
		State.CHARGE_WINDUP:
			_charge_dir = facing_direction
			_charge_time = 0.0
			_set_state(State.CHARGE)
			charge_hitbox.monitoring = true
			AudioManager.play(&"guardiao_strike", global_position)
		State.CHARGE_STOP:
			if phase == 2 and not _charge_again and target != null and randf() < double_charge_chance:
				# investida dupla: vira na hora e já avisa a 2ª (aviso mais curto)
				set_facing(1 if target.global_position.x > global_position.x else -1)
				_charge_again = true
				_start(State.CHARGE_WINDUP, charge_windup_again)
			else:
				_back_to_walk() # de costas: o _walk vira para o player (com a animação de virar)
		State.RISE_WINDUP:
			rise_pending = false
			_above_time = 0.0
			_perch_time = 0.0
			_strike(State.RISE, rise_hitbox, rise_active)
		State.RISE:
			_end_strike(rise_hitbox)
			_start(State.RISE_RECOVER, rise_recover)
		State.SINK:
			_hide()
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

## Passo do golpe largo: o que falta para a lâmina chegar no player, até sweep_lunge_max.
func _lunge_distance() -> float:
	if target == null or not is_instance_valid(target):
		return 0.0
	var dist := (target.global_position.x - global_position.x) * facing_direction
	return clampf(dist - 110.0, 0.0, sweep_lunge_max)

func _end_strike(box: Area2D) -> void:
	box.set_deferred("monitoring", false)

func _back_to_walk(extra_think: float = 0.0) -> void:
	_think_left = (think_time_phase2 if phase == 2 else think_time) + extra_think
	_set_state(State.WALK)

## Solta a onda de energia à frente, rente ao chão.
func _spawn_wave() -> void:
	var wave := WAVE_SCENE.instantiate() as GuardiaoWave
	wave.direction = facing_direction
	wave.damage = wave_damage
	wave.speed = wave_speed
	wave.global_position = global_position + Vector2(60.0 * facing_direction, -30.0)
	get_parent().add_child(wave)
	AudioManager.play(&"guardiao_wave", wave.global_position)

## Passo de sombra: afundou; agora é só a poça (invulnerável), que vai perseguir o player.
func _hide() -> void:
	hurt_box.set_deferred("monitorable", false)
	_start(State.HIDDEN, hidden_time)
	AudioManager.play(&"guardiao_sink", global_position)

## A poça corre até perto do player (nas costas dele) e, passado pool_track_time, trava.
func _move_pool(delta: float) -> void:
	velocity.x = 0.0
	if target == null or not is_instance_valid(target):
		return
	var track_left := pool_track_time - (hidden_time - state_timer.time_left)
	if track_left <= 0.0:
		set_facing(1 if target.global_position.x > global_position.x else -1) # travou: mira o player
		return
	# rápido o bastante para chegar antes de travar, de onde quer que tenha afundado
	var dest := _pool_destination()
	var speed := maxf(pool_speed, absf(dest - global_position.x) / maxf(track_left, 0.05))
	global_position.x = move_toward(global_position.x, dest, speed * delta)

## Onde a poça quer ficar: shadow_offset nas costas do player; parede ali = na frente dele.
func _pool_destination() -> float:
	var back := -target.facing_direction
	var dest_x := _free_x(target.global_position, back * shadow_offset)
	if absf(dest_x - target.global_position.x) < shadow_offset * 0.5:
		dest_x = _free_x(target.global_position, -back * shadow_offset)
	return dest_x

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

## Ajoelhado na troca de fase ou dentro da poça: nem dano nem postura.
func _ignores_hits() -> bool:
	return super() or state in [State.PHASE_DOWN, State.PHASE_UP, State.HIDDEN, State.DEAD]

## Postura quebrada: o golpe em andamento para e ele cambaleia (atordoamento curto, ver Posture).
func _on_stunned() -> void:
	state_timer.stop()
	for box: Area2D in _hitbox_offsets.keys():
		_end_strike(box)
	rise_pending = false
	_set_state(State.STAGGER)
	velocity.x = 0.0

## Golpe de misericórdia que o fez trocar de fase: a troca de fase cuida do resto (sem cair e levantar).
func _on_mercy_survived() -> bool:
	return state not in [State.PHASE_DOWN, State.PHASE_UP]

func _on_stun_ended() -> void:
	if state == State.STAGGER:
		_back_to_walk(0.1)

## Chefe não é empurrado pelos golpes do player.
func _apply_knockback(_source_position: Vector2) -> void:
	pass

func _start_phase_change() -> void:
	if state == State.PHASE_DOWN or state == State.PHASE_UP:
		return
	if posture != null:
		posture.end_stun() # a troca de fase manda mais que o atordoamento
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
	# levanta do joelho (a mesma animação da troca de fase); o timeout do PHASE_UP volta a andar
	_start(State.PHASE_UP, wake_time)
	AudioManager.play(&"guardiao_phase", global_position)
	GameFeel.shake(4.0, 0.4)
	awakened.emit()

func _on_detection_body_entered(body: Node2D) -> void:
	if body is Player and target == null:
		target = body as Player
		if wake_distance <= 0.0:
			_awaken()

func _on_hitbox_area_entered(area: Area2D, _box: Area2D) -> void:
	strike(area, _damage_of(_box), is_parryable())

## Só o golpe largo e o revés podem ser aparados. A investida, o ascendente e a onda de energia não
## (o aviso deles brilha em laranja: ver UNPARRYABLE_WINDUPS).
func is_parryable() -> bool:
	return state in [State.SWEEP, State.BACKHAND]

## Golpe aparado (postura aguentou): o golpe para e ele recua por parry_recoil_time.
func _on_parried() -> void:
	state_timer.stop()
	for box: Area2D in _hitbox_offsets.keys():
		_end_strike(box)
	_lunge_speed = 0.0
	_start(State.PARRIED, parry_recoil_time)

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
	if not (visual as BossGuardiaoVisuals).becomes_statue: # virando estátua, o silêncio é a cena
		AudioManager.play(&"guardiao_death", global_position)
	GameFeel.shake(8.0, 0.6)

func _on_died() -> void:
	state_timer.stop()
	for box: Area2D in _hitbox_offsets.keys():
		_end_strike(box)
	_set_state(State.DEAD)
