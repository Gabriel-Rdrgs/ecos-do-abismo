extends Resource
class_name ShopData

## Uma loja de NPC (data/shops/<id>.tres): quem vende, o que vende e as falas da tela de compra.
## Quem abre: TalkingNpc (opção "Comprar"). As regras de compra ficam em Shop (classe estática).

@export var id: String = ""
@export var keeper_name: String = ""
@export var stock: Array[ShopItem] = []
## Fala no topo da tela ao abrir.
@export_multiline var greeting: String = ""
## Fala depois de uma compra.
@export_multiline var bought_line: String = ""
## Fala quando falta Eco.
@export_multiline var poor_line: String = ""

const FOLDER := "res://data/shops/"

static func find(shop_id: String) -> ShopData:
	var path := FOLDER + shop_id + ".tres"
	if not ResourceLoader.exists(path):
		push_warning("[ShopData] loja desconhecida: %s" % shop_id)
		return null
	return load(path) as ShopData

## Itens que aparecem agora (os que pedem uma marca só depois dela).
func visible_stock() -> Array[ShopItem]:
	var items: Array[ShopItem] = []
	for item in stock:
		if item.required_flag == "" or GameManager.has_flag(item.required_flag):
			items.append(item)
	return items
