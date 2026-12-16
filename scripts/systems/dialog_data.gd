extends Resource
class_name DialogData

## Uma conversa com um NPC: quem fala e as falas, uma por vez (DialogBox).
## Os arquivos ficam em data/dialog/<id>.tres: para mudar uma fala, edite o .tres (no Godot ou no editor
## de texto), sem mexer em código.
## Fala que começa com "> " é um aviso do jogo (outra cor, sem o nome de quem fala), ex.: um item recebido.

@export var id: String = ""
## Nome que aparece em cima da caixa.
@export var speaker: String = ""
@export var lines: PackedStringArray = PackedStringArray()

const FOLDER: String = "res://data/dialog/"
const NOTE_PREFIX: String = "> "

## Acha a conversa pelo id; null (com aviso) se não existir.
static func find(dialog_id: String) -> DialogData:
	var path := FOLDER + dialog_id + ".tres"
	if not ResourceLoader.exists(path):
		push_warning("[DialogData] conversa desconhecida: %s" % dialog_id)
		return null
	return load(path) as DialogData
