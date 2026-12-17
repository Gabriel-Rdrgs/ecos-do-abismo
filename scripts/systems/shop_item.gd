extends Resource
class_name ShopItem

## Um item à venda numa loja (ShopData): uma Memória (magia, rito; compra uma vez) ou um consumível
## do cinto (compra um por vez, até o máximo que dá para carregar).

enum Kind { MEMORY, CONSUMABLE }

@export var kind: Kind = Kind.MEMORY
## id da Memória (data/memories) ou do consumível (data/consumables).
@export var item_id: String = ""
## Preço em Eco (do consumível: de cada um).
@export var price: int = 0
## Só aparece com esta marca na história (ex.: o pergaminho do Dardo Errante). Vazio = sempre.
@export var required_flag: String = ""

func is_consumable() -> bool:
	return kind == Kind.CONSUMABLE

## O recurso do item (MemoryData ou ConsumableData); null se o id não existe.
func data() -> Resource:
	return ConsumableData.find(item_id) if is_consumable() else MemoryCatalog.find(item_id)

func display_name() -> String:
	var d := data()
	return d.get("display_name") if d != null else item_id

func icon() -> Texture2D:
	var d := data()
	return d.get("icon") if d != null else null
