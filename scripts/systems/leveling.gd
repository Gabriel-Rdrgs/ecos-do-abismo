extends RefCounted
class_name Leveling

## Subir de nível na Âncora de Eco (gasta Eco). Classe estática, como o CombatCalculator.
## Custo em curva "Souls": cada nível custa 12% a mais que o anterior.
##   nível 2: 135 · nível 3: 151 · nível 5: 190 · nível 10: 334 · nível 15: 589 · nível 20: 1038

const BASE_COST: float = 135.0
const GROWTH: float = 1.12

## Ordem em que aparecem na tela.
const STAT_KEYS: Array[String] = ["vigor", "stamina", "strength", "dexterity", "intelligence", "faith"]
const STAT_NAMES: Dictionary = {
	"vigor": "Vigor",
	"stamina": "Resistência",
	"strength": "Força",
	"dexterity": "Destreza",
	"intelligence": "Inteligência",
	"faith": "Fé",
}
## O que cada atributo faz hoje. Mudou a conta (PlayerStats, CombatCalculator, WeaponData)? Mude aqui também.
const STAT_HINTS: Dictionary = {
	"vigor": "Aumenta a vida máxima: +20 por ponto até 20, +10 até 35, +4 depois.",
	"stamina": "Aumenta a stamina máxima: +10 por ponto.",
	"strength": "Aumenta o dano das armas. Rende mais nas pesadas e na espada.",
	"dexterity": "Aumenta o dano das armas. Rende mais nas leves.",
	"intelligence": "Aumenta a mana máxima (+4) e o dano das magias. As arcanas mais fortes pedem INT.",
	"faith": "Aumenta a mana máxima (+4) e o dano sagrado dos ritos na lâmina. Os ritos pedem FÉ.",
}

## Eco para chegar ao nível target_level (a partir do anterior).
static func cost(target_level: int) -> int:
	return roundi(BASE_COST * pow(GROWTH, target_level - 2))

## Eco para subir `levels` níveis a partir de current_level.
static func total_cost(current_level: int, levels: int) -> int:
	var total := 0
	for i in range(1, levels + 1):
		total += cost(current_level + i)
	return total

static func points_in(pending: Dictionary) -> int:
	var n := 0
	for key: String in pending:
		n += int(pending[key])
	return n

## Gasta o Eco e aplica os pontos. Devolve false (e não muda nada) se o Eco não der.
static func apply(player: Player, pending: Dictionary) -> bool:
	var levels := points_in(pending)
	if levels <= 0:
		return false
	var price := total_cost(player.stats.level, levels)
	if player.eco < price:
		return false
	player._set_eco(player.eco - price)
	for key: String in pending:
		player.stats.set(key, int(player.stats.get(key)) + int(pending[key]))
	player.stats.level += levels
	player.apply_stats()
	return true
