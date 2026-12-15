extends Resource
class_name CutsceneData

## Uma cutscene inteira: a lista de quadros. Arquivos em data/cutscenes/<id>.tres.
## Para mudar o texto ou o tempo de um quadro, abra o .tres no Godot (Inspector) — sem código.
## Roteiro: docs/01_game_design/roteiro_cutscenes.md.

@export var id: String = ""
@export var shots: Array[CutsceneShot] = []
## Escurecer no fim (s).
@export var fade_out: float = 1.6
## Música durante a cutscene (id do AudioManager.MUSIC). Vazio = não mexe na música.
@export var music: StringName = &""
