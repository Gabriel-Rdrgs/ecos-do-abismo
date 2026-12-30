extends Node
class_name PlayerAmber

## Cura do player: Lascas de Âmbar (nó "Amber"). Conceito no GDD 7.4.
## Apertar "heal" (Q / X no controle) usa uma lasca: o player aperta o âmbar contra a runa do peito.
##   - use_time: tempo exposto até a cura acontecer (a lasca se esfarela). Dano antes disso
##     interrompe: sem cura, e a lasca já foi gasta.
##   - recover_time: braço descendo depois da cura; ainda sem outras ações.
## Cada lasca cura `heal_ratio` da vida máxima (30%). Recarga híbrida (diretrizes HK, seção 5):
## todas ao descansar e ao renascer; LUTANDO, uma de cada vez: o dano causado a inimigos enche a
## `charge` da próxima lasca gasta. 1 lasca = `charge_hits` golpes leves da ESPADA no nível atual
## (contado em dano, então se equilibra entre as armas). Magia conta `magic_charge_ratio`; parry
## perfeito dá `parry_charge_hits` golpe; o golpe de misericórdia conta inteiro. Quem chama:
## PlayerCombat (golpe e onda), PlayerMercy, PlayerParry (via player.gd) e PlayerMagic (projéteis).
## A carga atravessa as salas (GameManager, "amber_charge") e zera ao descansar, renascer ou encher.
## Com o Âmbar Arcano (Memória), a cura devolve também mana; interrompida, não devolve nada.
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
## A carga da próxima lasca mudou (0..1; 0 também quando não há lasca gasta).
signal charge_changed(ratio: float)
## Uma lasca voltou lutando (brilho e som na HUD).
signal shard_recharged
## Âmbar de Colosso carregado (ainda não queimado na Âncora).
signal raw_changed(count: int)

## Lascas no começo do jogo (sem Veios de Âmbar).
@export var base_shards: int = 3
## Quanto cada lasca cura: fração da vida máxima.
@export var heal_ratio: float = 0.30
## Tempo exposto até a cura (andando devagar; dano antes disso perde a lasca).
@export var use_time: float = 0.9
@export var recover_time: float = 0.3
## Velocidade de andar durante a cura (fração da normal).
@export var heal_move_factor: float = 0.25
@export_group("Recarga lutando")
## Golpes leves da espada (no nível atual) para encher uma lasca.
@export var charge_hits: float = 15.0
## Fração do dano de magia que conta (senão cura de longe, sem risco).
@export var magic_charge_ratio: float = 0.5
## Bônus do parry perfeito, em golpes leves da espada.
@export var parry_charge_hits: float = 1.0
@export_group("")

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
## Dano acumulado para a próxima lasca gasta (ver charge_needed()).
var charge: float = 0.0

func setup(p_player: Player) -> void:
	player = p_player
	use_timer.wait_time = use_time
	recover_timer.wait_time = recover_time
	use_timer.timeout.connect(_on_use_timer_timeout)
	recover_timer.timeout.connect(_on_recover_timer_timeout)
	Inventory.changed.connect(_on_inventory_changed)
	player.parry.succeeded.connect(_on_parry_succeeded)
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

## Golpe nesta HurtBox enche a lasca? Só inimigos de verdade (a HurtBox pertence a um EnemyBase,
## inclusive partes como a Mão do Cristal Vivo): boneco de treino, sinos, paredes e espinhos não.
static func is_charge_target(area: Area2D) -> bool:
	return area != null and area.owner is EnemyBase

## Quanto a lasca cura com a vida máxima de agora (antes das Memórias).
func heal_amount() -> int:
	return maxi(roundi(player.max_hp * heal_ratio), 1)

## Dano para encher uma lasca: charge_hits golpes leves da espada com os atributos de agora.
func charge_needed() -> float:
	return charge_hits * CombatCalculator.calculate_physical_damage(player.stats, null)

## Dano causado a um inimigo (já ponderado: magia × magic_charge_ratio, quem chama decide).
## Enche a próxima lasca gasta; sobra passa para a seguinte. Sem lasca gasta, nada acontece.
func add_charge(damage: float) -> void:
	if damage <= 0.0 or player == null or player.is_dead or current_shards >= max_shards:
		return
	charge += damage
	var needed := charge_needed()
	while charge >= needed and current_shards < max_shards:
		charge -= needed
		_set_current(current_shards + 1)
		shard_recharged.emit()
	if current_shards >= max_shards:
		charge = 0.0
	charge_changed.emit(charge_ratio())

## Dano de magia num inimigo: conta só uma parte.
func add_magic_charge(damage: float) -> void:
	add_charge(damage * magic_charge_ratio)

## Parry perfeito: bônus fixo de carga.
func add_parry_charge() -> void:
	add_charge(parry_charge_hits * CombatCalculator.calculate_physical_damage(player.stats, null))

## 0..1: quanto da próxima lasca já encheu.
func charge_ratio() -> float:
	if current_shards >= max_shards:
		return 0.0
	return clampf(charge / maxf(charge_needed(), 1.0), 0.0, 1.0)

## Ao trocar de sala: a carga que vinha da sala anterior.
func set_charge(value: float) -> void:
	charge = maxf(value, 0.0) if current_shards < max_shards else 0.0
	charge_changed.emit(charge_ratio())

## Limite global de curas no jogo completo (3 iniciais + até 12 Veios de Âmbar).
const MAX_SHARDS: int = 15

## Veio de Âmbar coletado: +1 no máximo (até MAX_SHARDS = 15) e uma lasca a mais agora.
func add_upgrade() -> void:
	var cap_upgrades := maxi(MAX_SHARDS - base_shards, 0)
	upgrades = mini(upgrades + 1, cap_upgrades)
	max_shards = mini(base_shards + upgrades, MAX_SHARDS)
	_set_current(current_shards + 1)

## Pegou um Veio de Âmbar: mais um Âmbar de Colosso para queimar na Âncora.
func add_raw() -> void:
	Inventory.add(Inventory.AMBER_RAW)

func set_raw(value: int) -> void:
	Inventory.set_count(Inventory.AMBER_RAW, maxi(value, 0))

func _on_inventory_changed(item_id: String) -> void:
	if item_id == Inventory.AMBER_RAW or item_id.is_empty():
		raw_changed.emit(raw)

## Queimou um Âmbar de Colosso na Âncora: vira +1 lasca máxima. false se não tinha nenhum ou já está no teto.
func offer() -> bool:
	if raw <= 0 or max_shards >= MAX_SHARDS:
		return false
	set_raw(raw - 1)
	add_upgrade()
	return true

## Usado ao carregar o save.
func set_upgrades(amount: int) -> void:
	var cap_upgrades := maxi(MAX_SHARDS - base_shards, 0)
	upgrades = clampi(amount, 0, cap_upgrades)
	max_shards = mini(base_shards + upgrades, MAX_SHARDS)
	_set_current(max_shards)

## Usado ao trocar de sala: o player novo fica com as lascas que tinha na sala anterior.
func set_current_shards(value: int) -> void:
	_set_current(value)

func _set_current(value: int) -> void:
	current_shards = clampi(value, 0, max_shards)
	if current_shards >= max_shards and charge > 0.0:
		charge = 0.0 # cheio (descansou, renasceu): a carga some
		charge_changed.emit(0.0)
	shards_changed.emit(current_shards, max_shards)

func _on_parry_succeeded(_attacker: Node2D) -> void:
	add_parry_charge()

func _on_use_timer_timeout() -> void:
	_healed = true
	heal_applied.emit(player.heal(roundi(heal_amount() * player.memories.modifier(&"amber_heal"))))
	player.gain_mana(roundi(player.memories.strongest(&"amber_mana"))) # Âmbar Arcano
	recover_timer.start()

func _on_recover_timer_timeout() -> void:
	is_healing = false
	heal_finished.emit()
