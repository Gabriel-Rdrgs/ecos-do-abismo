extends SceneTree
## Foto do Vagante Partido no jogo, ao lado do player (para conferir a folha nova): congela a IA,
## toca cada animação num quadro e junta tudo numa folha de contato.
## Uso: xvfb-run -a godot --path . --rendering-driver opengl3 -s res://tools/levels/vila/shot_partido.gd
## Saída: user://vila_shots/partido.png

const POSES := [
	[&"walk", 0.0], [&"walk", 0.5], [&"windup", 0.5], [&"attack", 0.15], [&"attack", 0.4],
	[&"recover", 0.3], [&"hurt", 0.1], [&"backstep", 0.2], [&"stun_loop", 0.1],
	[&"mercy_fall", 0.59], [&"mercy_getup", 0.0], [&"death", 0.9],
]
const CROP := Vector2i(300, 260)

var _room: Node
var _partido: Node2D
var _anim: AnimationPlayer
var _frames := 0
var _i := 0
var _sheet: Image

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://vila_shots"))
	_room = (load("res://scenes/world/vila/vila_01_portoes.tscn") as PackedScene).instantiate()
	root.add_child(_room)

func _process(_delta: float) -> bool:
	_frames += 1
	if _partido == null:
		for n in _room.find_children("*", "", true, false):
			if n.get_script() != null and n.get_script().resource_path.ends_with("vila_partido.gd"):
				_partido = n
				break
		if _partido == null:
			return false
	var player := _room.find_child("Player", true, false) as Node2D
	if _frames < 10:
		return false
	if _frames == 10:
		_partido.process_mode = Node.PROCESS_MODE_DISABLED
		_anim = _partido.get_node("Visual/AnimationPlayer")
		_anim.process_mode = Node.PROCESS_MODE_ALWAYS
	player.global_position = _partido.global_position + Vector2(-70, 0)
	var pose: Array = POSES[_i]
	_anim.play(pose[0])
	_anim.seek(pose[1], true)
	_anim.pause()
	if _frames % 6 != 0 or _frames < 30:
		return false
	var img := root.get_texture().get_image()
	var cam := root.get_viewport().get_camera_2d()
	var screen := (_partido.get_global_transform_with_canvas().origin)
	var r := Rect2i(Vector2i(screen) - Vector2i(CROP.x / 2, CROP.y - 110), CROP)
	if _sheet == null:
		_sheet = Image.create(CROP.x * 6, CROP.y * 2, false, img.get_format())
	_sheet.blit_rect(img, r, Vector2i((_i % 6) * CROP.x, (_i / 6) * CROP.y))
	_i += 1
	if _i < POSES.size():
		return false
	var path := "user://vila_shots/partido.png"
	_sheet.save_png(path)
	print(ProjectSettings.globalize_path(path), " ", cam != null)
	return true
