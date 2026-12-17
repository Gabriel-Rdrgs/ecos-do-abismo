extends Resource
class_name NpcTalks

## As conversas curtas de um NPC ("Conversar"), por fase (data/talks/<npc>.tres; roteiro_subtexto.md):
## fase 0 é o encontro; as seguintes abrem com marcas da história (TalkPhase.requires).
## A fase atual é a última aberta. A roda junta as conversas dela e das anteriores (até uma fase com
## `replaces_previous`). Conversa ainda não ouvida vem primeiro, na ordem; depois, todas em roda.
## Ouvir uma conversa marca a história com o id dela (vai para o save), e é isso que abre as fases seguintes.
## Quem usa: TalkingNpc (Liriel, Elowen) e Calamo.

@export var npc_id: String = ""
@export var phases: Array[TalkPhase] = []

const FOLDER := "res://data/talks/"

## Próxima conversa de cada NPC na roda (não vai para o save: a roda recomeça ao abrir o jogo).
static var _turn: Dictionary = {}

## Acha as conversas do NPC; null (com aviso) se não existir.
static func find(id: String) -> NpcTalks:
	var path := FOLDER + id + ".tres"
	if not ResourceLoader.exists(path):
		push_warning("[NpcTalks] NPC sem conversas: %s" % id)
		return null
	return load(path) as NpcTalks

## Índice da fase atual (-1 se nenhuma abriu).
func phase() -> int:
	var current := -1
	for i in phases.size():
		if phases[i].is_open():
			current = i
	return current

## Conversas que podem aparecer agora, na ordem.
func pool() -> Array[String]:
	var list: Array[String] = []
	var current := phase()
	if current < 0:
		return list
	var first := current
	while first > 0 and not phases[first].replaces_previous:
		first -= 1
	for i in range(first, current + 1):
		if phases[i].is_open() or i == current:
			for id in phases[i].talks:
				list.append(id)
	return list

## A próxima conversa ("" se não há nenhuma). Não marca como ouvida: isso é heard(), ao fechar a caixa.
func next() -> String:
	var forgotten := RiteOfRelief.forgotten_talk(npc_id) # o Rito do Alívio: começa sem conhecer o jogador
	if forgotten != "":
		return forgotten
	var list := pool()
	if list.is_empty():
		return ""
	for id in list:
		if not GameManager.has_flag(id):
			return id
	var i: int = _turn.get(npc_id, 0)
	_turn[npc_id] = i + 1
	return list[i % list.size()]

## A conversa foi ouvida (a caixa fechou): marca na história (abre as fases que pedem por ela).
func heard(dialog_id: String) -> void:
	if dialog_id != "" and dialog_id == RiteOfRelief.forgotten_talk(npc_id):
		RiteOfRelief.remembered(npc_id)
		return
	for p in phases:
		if p.talks.has(dialog_id):
			GameManager.set_flag(dialog_id)
			return
