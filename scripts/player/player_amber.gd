extends Node
class_name PlayerAmber

## Cura do player: Lascas de Âmbar (nó "Amber"). Conceito no GDD 7.4.
## Apertar "heal" (Q / X no controle) usa uma lasca: o player aperta o âmbar contra a runa do peito.
##   - use_time: tempo exposto até a cura acontecer (a lasca se esfarela). Dano antes disso
##     interrompe: sem cura, e a lasca já foi gasta.
##   - recover_time: braço descendo depois da cura; ainda sem outras ações.
## Recarregam ao descansar e ao renascer. O Veio de Âmbar dá um "Âmbar de Colosso" (carregado,
## `raw`); só ao queimá-lo numa Âncora de Eco (menu da Âncora) ele vira +1 lasca máxima.
## O Âmbar de Colosso fica na bolsa (autoload Inventory); `raw` e `raw_changed` só repassam.
## Nós filhos: UseTimer, RecoverTimer.

signal shards_changed(current: int, maximum: int)
signal heal_started
## A cura aconteceu (é aqui que o efeito de luz toca).
signal heal_applied(healed: int)
## Acabou a animação inteira (fim da recuperação).
signal heal_finished
signal heal_interrupted
## Âmbar de Colosso carregado (ainda não queimado na Âncora).
signal raw_changed(count: int)

## Lascas no começo do jogo (sem Veios de Âmbar).
@export var base_shards: int = 3
@export var heal_amount: int = 150
@export var use_time: float = 0.45
@export var recover_time: float = 0.3
## Velocidade de andar durante a cura (fração da normal).
@export var heal_move_factor: float = 0.25

@onready var use_timer: Timer = $UseTimer
@onready var recover_timer: Timer = $RecoverTimer

var player: Player
## Veios de Âmbar já coletados (vai no save).
var upgrades: int = 0
## Âmbar de Colosso carregado, à espera de ser queimado numa Âncora (fica no Inventory).
var raw: int:
	get:
		return Inventory.count(Inventory.AMBER_RAW)
var max_shards: int
var current_shards: int
## true do aperto da tecla até o fim da recuperação.
var is_healing: bool = false
var _healed: bool = false

func setup(p_player: Player) -> void:
	player = p_player
	use_timer.wait_time = use_time
	recover_timer.wait_time = recover_time
	use_timer.timeout.connect(_on_use_timer_timeout)
	recover_timer.timeout.connect(_on_recover_timer_timeout)
	Inventory.changed.connect(_on_inventory_changed)
	set_upgrades(upgrades)

func try_use() -> void:
	if is_healing or current_shards <= 0:
		return
	if player.current_hp >= player.max_hp:
		return # vida cheia: não gasta lasca à toa
	if player.is_dead or player.is_dashing or not player.can_attack or not player.can_cast_spell:
		return
	if not player.is_on_floor() or not player.hurt_timer.is_stopped():
		return
	_set_current(current_shards - 1)
	is_healing = true
	_healed = false
	use_timer.start()
	heal_started.emit()

## Levou dano ou morreu: antes da cura, ela não acontece (a lasca já foi gasta);
## na recuperação, a cura já veio e só a animação é cortada.
func interrupt() -> void:
	if not is_healing:
		return
	is_healing = false
	use_timer.stop()
	recover_timer.stop()
	if _healed:
		heal_finished.emit()
	else:
		heal_interrupted.emit()

func refill() -> void:
	_set_current(max_shards)

## Veio de Âmbar coletado: +1 no máximo e uma lasca a mais agora.
func add_upgrade() -> void:
	upgrades += 1
	max_shards = base_shards + upgrades
	_set_current(current_shards + 1)

## Pegou um Veio de Âmbar: mais um Âmbar de Colosso para queimar na Âncora.
func add_raw() -> void:
	Inventory.add(Inventory.AMBER_RAW)

func set_raw(value: int) -> void:
	Inventory.set_count(Inventory.AMBER_RAW, maxi(value, 0))

func _on_inventory_changed(item_id: String) -> void:
	if item_id == Inventory.AMBER_RAW or item_id.is_empty():
		raw_changed.emit(raw)

## Queimou um Âmbar de Colosso na Âncora: vira +1 lasca máxima. false se não tinha nenhum.
func offer() -> bool:
	if raw <= 0:
		return false
	set_raw(raw - 1)
	add_upgrade()
	return true

## Usado ao carregar o save.
func set_upgrades(amount: int) -> void:
	upgrades = maxi(amount, 0)
	max_shards = base_shards + upgrades
	_set_current(max_shards)

## Usado ao trocar de sala: o player novo fica com as lascas que tinha na sala anterior.
func set_current_shards(value: int) -> void:
	_set_current(value)

func _set_current(value: int) -> void:
	current_shards = clampi(value, 0, max_shards)
	shards_changed.emit(current_shards, max_shards)

func _on_use_timer_timeout() -> void:
	_healed = true
	heal_applied.emit(player.heal(roundi(heal_amount * player.memories.modifier(&"amber_heal"))))
	recover_timer.start()

func _on_recover_timer_timeout() -> void:
	is_healing = false
	heal_finished.emit()
