extends Resource
class_name TalkPhase

## Uma fase das conversas de um NPC (NpcTalks; docs/01_game_design/roteiro_subtexto.md, seção 3):
## encontro, aprofundamento, desfecho... Entra quando todas as marcas de `requires` estão na história.

## Marcas da história (GameManager.story_flags) que abrem esta fase. Vazio = desde o começo.
## Uma conversa ouvida vira marca com o próprio id (ex.: "liriel_conversa_3").
@export var requires: PackedStringArray = PackedStringArray()
## Conversas da fase (ids de data/dialog/), na ordem em que aparecem pela primeira vez.
@export var talks: PackedStringArray = PackedStringArray()
## true: as conversas das fases anteriores param de aparecer (ex.: no desfecho, a Liriel não oferece
## mais o rito). false: elas continuam na roda, junto com as novas.
@export var replaces_previous: bool = false

func is_open() -> bool:
	for flag in requires:
		if not GameManager.has_flag(flag):
			return false
	return true
