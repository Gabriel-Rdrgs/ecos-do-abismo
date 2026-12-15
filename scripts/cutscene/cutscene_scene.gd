extends Node
class_name CutsceneScene

## Cena que só toca uma cutscene e depois troca para `next_scene` (a intro: título → intro → sala 0).

@export var cutscene: CutsceneData
@export_file("*.tscn") var next_scene: String = ""

var player: CutscenePlayer

func _ready() -> void:
	player = CutscenePlayer.open(self, cutscene)
	player.finished.connect(_on_finished)

func _on_finished() -> void:
	if not next_scene.is_empty():
		get_tree().change_scene_to_file(next_scene)
