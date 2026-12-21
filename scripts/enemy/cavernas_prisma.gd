extends EnemyBase
class_name CavernasPrisma

## Prisma Vigia (Cavernas de Cristal): o de longe. Resposta: dash entre os disparos e golpe pesado.
## - Não anda. Vê o jogador a até `sight_range` px em linha reta (parede e pilar bloqueiam).
## - Carrega `charge_time` s mirando (a mira trava nos últimos `aim_lock_time` s) e dispara um feixe
##   LARANJA (não aparável). Espera `cooldown_time` s entre disparos.
## - Devolve a magia (CavernasMirror no nó Mirror; afinidade mágica imune como garantia).
## - Jogador a menos de `pulse_range` px por mais de `pulse_after` s: pulso em volta (aviso `pulse_windup`).
## - Golpe leve tira 0,5×; golpe pesado 2× e interrompe a carga; pogo (de cima) 1×. Sem postura.
## Números: docs/01_game_design/inimigos_cavernas.md (seção 3). Visual: CavernasPrismaVisuals.
##
## Nós extras: Mirror, Beam, PulseArea, StateTimer.

signal ai_state_changed(state: AiState)
signal beam_fired

enum AiState { IDLE, CHARGE, COOLDOWN, PULSE_WINDUP, PULSE }

@export var sight_range: float = 384.0
@export var charge_time: float = 0.8
@export var aim_lock_time: float = 0.2
@export var cooldown_time: float = 2.2
@export var beam_damage: int = 61
@export var pulse_range: float = 64.0
@export var pulse_after: float = 1.0
@export var pulse_windup: float = 0.3
@export var pulse_damage: int = 46
## Altura da lente acima da base (px): de onde sai o feixe.
@export var lens_height: float = 40.0
@export var light_multiplier: float = 0.5
@export var heavy_multiplier: float = 2.0

@onready var mirror: CavernasMirror = $Mirror
@onready var beam: CavernasBeam = $Beam
@onready var pulse_area: Area2D = $PulseArea
@onready var state_timer: Timer = $StateTimer

var ai_state: AiState = AiState.IDLE
## Direção atual da mira (o visual desenha a lente apontando para cá).
var aim: Vector2 = Vector2.LEFT
var _near_time: float = 0.0

func _ready() -> void:
	super._ready()
	state_sounds = { AiState.CHARGE: &"prisma_charge", AiState.PULSE_WINDUP: &"prisma_charge", AiState.PULSE: &"prisma_pulse" }
	affinity_magic = Damage.Affinity.IMMUNE
	pulse_area.monitoring = false
	pulse_area.area_entered.connect(func(a: Area2D) -> void: strike(a, pulse_damage, false))
	state_timer.timeout.connect(_on_state_timer_timeout)
	if visual.has_method("setup"):
		visual.call("setup", self)

func lens_position() -> Vector2:
	return global_position + Vector2(0, -lens_height)

func _player() -> Player:
	return GameManager.current_player() as Player

func _ai_process(delta: float) -> void:
	velocity.x = 0.0
	var p := _player()
	if p == null or p.is_dead:
		_near_time = 0.0
		if ai_state == AiState.CHARGE:
			_cancel_charge()
		return
	var target_point := p.global_position + Vector2(0, -24)
	var to := target_point - lens_position()
	_near_time = _near_time + delta if to.length() < pulse_range + 24.0 else 0.0
	match ai_state:
		AiState.IDLE:
			if _near_time > pulse_after:
				_start(AiState.PULSE_WINDUP, pulse_windup)
			elif to.length() <= sight_range and _can_see(target_point):
				aim = to.normalized()
				_start(AiState.CHARGE, charge_time)
		AiState.CHARGE:
			if state_timer.time_left > aim_lock_time:
				aim = to.normalized()
			beam.show_aim(lens_position(), aim)
		AiState.COOLDOWN:
			if _near_time > pulse_after:
				_start(AiState.PULSE_WINDUP, pulse_windup)

func _can_see(point: Vector2) -> bool:
	var query := PhysicsRayQueryParameters2D.create(lens_position(), point, 16)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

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
		AiState.CHARGE:
			beam.fire(lens_position(), aim, beam_damage)
			beam_fired.emit()
			AudioManager.play(&"prisma_beam", global_position)
			_start(AiState.COOLDOWN, cooldown_time)
		AiState.COOLDOWN:
			_set_state(AiState.IDLE)
		AiState.PULSE_WINDUP:
			pulse_area.monitoring = true
			_near_time = 0.0
			_start(AiState.PULSE, 0.12)
		AiState.PULSE:
			pulse_area.set_deferred("monitoring", false)
			_start(AiState.COOLDOWN, cooldown_time * 0.5)

func _cancel_charge() -> void:
	beam.hide_aim()
	_start(AiState.COOLDOWN, cooldown_time * 0.5)

## Cristal duro: leve tira metade, pesado o dobro (e corta a carga), de cima (pogo, a lente) normal.
func _on_hit(parts: Dictionary, source_position: Vector2, posture_damage: float, heavy: bool) -> void:
	if is_dead or _ignores_hits():
		return
	var from_above := source_position != Vector2.INF and source_position.y < global_position.y - lens_height - 12.0
	var mult := heavy_multiplier if heavy else (1.0 if from_above else light_multiplier)
	var scaled := {}
	for type: int in parts:
		scaled[type] = maxi(roundi(float(parts[type]) * mult), 1)
	super._on_hit(scaled, source_position, posture_damage, heavy)
	if heavy and not is_dead and ai_state == AiState.CHARGE:
		_cancel_charge()

## Preso no lugar: não é empurrado.
func _apply_knockback(_source_position: Vector2) -> void:
	pass

func _on_died() -> void:
	state_timer.stop()
	beam.hide_aim()
	mirror.active = false
	pulse_area.set_deferred("monitoring", false)
