extends SceneTree
## Foto dos inimigos da Vila no jogo, ao lado do player (para conferir as folhas): congela o inimigo,
## mostra cada quadro escolhido e junta tudo numa folha de contato (uma linha por inimigo).
## O Lanterneiro sai com um frasco no ar e o fogo no chão ao lado.
## Uso: xvfb-run -a godot --path . --rendering-driver opengl3 -s res://tools/levels/vila/shot_enemies.gd
## Saída: user://vila_shots/inimigos.png

const ENEMIES := [
	["vila_01_portoes", "vila_partido.gd", [0, 3, 8, 60, 13, 14, 67, 55, 24, 38, 46, 33]],
	["vila_02_ruas", "vila_lanterneiro.gd", [0, 3, 7, 8, 13, 19, 25, 31, 36, 50, 56, 44]],
]
const CROP := Vector2i(300, 260)
const FOGO := "res://scenes/projectiles/vila_fogo.tscn"
const FRASCO := "res://scenes/projectiles/vila_frasco.tscn"

var _room: Node
var _enemy: Node2D
var _e := -1
var _i := 0
var _frames := 0
var _sheet: Image

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://vila_shots"))
	_next_enemy()

func _next_enemy() -> void:
	_e += 1
	_i = 0
	_frames = 0
	_enemy = null
	if _room != null:
		_room.queue_free()
	if _e >= ENEMIES.size():
		return
	_room = (load("res://scenes/world/vila/%s.tscn" % ENEMIES[_e][0]) as PackedScene).instantiate()
	root.add_child(_room)

func _process(_delta: float) -> bool:
	if _e >= ENEMIES.size():
		var path := "user://vila_shots/inimigos.png"
		_sheet.save_png(path)
		print(ProjectSettings.globalize_path(path))
		return true
	_frames += 1
	if _enemy == null:
		for n in _room.find_children("*", "", true, false):
			if n.get_script() != null and n.get_script().resource_path.ends_with(ENEMIES[_e][1]):
				_enemy = n
				break
		return false
	var player := _room.find_child("Player", true, false) as Node2D
	if _frames == 10:
		_enemy.process_mode = Node.PROCESS_MODE_DISABLED
		if ENEMIES[_e][1] == "vila_lanterneiro.gd":
			var fire := (load(FOGO) as PackedScene).instantiate() as Node2D
			_room.add_child(fire)
			fire.global_position = _enemy.global_position + Vector2(90, 26)
			var flask := (load(FRASCO) as PackedScene).instantiate() as Node2D
			_room.add_child(flask)
			flask.global_position = _enemy.global_position + Vector2(50, -40)
			flask.process_mode = Node.PROCESS_MODE_DISABLED
	if player != null:
		player.global_position = _enemy.global_position + Vector2(-70, 0)
	if _frames < 30:
		return false
	(_enemy.get_node("Visual/Sprite2D") as Sprite2D).frame = ENEMIES[_e][2][_i]
	if _frames % 4 != 0:
		return false
	var img := root.get_texture().get_image()
	var screen := _enemy.get_global_transform_with_canvas().origin
	var r := Rect2i(Vector2i(screen) - Vector2i(CROP.x / 2, CROP.y - 110), CROP)
	if _sheet == null:
		_sheet = Image.create(CROP.x * 6, CROP.y * 2 * ENEMIES.size(), false, img.get_format())
	_sheet.blit_rect(img, r, Vector2i((_i % 6) * CROP.x, (_e * 2 + _i / 6) * CROP.y))
	_i += 1
	if _i >= ENEMIES[_e][2].size():
		_next_enemy()
	return false
