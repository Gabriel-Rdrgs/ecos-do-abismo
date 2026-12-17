extends Resource
class_name ItemData

## Um item mostrado no Inventário (docs/02_technical/inventario.md), com descrição e lore.
## As magias e relíquias usam MemoryData (data/memories); aqui fica o resto: Eco, âmbar, fragmentos,
## habilidades, objetos. Os consumíveis (ConsumableData, data/consumables) herdam daqui.
## Os arquivos ficam em data/items/<id>.tres (para habilidades, o id é o da PlayerAbilities, ex.: "dash").
## Para mudar um texto, edite o .tres. A ordem na tela vem de ItemCatalog.ORDER.

## Aba do inventário. A aba "Objetos" junta KEY e MATERIAL (dev, 17/12); separar depois é só mudar a tela.
## RESOURCE: não entra na grade (Eco aparece no topo; Fragmentos viram espaços de Memória ao pegar).
enum Category { CONSUMABLE, KEY, MATERIAL, ABILITY, RESOURCE }

@export var id: String = ""
@export var display_name: String = ""
## Ícone (o do HUD, da habilidade etc.).
@export var icon: Texture2D
## O que faz (texto de jogo).
@export_multiline var description: String = ""
## O que é (texto poético). A tela mostra entre aspas, em outra cor.
@export_multiline var lore: String = ""
@export var category: Category = Category.MATERIAL
## Quantos dá para carregar (0 = sem limite).
@export var max_carry: int = 0
## Item que é uma marca da história (ex.: os mapas do Cálamo): o jogador tem o item se tem a marca.
@export var owned_flag: String = ""
## ...e deixa de ter quando esta marca aparece (ex.: o pergaminho entregue à Elowen).
@export var gone_flag: String = ""

const FOLDER: String = "res://data/items/"

static func find(item_id: String) -> ItemData:
	var path := FOLDER + item_id + ".tres"
	if not ResourceLoader.exists(path):
		push_warning("[ItemData] item desconhecido: %s" % item_id)
		return null
	return load(path) as ItemData

## Item de marca (owned_flag): o jogador tem? false para itens de quantidade.
func owned_by_flags() -> bool:
	if owned_flag.is_empty() or not GameManager.has_flag(owned_flag):
		return false
	return gone_flag.is_empty() or not GameManager.has_flag(gone_flag)
