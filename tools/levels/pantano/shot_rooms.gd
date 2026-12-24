extends SceneTree
## Fotos das salas do Pântano (para conferir a arte): põe o player em alguns pontos e salva a tela.
## Uso: xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 -s res://tools/levels/pantano/shot_rooms.gd
## Saída: user://pantano_shots/*.png (o caminho aparece no fim).

## [sala, onde pôr o player, zoom da câmera (opcional; 2 = detalhe)]
const SHOTS := [
	["pantano_01_margem", Vector2(1300, 330)], ["pantano_02_charco", Vector2(1500, 470)],
	["pantano_03_academia", Vector2(1650, 700), 2.0], ["pantano_03_academia", Vector2(950, 700)], ["pantano_04_estufas", Vector2(1500, 540)],
	["pantano_04_estufas", Vector2(420, 560), 2.0], ["pantano_04_estufas", Vector2(1840, -100), 2.0],
	["pantano_02_charco", Vector2(1500, 470), 2.0], ["pantano_01_margem", Vector2(1300, 330), 2.0],
]

var _i := 0
var _frames := 0
var _room: Node

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://pantano_shots"))
	_load()

func _load() -> void:
	if _room != null:
		_room.queue_free()
	var shot: Array = SHOTS[_i]
	_room = (load("res://scenes/world/pantano/%s.tscn" % shot[0]) as PackedScene).instantiate()
	root.add_child(_room)
	_frames = 0

func _process(_delta: float) -> bool:
	_frames += 1
	var player := _room.find_child("Player", true, false) as Node2D
	if player != null:
		player.global_position = SHOTS[_i][1]
	var shot: Array = SHOTS[_i]
	if shot.size() > 2:
		var cam := root.get_viewport().get_camera_2d()
		if cam != null:
			cam.zoom = Vector2.ONE * float(shot[2])
	if _frames < 60:
		return false
	var img := root.get_texture().get_image()
	var path := "user://pantano_shots/%d_%s.png" % [_i, SHOTS[_i][0]]
	img.save_png(path)
	print(ProjectSettings.globalize_path(path))
	_i += 1
	if _i >= SHOTS.size():
		return true
	_load()
	return false
