extends RefCounted
class_name WeaponTuning

## Afinação de armas (Marta, a Afinadora; docs/01_game_design/npcs_interativos.md, 1.5). Classe estática com as regras:
## cada arma vai de +1 a +5; cada nível soma 10% ao dano base (WeaponData.TUNING_BONUS, aplicado no CombatCalculator).
## Custa Lascas de Eco (espalhadas pelo mundo) e Eco (régua: uma área rende ~900 em inimigos comuns); o +5 pede uma Lasca Pura (só de chefe opcional).
## O nível de cada arma fica no PlayerWeapons (save). Quem mostra: TuningScreen.

const SHARD := "lasca_de_eco"
const PURE := "lasca_pura"
const MAX_LEVEL := 5
## Preço de cada nível, do +1 ao +5. Uma arma inteira: 10 Lascas de Eco e 1 Lasca Pura.
const COSTS: Array[Dictionary] = [
	{"shards": 1, "pure": 0, "eco": 600},
	{"shards": 2, "pure": 0, "eco": 1500},
	{"shards": 3, "pure": 0, "eco": 2600},
	{"shards": 4, "pure": 0, "eco": 4200},
	{"shards": 0, "pure": 1, "eco": 6500},
]

enum Block { OK, MAX, NO_SHARDS, NO_PURE, NO_ECO }

## O preço do próximo nível de uma arma que está em `level` ({} se já está no máximo).
static func next_cost(level: int) -> Dictionary:
	return COSTS[level] if level >= 0 and level < MAX_LEVEL else {}

## O que impede de afinar agora (OK = nada).
static func block_reason(player: Player, weapon_id: StringName) -> Block:
	var cost := next_cost(player.weapons.tuning(weapon_id))
	if cost.is_empty():
		return Block.MAX
	if Inventory.count(SHARD) < int(cost["shards"]):
		return Block.NO_SHARDS
	if Inventory.count(PURE) < int(cost["pure"]):
		return Block.NO_PURE
	if player.eco < int(cost["eco"]):
		return Block.NO_ECO
	return Block.OK

## Sobe um nível: gasta tudo, muda a arma e salva. false (e nada muda) se faltar alguma coisa.
static func tune(player: Player, weapon_id: StringName) -> bool:
	if not player.weapons.knows(weapon_id) or block_reason(player, weapon_id) != Block.OK:
		return false
	var level := player.weapons.tuning(weapon_id)
	var cost := next_cost(level)
	if not player.spend_eco(int(cost["eco"])):
		return false
	Inventory.remove(SHARD, int(cost["shards"]))
	Inventory.remove(PURE, int(cost["pure"]))
	player.weapons.set_tuning(weapon_id, level + 1)
	GameManager.save_progress()
	return true
