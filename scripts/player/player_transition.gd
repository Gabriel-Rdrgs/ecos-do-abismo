extends Node
class_name PlayerTransition

## Andar automático nas portas entre salas (nó "Transition", filho WalkTimer).
##   - exit(direção): o player passou pela RoomExit e continua andando sozinho para fora
##     da tela enquanto ela escurece. Não tem volta: a sala troca logo depois.
##   - enter(direção, tempo): na sala nova, ele entra andando sozinho por `tempo` segundos
##     enquanto a tela clareia, e então o controle volta para o jogador.
##   - hold() / release(): parado sem controle (cenas como o despertar da sala 0 e a visão).
## Enquanto is_active: input ignorado (o player.gd usa walk_direction) e sem levar dano.

signal finished

@onready var walk_timer: Timer = $WalkTimer

var player: Player
var is_active: bool = false
## Para onde anda sozinho: 1 direita, -1 esquerda.
var walk_direction: int = 0

func setup(p_player: Player) -> void:
	player = p_player
	walk_timer.one_shot = true
	walk_timer.timeout.connect(_on_walk_timer_timeout)

func exit(direction: int) -> void:
	_start(direction)
	walk_timer.stop() # anda até a cena trocar

func enter(direction: int, walk_time: float) -> void:
	if walk_time <= 0.0:
		return
	_start(direction)
	walk_timer.start(walk_time)

## Prende o player parado (sem input e sem dano) até release().
func hold() -> void:
	walk_timer.stop()
	is_active = true
	walk_direction = 0

func release() -> void:
	walk_timer.stop()
	is_active = false
	walk_direction = 0

func _start(direction: int) -> void:
	is_active = true
	walk_direction = direction
	player.face(direction)

func _on_walk_timer_timeout() -> void:
	is_active = false
	walk_direction = 0
	finished.emit()
