extends Resource
class_name ItemData

## Um item ou habilidade mostrado no Inventário (menu de pausa > Inventário), com descrição e lore.
## As magias e relíquias usam MemoryData (data/memories); aqui fica o resto: Eco, âmbar, fragmentos,
## habilidades. Os arquivos ficam em data/items/<id>.tres (para habilidades, o id é o da
## PlayerAbilities, ex.: "dash"). Para mudar um texto, edite o .tres.

@export var id: String = ""
@export var display_name: String = ""
## Ícone (o do HUD, da habilidade etc.).
@export var icon: Texture2D
## O que faz (texto de jogo).
@export_multiline var description: String = ""
## O que é (texto poético). A tela mostra entre aspas, em outra cor.
@export_multiline var lore: String = ""

const FOLDER: String = "res://data/items/"

static func find(item_id: String) -> ItemData:
	var path := FOLDER + item_id + ".tres"
	if not ResourceLoader.exists(path):
		push_warning("[ItemData] item desconhecido: %s" % item_id)
		return null
	return load(path) as ItemData
