extends SceneTree

## Teste automático do passe de "sensação" (auditoria de 14/12), sem abrir o jogo.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/game_feel_check.gd
## Confere: o abismo (KillZone) tira vida e devolve ao chão seguro em vez de matar; o hitstop
## desacelera e volta ao normal; a câmera olha para baixo segurando S parado; a tela usa stretch.
## Sem tipos do jogo (ver room_transition_check.gd).

const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.teste_bak"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec, true, false, true).timeout # tempo real (o hitstop não atrasa o teste)

func fy(r: float) -> float: return 11.0 + 32.0 * r

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	root.get_node("GameManager").new_game()

	check(ProjectSettings.get_setting("display/window/stretch/mode") == "canvas_items", "tela: stretch canvas_items")
	check(ProjectSettings.get_setting("display/window/stretch/aspect") == "keep", "tela: aspect keep")

	# 1) abismo do Corredor (sala 5): cai, perde vida, não morre e volta para antes do buraco
	change_scene_to_file("res://scenes/world/ruinas/ruinas_05_corredor.tscn")
	await wait(0.6)
	var p: Node = current_scene.get_node("Player")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	p.global_position = Vector2(11 * 32, fy(7) - 28)
	await wait(0.5) # grava o chão seguro
	var hp0: int = p.get("current_hp")
	Input.action_press("move_right")
	await wait(0.6)
	Input.action_release("move_right")
	await wait(2.0)
	check(not bool(p.get("is_dead")), "abismo: não mata")
	check(int(p.get("current_hp")) < hp0, "abismo: tira vida (%d → %d)" % [hp0, int(p.get("current_hp"))])
	check(p.global_position.x < 14 * 32 and absf(p.global_position.y - (fy(7) - 28)) < 4.0,
		"abismo: volta ao chão seguro antes do buraco (%s)" % p.global_position)

	var haze: Node = current_scene.get_node_or_null("AbyssHaze")
	check(haze != null and (haze.get("_openings") as Array).size() == 1, "abismo: névoa e brasas no buraco")

	# 2) hitstop: desacelera e volta ao normal
	var feel: Node = root.get_node("GameFeel")
	feel.call("hitstop", 0.1)
	check(Engine.time_scale < 0.5, "hitstop: o jogo desacelera (%.2f)" % Engine.time_scale)
	await wait(0.2)
	check(is_equal_approx(Engine.time_scale, 1.0), "hitstop: volta ao normal")

	# 3) olhar para baixo: parado segurando S, a câmera desce
	await wait(0.5)
	var cam: Camera2D = current_scene.get_node("GameCamera")
	var y0 := cam.global_position.y
	Input.action_press("move_down")
	await wait(1.2)
	var y1 := cam.global_position.y
	Input.action_release("move_down")
	await wait(1.0)
	check(y1 > y0 + 60.0, "câmera: olha para baixo segurando S (%.0f → %.0f)" % [y0, y1])
	check(absf(cam.global_position.y - y0) < 4.0, "câmera: volta ao soltar")

	# 4) pouso: cair de uma altura emite `landed` com a velocidade da queda e solta poeira
	var landings: Array[float] = []
	p.connect("landed", func(speed: float) -> void: landings.append(speed))
	p.global_position += Vector2(0, -160)
	await wait(1.0)
	check(landings.size() == 1, "pouso: sinal landed uma vez (%d)" % landings.size())
	check(not landings.is_empty() and landings[0] > 300.0, "pouso: traz a velocidade da queda (%s)" % [landings])
	var dust := 0
	for c: Node in current_scene.get_children():
		if c.get_script() != null and str(c.get_script().resource_path).ends_with("dust_puff.gd"):
			dust += 1
	check(dust >= 1, "pouso: solta poeira (%d)" % dust)

	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)
