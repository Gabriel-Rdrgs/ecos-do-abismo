extends Node

## "Sensação de impacto" (juice), global como autoload `GameFeel`:
##   - hitstop(seg): o jogo quase para por um instante (Engine.time_scale) — o golpe "pesa";
##   - shake(força, seg): pede um tremor à câmera (a GameCamera escuta shake_requested).
## Quem chama: PlayerCombat (acerto), EnemyBase (morte), PlayerDefense (dano), Player (pouso pesado).

signal shake_requested(strength: float, duration: float)

## Velocidade do jogo durante o hitstop (0,05 = quase parado, mas sem congelar animações de vez).
@export var hitstop_time_scale: float = 0.05

var _timer: Timer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.ignore_time_scale = true # conta em tempo real, senão o próprio hitstop o atrasaria
	add_child(_timer)
	_timer.timeout.connect(_on_timer_timeout)

## Pausa curtinha. Se já houver uma mais longa rolando, não encurta.
func hitstop(duration: float) -> void:
	if duration <= 0.0:
		return
	if not _timer.is_stopped() and _timer.time_left >= duration:
		return
	Engine.time_scale = hitstop_time_scale
	_timer.start(duration)

func shake(strength: float, duration: float) -> void:
	shake_requested.emit(strength, duration)

func _on_timer_timeout() -> void:
	Engine.time_scale = 1.0
