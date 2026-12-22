extends RefCounted
class_name Shop

## Regras de compra (classe estática, como o CombatCalculator). A tela (ShopScreen) só mostra.
## - Memória: gasta o Eco e passa a ser conhecida (equipa na Âncora). Compra sem ter o atributo
##   (como nos Souls): o requisito vale para equipar. Uma vez só.
## - Estilhaço de Casca: uma vez só por loja (`sold_flag`); conta na hora e salva.
## - Consumível: um por compra, para o cinto (PlayerBelt), até o máximo que dá para carregar.

const OK := ""
const OWNED := "Já aprendida."
const FULL := "Bolsa cheia."
const NO_ECO := "Eco insuficiente."
const UNKNOWN := "Indisponível."

## Motivo de não poder comprar (OK = "" pode).
static func block_reason(item: ShopItem, player: Player) -> String:
	if item == null or item.data() == null:
		return UNKNOWN
	if item.is_consumable():
		if player.belt.room_for(item.item_id) <= 0:
			return FULL
	elif item.is_map():
		var flag := str(item.data().get("owned_flag"))
		if not flag.is_empty() and GameManager.has_flag(flag):
			return OWNED
	elif item.is_shell_shard():
		if GameManager.has_flag(item.sold_flag):
			return OWNED
	elif player.memories.known.has(item.item_id):
		return OWNED
	if player.eco < item.price:
		return NO_ECO
	return OK

## Compra: true se deu certo. O que foi comprado vai para o save no próximo descanso ou troca de
## sala, como tudo que o player carrega.
static func buy(item: ShopItem, player: Player) -> bool:
	if block_reason(item, player) != OK:
		return false
	player.spend_eco(item.price)
	if item.is_consumable():
		player.belt.add(item.item_id, 1)
	elif item.is_map():
		var flag := str(item.data().get("owned_flag"))
		if not flag.is_empty():
			GameManager.set_flag(flag)
			GameManager.save_progress()
	elif item.is_shell_shard():
		player.add_shell_shard()
		GameManager.set_flag(item.sold_flag)
		GameManager.save_progress()
	else:
		player.memories.learn(item.item_id)
	return true
