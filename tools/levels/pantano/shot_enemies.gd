extends SceneTree
## Fotos dos inimigos do Pântano em ação (para conferir a arte e os avisos): abre uma sala, põe o player num ponto
## (parado, sem input) e tira uma foto a cada `every` quadros.
## Uso: xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 -s res://tools/levels/pantano/shot_enemies.gd -- fungo
## Saída: user://pantano_shots/inimigo_*.png (o caminho aparece no fim).

## id: [sala, onde fica o player, zoom, fotos, quadros entre as fotos, (opcional) cena a pôr, onde]
const CASES := {
	"fungo": ["pantano_01_margem", Vector2(760, 459), 2.0, 8, 12],
	"sapo": ["pantano_02_charco", Vector2(1380, 523), 2.0, 12, 8],
	"aluno": ["pantano_01_margem", Vector2(1290, 459), 2.0, 16, 6, "res://scenes/enemy/pantano_aluno.tscn", Vector2(1180, 459)],
	"folhas": ["pantano_01_margem", Vector2(1290, 459), 2.0, 16, 6, "res://scenes/enemy/pantano_folhas.tscn", Vector2(1160, 459)],
	"primeira": ["pantano_03_academia", Vector2(330, 331), 1.6, 24, 7],
	"libelula": ["pantano_02_charco", Vector2(980, 523), 2.0, 10, 8],
}

var _case: Array
var _id: String
var _room: Node
var _frames := 0
var _shots := 0

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://pantano_shots"))
	var args := OS.get_cmdline_user_args()
	_id = args[0] if not args.is_empty() else "fungo"
	_case = CASES[_id]
	_room = (load("res://scenes/world/pantano/%s.tscn" % _case[0]) as PackedScene).instantiate()
	root.add_child(_room)
	if _case.size() > 5:
		var e := (load(_case[5]) as PackedScene).instantiate() as Node2D
		e.position = _case[6]
		_room.get_node("Enemies").add_child(e)

func _process(_delta: float) -> bool:
	_frames += 1
	var player := _room.find_child("Player", true, false) as CharacterBody2D
	if player != null:
		player.global_position = _case[1]
		player.velocity = Vector2.ZERO
	var cam := root.get_viewport().get_camera_2d()
	if cam != null:
		cam.zoom = Vector2.ONE * float(_case[2])
	if _frames < 40 or (_frames - 40) % int(_case[4]) != 0:
		return false
	var path := "user://pantano_shots/inimigo_%s_%d.png" % [_id, _shots]
	root.get_texture().get_image().save_png(path)
	print(ProjectSettings.globalize_path(path))
	_shots += 1
	return _shots >= int(_case[3])
