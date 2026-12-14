extends Node
class_name PlayerResidual

## Eco Residual (GDD 7.4): a vida que você acabou de perder fica "ecoando" por um instante.
## Acertar inimigos com a espada nesse tempo recupera parte dela. Incentiva contra-atacar
## em vez de fugir.
##   - Cada dano recebido soma no residual e reinicia a janela (window_time).
##   - Cada golpe de espada que acerta recupera recover_ratio do dano causado, até o residual acabar.
##   - Quando a janela fecha (ou o player morre), o residual some.
## A HUD mostra o residual como o rastro claro da barra de vida.
## Nó filho: WindowTimer.

signal residual_changed(amount: int)
## Recuperou vida com um golpe (para feedback visual).
signal recovered(amount: int)

@export var window_time: float = 2.0
@export var recover_ratio: float = 0.25

@onready var window_timer: Timer = $WindowTimer

var player: Player
var amount: int = 0

func setup(p_player: Player) -> void:
	player = p_player
	window_timer.wait_time = window_time
	window_timer.timeout.connect(clear)

## Chamado pelo player quando leva dano e continua vivo.
func on_damaged(damage: int) -> void:
	_set_amount(amount + damage)
	window_timer.start()

## Chamado pelo PlayerCombat quando a espada acerta uma HurtBox.
func on_hit_dealt(damage: int) -> void:
	if amount <= 0 or player.is_dead:
		return
	var gain := mini(maxi(roundi(damage * recover_ratio), 1), amount)
	# Desconta sem avisar ainda: a vida precisa subir antes (heal() chama fit_to_missing_hp()),
	# senão a HUD veria por um instante "vida + residual" menor e encolheria o rastro.
	amount -= gain
	var healed := player.heal(gain)
	residual_changed.emit(amount)
	if healed > 0:
		recovered.emit(healed)

## O residual nunca passa do que falta para a vida cheia (ex.: depois de usar uma lasca).
func fit_to_missing_hp() -> void:
	_set_amount(mini(amount, player.max_hp - player.current_hp))

func clear() -> void:
	window_timer.stop()
	_set_amount(0)

func _set_amount(value: int) -> void:
	value = maxi(value, 0)
	if value == amount:
		return
	amount = value
	residual_changed.emit(amount)
