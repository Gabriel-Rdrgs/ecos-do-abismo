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

## Próxima fala de cada lista em roda (não vai para o save).
static var _turn: Dictionary = {}

## Acha a conversa pelo id; null (com aviso) se não existir.
static func find(dialog_id: String) -> DialogData:
	var path := FOLDER + dialog_id + ".tres"
	if not ResourceLoader.exists(path):
		push_warning("[DialogData] conversa desconhecida: %s" % dialog_id)
		return null
	return load(path) as DialogData

## Uma fala por vez de uma lista, em roda (ex.: as saudações "<npc>_saudacao", uma por visita).
## "" se a lista não existir.
static func next_line_of(dialog_id: String) -> String:
	var data := find(dialog_id)
	if data == null or data.lines.is_empty():
		return ""
	var i: int = _turn.get(dialog_id, 0)
	_turn[dialog_id] = i + 1
	return data.lines[i % data.lines.size()]
