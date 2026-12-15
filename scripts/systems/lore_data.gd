extends Resource
class_name LoreData

## Um texto de lore do mundo (inscrição de uma lápide, por exemplo).
## Os arquivos ficam em data/lore/<id>.tres: para mudar o texto, edite o .tres no Godot
## (ou no editor de texto) — não precisa mexer em código nem regenerar as salas.

@export var id: String = ""
## Nome da inscrição, no topo da tela de leitura.
@export var title: String = ""
## O texto. Quebras de linha são mantidas (bom para versos).
@export_multiline var text: String = ""
## Linha pequena embaixo, em outra cor (ex.: "— inscrição raspada a cinzel"). Pode ficar vazia.
@export var signature: String = ""

const FOLDER: String = "res://data/lore/"

## Acha o texto pelo id; null (com aviso) se não existir.
static func find(lore_id: String) -> LoreData:
	var path := FOLDER + lore_id + ".tres"
	if not ResourceLoader.exists(path):
		push_warning("[LoreData] lore desconhecida: %s" % lore_id)
		return null
	return load(path) as LoreData
