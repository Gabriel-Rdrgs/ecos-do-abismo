extends RefCounted
class_name Shop

## Regras de compra (classe estática, como o CombatCalculator). A tela (ShopScreen) só mostra.
## Comprar uma Memória: gasta o Eco carregado e a Memória passa a ser conhecida (equipa na Âncora).
## Dá para comprar sem ter o atributo (como nos Souls): o requisito vale para equipar.

const OK := ""
const OWNED := "Já aprendida."
const NO_ECO := "Eco insuficiente."
const UNKNOWN := "Indisponível."

## Motivo de não poder comprar (OK = "" pode).
static func block_reason(item: ShopItem, player: Player) -> String:
	if item == null or MemoryCatalog.find(item.memory_id) == null:
		return UNKNOWN
	if player.memories.known.has(item.memory_id):
		return OWNED
	if player.eco < item.price:
		return NO_ECO
	return OK

## Compra: true se deu certo. O Eco e a Memória vão para o save no próximo descanso ou troca de
## sala, como tudo que o player carrega.
static func buy(item: ShopItem, player: Player) -> bool:
	if block_reason(item, player) != OK:
		return false
	player.spend_eco(item.price)
	player.memories.learn(item.memory_id)
	return true
