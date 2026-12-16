extends Node
class_name PostureComponent

## Postura de um inimigo (combate_v2.md, seção 2). Só guarda números e tempos; quem decide o que
## acontece (parar de atacar, levar mais dano) é o dono (EnemyBase), que escuta os sinais.
## - take(): cada golpe tira postura; depois de `regen_delay` s sem apanhar ela volta a encher.
## - zerou: `broken` e fica atordoado por `stun_time` s; no fim (ou no golpe de misericórdia,
##   end_stun()) a postura volta cheia e sai `recovered`.
## Os Timers são criados em código (RegenDelayTimer, StunTimer).

signal posture_changed(current: float, maximum: float)
signal broken
signal recovered

@export var max_posture: float = 40.0
@export var stun_time: float = 1.5
## Segundos sem apanhar até a postura começar a voltar.
@export var regen_delay: float = 2.0
## Postura recuperada por segundo depois do regen_delay.
@export var regen_rate: float = 20.0

var current: float
var is_stunned: bool = false

var _regen_timer: Timer
var _stun_timer: Timer

func _ready() -> void:
	current = max_posture
	_regen_timer = _make_timer("RegenDelayTimer")
	_regen_timer.timeout.connect(_on_regen_delay_timeout)
	_stun_timer = _make_timer("StunTimer")
	_stun_timer.timeout.connect(end_stun)
	set_physics_process(false)

func _make_timer(node_name: String) -> Timer:
	var t := Timer.new()
	t.name = node_name
	t.one_shot = true
	add_child(t)
	return t

## Tira postura (não faz nada atordoado: aí o golpe vale pelo dano extra).
func take(amount: float) -> void:
	if is_stunned or amount <= 0.0:
		return
	set_physics_process(false)
	current = maxf(current - amount, 0.0)
	posture_changed.emit(current, max_posture)
	if current <= 0.0:
		_regen_timer.stop()
		is_stunned = true
		_stun_timer.start(stun_time)
		broken.emit()
	else:
		_regen_timer.start(regen_delay)

## Fim do atordoamento (tempo acabou ou golpe de misericórdia): postura cheia de novo.
func end_stun() -> void:
	if not is_stunned:
		return
	_stun_timer.stop()
	is_stunned = false
	current = max_posture
	posture_changed.emit(current, max_posture)
	recovered.emit()

## Tempo que falta de atordoamento (a barra mostra).
func stun_left() -> float:
	return _stun_timer.time_left if is_stunned else 0.0

func _on_regen_delay_timeout() -> void:
	set_physics_process(true)

## Só roda enquanto a postura está voltando (ligado pelo RegenDelayTimer).
func _physics_process(delta: float) -> void:
	current = minf(current + regen_rate * delta, max_posture)
	posture_changed.emit(current, max_posture)
	if current >= max_posture:
		set_physics_process(false)
