extends SceneTree
## Fotos da raiz, da onda do Rei e da língua do Sapo, para conferir a arte no lugar do retângulo.
## Uso: xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 -s res://tools/levels/pantano/shot_golpes.gd
## Saída: user://pantano_shots/golpe_*.png

var _frames := 0
var _shot := 0
var _room: Node
var _boss: Node
var _sapo: Node2D
var _player: Node2D
var _mode := "rei"

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://pantano_shots"))
	_open_rei()

func _open_rei() -> void:
	_room = (load("res://scenes/world/pantano/pantano_08_trono.tscn") as PackedScene).instantiate()
	root.add_child(_room)
	_mode = "rei"

func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < 12:
		return false
	if _mode == "rei":
		return _shot_rei()
	return _shot_sapo()

func _shot_rei() -> bool:
	if _boss == null:
		_boss = _room.get_node_or_null("Enemies/Rei")
		_player = _room.find_child("Player", true, false) as Node2D
		if _boss == null or _player == null:
			push_error("Rei ou Player não achado na M8")
			return true
		_boss.set_physics_process(false)
		_player.set_physics_process(false)
		_boss.set("root_pos", _player.global_position + Vector2(64, 0))
	_player.global_position = (_boss.get("root_pos") as Vector2) + Vector2(-40, 0)
	(_player as CharacterBody2D).velocity = Vector2.ZERO
	var cam := root.get_viewport().get_camera_2d()
	if cam != null:
		cam.zoom = Vector2(1.8, 1.8)
		cam.global_position = _player.global_position + Vector2(36, -16)
	match _shot:
		0:
			_set_root(true, false, false)
		1:
			_set_root(false, true, false)
		2:
			_set_root(false, false, true)
		3:
			_set_root(false, false, false)
			_boss.set("wave_active", true)
			_boss.set("wave_origin", (_boss as Node2D).global_position)
			if cam != null:
				cam.zoom = Vector2(1.35, 1.35)
				cam.global_position = (_boss as Node2D).global_position + Vector2(10, -36)
	if _frames % 10 != 0:
		return false
	_save("golpe_%d" % _shot)
	_shot += 1
	if _shot < 4:
		return false
	_room.queue_free()
	_room = (load("res://scenes/world/pantano/pantano_02_charco.tscn") as PackedScene).instantiate()
	root.add_child(_room)
	_mode = "sapo"
	_frames = 0
	_boss = null
	return false

func _shot_sapo() -> bool:
	if _sapo == null:
		_sapo = _room.get_node_or_null("Enemies/Sapo1") as Node2D
		_player = _room.find_child("Player", true, false) as Node2D
		if _sapo == null:
			push_error("Sapo1 não achado no Charco")
			return true
		_sapo.set_physics_process(false)
		if _player != null:
			_player.set_physics_process(false)
	# TONGUE = 5. Não citar a classe aqui: o script -s compila antes dos autoloads.
	_sapo.set("ai_state", 5)
	_sapo.set("tongue_length", 84.0)
	var vis := _sapo.get_node_or_null("Visual")
	if vis != null:
		vis.set("state", 5)
		vis.set("state_time", 0.2)
	if _player != null:
		_player.global_position = _sapo.global_position + Vector2(100, 0)
		(_player as CharacterBody2D).velocity = Vector2.ZERO
	var cam := root.get_viewport().get_camera_2d()
	if cam != null:
		cam.zoom = Vector2(2.1, 2.1)
		cam.global_position = _sapo.global_position + Vector2(48, -20)
	if _frames < 16 or _frames % 10 != 0:
		return false
	_save("golpe_lingua")
	return true

func _set_root(warning: bool, flashing: bool, active: bool) -> void:
	_boss.set("root_warning", warning)
	_boss.set("root_flashing", flashing)
	_boss.set("root_active", active)
	_boss.set("wave_active", false)

func _save(name: String) -> void:
	var path := "user://pantano_shots/%s.png" % name
	root.get_texture().get_image().save_png(path)
	print(ProjectSettings.globalize_path(path))
