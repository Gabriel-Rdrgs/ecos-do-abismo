extends SceneTree
## Fotos das salas da Vila (para conferir a arte): põe o player em alguns pontos e salva a tela.
## Uso: xvfb-run -a godot --path . --rendering-driver opengl3 -s res://tools/levels/vila/shot_rooms.gd
## Saída: user://vila_shots/*.png (o caminho aparece no fim).

const SHOTS := [
	["vila_01_portoes", Vector2(400, 330)], ["vila_01_portoes", Vector2(2500, 330)],
	["vila_02_ruas", Vector2(1500, 330)], ["vila_02_ruas", Vector2(3100, 330)], ["vila_02_ruas", Vector2(420, 700)],
	["vila_03_capela", Vector2(1500, 620)], ["vila_03_capela", Vector2(300, 120)],
	["vila_04_porao", Vector2(900, 620)], ["vila_05_ponte", Vector2(8400, 260)],
]

var _i := 0
var _frames := 0
var _room: Node

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://vila_shots"))
	_load()

func _load() -> void:
	if _room != null:
		_room.queue_free()
	var shot: Array = SHOTS[_i]
	_room = (load("res://scenes/world/vila/%s.tscn" % shot[0]) as PackedScene).instantiate()
	root.add_child(_room)
	_frames = 0

func _process(_delta: float) -> bool:
	_frames += 1
	var player := _room.find_child("Player", true, false) as Node2D
	if player != null:
		player.global_position = SHOTS[_i][1]
	if _frames == 20: # dispara uma rajada de vento (salas abertas) para ela sair na foto
		var gust := _room.find_child("Ventania", true, false)
		if gust != null:
			gust.call("start_gust")
	if _frames < 60:
		return false
	var img := root.get_texture().get_image()
	var path := "user://vila_shots/%d_%s.png" % [_i, SHOTS[_i][0]]
	img.save_png(path)
	print(ProjectSettings.globalize_path(path))
	_i += 1
	if _i >= SHOTS.size():
		return true
	_load()
	return false
