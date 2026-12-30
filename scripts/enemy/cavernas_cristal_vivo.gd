extends EnemyBase
class_name CavernasCristalVivo

## Cristal Vivo: chefe das Cavernas de Cristal (sala K7, Coração Refletido). Memória demais num lugar
## só: uma massa de cristal no fundo da arena com um NÚCLEO teal e uma mão enorme. Não anda.
## Números e golpes: docs/01_game_design/inimigos_cavernas.md, seção 5.
## Defesa: com o núcleo FECHADO o corpo devolve a magia (CavernasMirror) e golpe físico tira 0,5×.
## ABERTO (3 s depois de estilhaçar um reflexo com parry, ou atordoado): 2× e a magia entra.
## Fase 1: mão (CavernasCrystalHand), reflexo do Vagante (CavernasReflexo), espinhos, feixe (os
## pilares bloqueiam). Fase 2 (metade da vida): os pilares estouram; mão em sequência quebrada;
## dois reflexos; o feixe quica 2× nas paredes.
## Golpes na mão presa tiram postura do chefe. Postura quebrada: núcleo aberto e misericórdia.
## Morto: marca DEFEATED_FLAG (a recompensa da sala aparece: Garra e Fragmento II) e fica no save.
##
## Nós extras: DetectionArea, Mirror, Beam, Mao (CavernasCrystalHand), StateTimer, HealthBar, Music.

signal ai_state_changed(state: AiState)
signal awakened
signal phase_changed
signal core_opened
signal core_closed
signal beam_fired(origin: Vector2, dir: Vector2)
signal core_damaged(heavy: bool)
signal reflection_energy_sent(from_pos: Vector2, by_parry: bool)
signal reflection_summoned(at_pos: Vector2)

const DEFEATED_FLAG := "cristal_vivo_vencido"
const REFLEXO := "res://scenes/enemy/cavernas_reflexo.tscn"

enum AiState { DORMANT, IDLE, HAND, REFLECTION, SPIKES, BEAM_CHARGE, PHASE_CHANGE }

@export var idle_time: float = 0.78
@export var idle_time_phase2: float = 0.55
@export var core_open_time: float = 3.0
@export var core_open_short_time: float = 1.6
@export var core_open_tween_time: float = 0.36
@export var core_close_tween_time: float = 0.38
@export var follow_time: float = 1.75
@export var spike_damage: int = 74
@export var spike_warn: float = 0.75
@export var spike_spacing: float = 88.0
@export var beam_damage: int = 74
@export var beam_charge: float = 0.75
@export var beam_charge_phase2: float = 0.55
@export var phase_change_time: float = 1.4
@export var hand_posture_ratio: float = 1.0
## Núcleo (o ponto do corpo que leva dano): altura acima do chão fechado e aberto (cai ao alcance).
@export var core_height: float = 120.0
@export var core_height_open: float = 46.0

@onready var detection_area: Area2D = $DetectionArea
@onready var mirror: CavernasMirror = $Mirror
@onready var beam: CavernasBeam = $Beam
@onready var hand: CavernasCrystalHand = $Mao
@onready var state_timer: Timer = $StateTimer
@onready var health_bar: BossHealthBar = $HealthBar

var ai_state: AiState = AiState.DORMANT
var target: Player = null
var in_phase2: bool = false
var core_open: bool = false
var rng := RandomNumberGenerator.new()
var reflections: Array[Node] = []
var _core_timer: Timer
var _core_tween: Tween
var _last_attack: AiState = AiState.IDLE
var _since_reflection: int = 0
var _beam_dir: Vector2 = Vector2.LEFT

func _ready() -> void:
	super._ready()
	if GameManager.has_flag(DEFEATED_FLAG):
		queue_free()
		return
	rng.randomize()
	gravity = 0.0
	immune_to_hazards = true
	_set_core(false, true)
	health_bar.setup(self)
	hand.setup(self)
	hand.hurt_box.hit.connect(_on_hand_hit)
	hand.finished.connect(_on_hand_finished)
	detection_area.body_entered.connect(func(b: Node2D) -> void: if b is Player: awaken(b as Player))
	state_timer.timeout.connect(_on_state_timer_timeout)
	_core_timer = Timer.new()
	_core_timer.one_shot = true
	_core_timer.timeout.connect(func() -> void: if not is_stunned: _set_core(false))
	add_child(_core_timer)
	if visual.has_method("setup"):
		visual.call("setup", self)

func awaken(player: Player) -> void:
	if ai_state != AiState.DORMANT or is_dead:
		return
	target = player
	_start(AiState.IDLE, 1.0)
	awakened.emit()
	AudioManager.play(&"cristal_vivo_wake", global_position)

func _ai_process(_delta: float) -> void:
	velocity = Vector2.ZERO
	if ai_state == AiState.BEAM_CHARGE:
		if state_timer.time_left > 0.2 and target != null:
			_beam_dir = _aim_at_player()
		beam.show_aim(beam_origin(), _beam_dir)

func core_position() -> Vector2:
	return hurt_box.global_position

## Tempo restante do núcleo aberto (0.0 se fechado ou atordoado). Usado pelos visuais para aviso de fechamento.
func core_time_left() -> float:
	if not core_open or _core_timer == null or _core_timer.is_stopped():
		return 0.0
	return _core_timer.time_left

## De onde sai o feixe: fase 1 rente ao chão (os pilares cobrem); fase 2 do núcleo.
func beam_origin() -> Vector2:
	return core_position() if in_phase2 else global_position + Vector2(0, -26)

# ---------------------------------------------------------------- golpes (públicos para os testes)
func start_hand() -> void:
	_attack(AiState.HAND)
	var follows: Array[float] = [follow_time]
	if in_phase2:
		follows = [0.75, 0.25, 0.85] # rápido, rápido, PAUSA
	hand.slam_sequence(follows)

func start_reflection() -> void:
	_attack(AiState.REFLECTION)
	_since_reflection = 0
	var p := target if target != null else GameManager.current_player()
	var px := p.global_position.x if p != null else global_position.x
	var sides: Array[int] = [1, -1]
	if not in_phase2:
		sides = [1 if px < global_position.x else -1] # sai do lado do corpo
	var holds := [rng.randf_range(0.4, 0.6), rng.randf_range(0.8, 1.0)]
	for i in sides.size():
		var r: Node2D = load(REFLEXO).instantiate()
		if in_phase2:
			r.set("hold_time", holds[i])
		get_parent().add_child(r)
		r.global_position = Vector2(px + sides[i] * 110.0, global_position.y)
		r.connect("shattered_by_parry", _on_reflection_parried.bind(r))
		r.connect("died", _on_reflection_killed.bind(r))
		r.tree_exited.connect(_on_reflection_gone.bind(r))
		reflections.append(r)
		reflection_summoned.emit(r.global_position + Vector2(0.0, -32.0))
	_start(AiState.REFLECTION, 0.9)

func start_spikes() -> void:
	_attack(AiState.SPIKES)
	var px := target.global_position.x if target != null else global_position.x
	var room: Node = get_tree().current_scene if get_tree().current_scene != null else get_parent()
	# Onda progressiva de espinhos (4 na Fase 1, 5 na Fase 2) que avança pelo chão — atravessa pilares!
	var count := 5 if in_phase2 else 4
	var dir := 1.0 if px >= global_position.x else -1.0
	var start_x := px - dir * spike_spacing * 1.2
	for i in count:
		var pos := Vector2(start_x + dir * i * spike_spacing, global_position.y)
		var delay := i * 0.13
		if delay <= 0.0:
			CavernasGroundHazard.spawn(room, pos, spike_damage, spike_warn, false)
		else:
			get_tree().create_timer(delay).timeout.connect(func() -> void:
				if not is_dead and is_instance_valid(room):
					CavernasGroundHazard.spawn(room, pos, spike_damage, spike_warn, false))
	_start(AiState.SPIKES, spike_warn + (count - 1) * 0.13 + 0.3)

func start_beam() -> void:
	_attack(AiState.BEAM_CHARGE)
	beam.bounces = 2 if in_phase2 else 0
	_beam_dir = _aim_at_player()
	_start(AiState.BEAM_CHARGE, beam_charge_phase2 if in_phase2 else beam_charge)

## Núcleo aberto por `duration` s (3,0 s no parry do reflexo; 1,6 s ao destruir reflexo normalmente).
func open_core(duration: float = -1.0) -> void:
	if is_dead:
		return
	var open_dur := duration if duration > 0.0 else core_open_time
	_set_core(true)
	_core_timer.start(open_dur)
	AudioManager.play(&"cristal_vivo_core", core_position())

func _on_reflection_parried(r: Node2D) -> void:
	if is_dead:
		return
	if is_instance_valid(r):
		reflection_energy_sent.emit(r.global_position + Vector2(0.0, -34.0), true)
	open_core()

func _on_reflection_killed(r: Node2D = null) -> void:
	if is_dead or core_open:
		return
	if is_instance_valid(r):
		reflection_energy_sent.emit(r.global_position + Vector2(0.0, -34.0), false)
	if posture != null and not is_stunned:
		posture.take(45.0)
	open_core(core_open_short_time)

func _attack(s: AiState) -> void:
	_last_attack = s
	_since_reflection += 1
	_set_state(s)

func _aim_at_player() -> Vector2:
	var p := target if target != null else GameManager.current_player()
	if p == null:
		return Vector2.LEFT
	var to := p.global_position + Vector2(0, -20) - beam_origin()
	if not in_phase2:
		# fase 1: feixe reto na altura do chão (os pilares cobrem)
		return Vector2(signf(to.x) if to.x != 0.0 else -1.0, 0.0)
	return to.normalized()

func _set_core(open: bool, instant: bool = false) -> void:
	var changed := core_open != open
	core_open = open
	mirror.active = not open
	affinity_physical = Damage.Affinity.NORMAL if open else Damage.Affinity.RESISTANT
	affinity_magic = Damage.Affinity.NORMAL if open else Damage.Affinity.IMMUNE
	var target_y := -(core_height_open if open else core_height)
	if _core_tween != null and _core_tween.is_valid():
		_core_tween.kill()
	if instant or not is_inside_tree():
		hurt_box.position.y = target_y
		mirror.position.y = target_y
	else:
		_core_tween = create_tween().set_parallel(true)
		var dur := core_open_tween_time if open else core_close_tween_time
		var trans := Tween.TRANS_BACK if open else Tween.TRANS_CUBIC
		var ease_mode := Tween.EASE_OUT if open else Tween.EASE_IN_OUT
		_core_tween.tween_property(hurt_box, "position:y", target_y, dur).set_trans(trans).set_ease(ease_mode)
		_core_tween.tween_property(mirror, "position:y", target_y, dur).set_trans(trans).set_ease(ease_mode)
	if open:
		core_opened.emit()
		if changed and not instant:
			GameFeel.shake(3.5, 0.16)
	else:
		core_closed.emit()

func _set_state(s: AiState) -> void:
	ai_state = s
	ai_state_changed.emit(s)

func _start(s: AiState, time: float) -> void:
	_set_state(s)
	state_timer.start(time)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.IDLE:
			_choose_attack()
		AiState.BEAM_CHARGE:
			var orig := beam_origin()
			beam.fire(orig, _beam_dir, beam_damage)
			beam_fired.emit(orig, _beam_dir)
			AudioManager.play(&"cristal_vivo_beam", core_position())
			GameFeel.shake(4.5, 0.2)
			_rest()
		AiState.SPIKES, AiState.REFLECTION:
			_rest()
		AiState.PHASE_CHANGE:
			hurt_box.set_deferred("monitorable", true)
			_rest()

func _rest() -> void:
	_start(AiState.IDLE, idle_time_phase2 if in_phase2 else idle_time)

func _choose_attack() -> void:
	if target == null or target.is_dead:
		_rest()
		return
	_prune_reflections()
	if reflections.is_empty() and _since_reflection >= 2:
		start_reflection()
		return
	var options: Array[AiState] = [AiState.HAND, AiState.SPIKES, AiState.BEAM_CHARGE]
	options.erase(_last_attack)
	match options[rng.randi_range(0, options.size() - 1)]:
		AiState.HAND:
			start_hand()
		AiState.SPIKES:
			start_spikes()
		_:
			start_beam()

func _on_hand_finished() -> void:
	if ai_state == AiState.HAND:
		_rest()

func _on_reflection_gone(r: Node) -> void:
	reflections.erase(r)

func _prune_reflections() -> void:
	reflections.assign(reflections.filter(func(r: Node) -> bool: return is_instance_valid(r) and not bool(r.get("is_dead"))))

## Golpe na mão: tira postura do chefe (sem dano na vida).
func _on_hand_hit(parts: Dictionary, _source_position: Vector2, posture_damage: float, _heavy: bool) -> void:
	if is_dead or posture == null or is_stunned or hand.state != CavernasCrystalHand.HandState.STUCK:
		return
	var total := 0.0
	for t: int in parts:
		total += float(parts[t])
	posture.take(maxf(posture_damage, total * 0.5) * hand_posture_ratio)
	if hand.has_method("on_hit_feedback"):
		hand.on_hit_feedback()
	_spawn_hit_vfx(0.8)

## Núcleo aberto: o dobro. (A resistência física e a imunidade à magia do corpo estão nas afinidades.)
func _on_hit(parts: Dictionary, source_position: Vector2, posture_damage: float, heavy: bool) -> void:
	if is_dead or _ignores_hits():
		return
	if ai_state == AiState.DORMANT:
		awaken(GameManager.current_player())
	if core_open:
		var doubled := {}
		for t: int in parts:
			doubled[t] = int(parts[t]) * 2
		parts = doubled
	core_damaged.emit(heavy or core_open)
	super._on_hit(parts, source_position, posture_damage, heavy)

func _on_damaged(_source_position: Vector2) -> void:
	if not in_phase2 and current_hp <= max_hp / 2:
		_enter_phase2()

func _enter_phase2() -> void:
	in_phase2 = true
	state_timer.stop()
	hand.stop()
	beam.hide_aim()
	_set_core(false)
	_core_timer.stop()
	for pillar: Node in get_tree().get_nodes_in_group(CavernasCrystalPillar.GROUP):
		pillar.call("shatter")
	hurt_box.set_deferred("monitorable", false)
	_start(AiState.PHASE_CHANGE, phase_change_time)
	phase_changed.emit()
	AudioManager.play(&"cristal_vivo_phase", global_position)
	GameFeel.shake(8.0, 0.5)

func _ignores_hits() -> bool:
	return in_mercy or ai_state == AiState.PHASE_CHANGE

## Não anda nem é empurrado.
func _apply_knockback(_source_position: Vector2) -> void:
	pass

## Na cena do golpe de misericórdia ele não sai do lugar (a arena é ele).
func begin_mercy(player_position: Vector2, player_facing: int) -> void:
	var keep := global_position
	super.begin_mercy(player_position, player_facing)
	global_position = keep

func _on_stunned() -> void:
	state_timer.stop()
	beam.hide_aim()
	hand.stop()
	_core_timer.stop()
	_set_core(true)
	_set_state(AiState.IDLE)

func _on_stun_ended() -> void:
	_set_core(false)
	_rest()

func _on_died() -> void:
	state_timer.stop()
	_core_timer.stop()
	hand.stop()
	beam.hide_aim()
	for r: Node in reflections:
		if is_instance_valid(r):
			r.queue_free()
	GameManager.set_flag(DEFEATED_FLAG)
	var player := GameManager.current_player()
	if player != null:
		GameManager.register_collected(self, player)
