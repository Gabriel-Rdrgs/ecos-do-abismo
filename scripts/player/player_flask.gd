extends Node
class_name PlayerFlask

## Frascos de cura do player (nó "Flask").
## Apertar "heal" (tecla Q) bebe um frasco: o player fica quase parado por drink_time e,
## no fim, recupera heal_amount de HP. Levar dano no meio interrompe e o frasco é perdido.
## Recarregam ao descansar e ao renascer. Cada Fragmento de Frasco coletado dá +1 frasco máximo.
## Nó filho: DrinkTimer.

signal flasks_changed(current: int, maximum: int)
signal drink_started
signal drink_finished(healed: int)
signal drink_interrupted

## Frascos no começo do jogo (sem fragmentos).
@export var base_flasks: int = 3
@export var heal_amount: int = 150
## Tempo bebendo antes da cura acontecer (o jogador fica exposto).
@export var drink_time: float = 0.7
## Velocidade de andar enquanto bebe (fração da normal).
@export var drink_move_factor: float = 0.25

@onready var drink_timer: Timer = $DrinkTimer

var player: Player
## Fragmentos de frasco já coletados (vai no save).
var upgrades: int = 0
var max_flasks: int
var current_flasks: int
var is_drinking: bool = false

func setup(p_player: Player) -> void:
	player = p_player
	drink_timer.wait_time = drink_time
	drink_timer.timeout.connect(_on_drink_timer_timeout)
	set_upgrades(upgrades)

func try_drink() -> void:
	if is_drinking or current_flasks <= 0:
		return
	if player.current_hp >= player.max_hp:
		return # vida cheia: não gasta frasco à toa
	if player.is_dead or player.is_dashing or not player.can_attack or not player.can_cast_spell:
		return
	if not player.is_on_floor() or not player.hurt_timer.is_stopped():
		return
	_set_current(current_flasks - 1)
	is_drinking = true
	drink_timer.start()
	drink_started.emit()

## Levou dano ou morreu bebendo: a cura não acontece (o frasco já foi gasto).
func interrupt() -> void:
	if not is_drinking:
		return
	is_drinking = false
	drink_timer.stop()
	drink_interrupted.emit()

func refill() -> void:
	_set_current(max_flasks)

## Fragmento de Frasco coletado: +1 no máximo e um frasco cheio a mais agora.
func add_upgrade() -> void:
	upgrades += 1
	max_flasks = base_flasks + upgrades
	_set_current(current_flasks + 1)

## Usado ao carregar o save.
func set_upgrades(amount: int) -> void:
	upgrades = maxi(amount, 0)
	max_flasks = base_flasks + upgrades
	_set_current(max_flasks)

func _set_current(value: int) -> void:
	current_flasks = clampi(value, 0, max_flasks)
	flasks_changed.emit(current_flasks, max_flasks)

func _on_drink_timer_timeout() -> void:
	is_drinking = false
	var healed := player.heal(heal_amount)
	drink_finished.emit(healed)
