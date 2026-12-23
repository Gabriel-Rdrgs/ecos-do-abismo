extends SceneTree
## Primeira chegada a uma área (AreaTitleTrigger + GameCamera.open_view), nas três salas de entrada:
## silêncio e câmera aberta antes do letreiro; o player anda; depois câmera, HUD e música voltam; atacar encerra a
## cena; sair antes do letreiro devolve a música; ao voltar não se repete.
## godot --headless --path . -s res://tests/arrival_check.gd

const ROOMS := [["cavernas/cavernas_01_galeria", Vector2(60, 300), &"cavernas"],
	["santuario/santuario_01_escada", Vector2(560, 120), &"santuario"], ["vila/vila_01_portoes", Vector2(2950, 360), &"vila"]]
var fails := 0
var gm: Node
var audio: Node

func check(cond: bool, msg: String) -> void:
	print("%s %s" % ["OK  " if cond else "FAIL", msg])
	fails += 0 if cond else 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _enter(i: int) -> Node2D:
	change_scene_to_file("res://scenes/world/%s.tscn" % ROOMS[i][0])
	await wait(0.2)
	var p: Node2D = gm.call("current_player")
	p.global_position = ROOMS[i][1]
	await wait(0.4)
	return p

func _hud_alpha() -> float:
	return (current_scene.get_node("HUD/Root") as CanvasItem).modulate.a

func _run() -> void:
	gm = root.get_node("GameManager")
	audio = root.get_node("AudioManager")
	root.get_node("SaveManager").call("set_slot", 3)
	gm.call("new_game")
	for i: int in ROOMS.size():
		await _full(i)
	# atacar encerra na hora
	gm.call("new_game")
	var p := await _enter(0)
	var letreiro: Node = current_scene.get_node("Letreiro")
	await wait(0.8)
	Input.action_press("attack")
	await wait(0.1)
	Input.action_release("attack")
	await wait(0.8)
	check(bool(letreiro.call("has_shown")), "atacar: o letreiro vem na hora")
	check(absf(root.get_camera_2d().zoom.x - 1.5) < 0.01 and _hud_alpha() > 0.95, "atacar: câmera e HUD voltam logo")
	# sair antes do letreiro
	gm.call("new_game")
	p = await _enter(0)
	check(audio.call("music_id") == &"", "saindo cedo: estava em silêncio")
	change_scene_to_file("res://scenes/world/cavernas/cavernas_02_mina.tscn")
	await wait(0.4)
	check(audio.call("music_id") == &"cavernas", "saindo cedo: a música da área volta")
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _full(i: int) -> void:
	var area := str(ROOMS[i][2])
	var p := await _enter(i)
	var letreiro: Node = current_scene.get_node("Letreiro")
	var camera := root.get_camera_2d()
	check(audio.call("music_id") == &"", area + ": a música se cala na chegada")
	await wait(1.6)
	check(not bool(letreiro.call("has_shown")), area + ": o letreiro espera a paisagem")
	check(camera.zoom.x < 1.46, area + ": a câmera se abre (%.2f)" % camera.zoom.x)
	check(_hud_alpha() < 0.05, area + ": a HUD some")
	var x := p.global_position.x
	Input.action_press("move_left")
	await wait(0.25)
	Input.action_release("move_left")
	check(p.global_position.x < x - 10.0, area + ": dá para andar")
	await wait(1.4)
	check(bool(letreiro.call("has_shown")) and audio.call("music_id") == ROOMS[i][2], area + ": letreiro e música da área")
	var view := root.get_visible_rect().size / camera.zoom
	var center := camera.get_screen_center_position()
	check(Rect2(center - view * 0.5, view).grow(-20.0).has_point(p.global_position), area + ": o player continua na tela")
	check(center.x - view.x * 0.5 >= camera.limit_left - 1.0 and center.x + view.x * 0.5 <= camera.limit_right + 1.0,
		area + ": não mostra fora da sala")
	await wait(5.6)
	check(absf(camera.zoom.x - 1.5) < 0.01 and _hud_alpha() > 0.95, area + ": câmera e HUD voltam")
	await _enter(i)
	await wait(0.5)
	check(absf(root.get_camera_2d().zoom.x - 1.5) < 0.01, area + ": voltando, não se repete")
