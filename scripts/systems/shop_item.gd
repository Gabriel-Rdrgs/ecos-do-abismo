extends Resource
class_name ShopItem

## Um item à venda numa loja (ShopData): uma Memória (magia, rito; compra uma vez) ou um consumível
## do cinto (compra um por vez, até o máximo que dá para carregar).

enum Kind { MEMORY, CONSUMABLE, MAP, LAST_ECHO }

@export var kind: Kind = Kind.MEMORY
## id da Memória (data/memories), do consumível (data/consumables) ou do mapa (data/items).
@export var item_id: String = ""
## Preço em Eco (do consumível: de cada um).
@export var price: int = 0
## Só aparece com esta marca na história (ex.: o pergaminho do Dardo Errante). Vazio = sempre.
@export var required_flag: String = ""
## Último Eco: qual Vagante (LastEchoes). Entregue uma vez só.
@export var echo_id: String = ""
## Texto poético nesta loja, no lugar do `lore` do item (vazio = o do item).
@export var shop_lore: String = ""

func is_consumable() -> bool:
	return kind == Kind.CONSUMABLE

func is_map() -> bool:
	return kind == Kind.MAP

func is_last_echo() -> bool:
	return kind == Kind.LAST_ECHO

## O recurso do item (MemoryData, ConsumableData ou ItemData); null se o id não existe.
func data() -> Resource:
	if is_consumable():
		return ConsumableData.find(item_id)
	if is_map() or is_last_echo():
		return ItemCatalog.find(item_id)
	return MemoryCatalog.find(item_id)

func display_name() -> String:
	var d := data()
	return d.get("display_name") if d != null else item_id

func icon() -> Texture2D:
	var d := data()
	return d.get("icon") if d != null else null
