extends "res://tests/vale_route_check.gd"

## A Passada, a pedra que rola e a montagem das salas do Vale. Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vale_passada_check.gd
## - Pisar na pegada: tremor de 1 s, o gigante passa, 3 s de esteira; o dash para o lado da corrida vai mais longe,
##   para o outro lado não; depois ela descansa e volta a valer; com o Veloz vencido, fica apagada.
## - A pedra: 120 e volta ao chão seguro; aceita pogo; o pesado quebra; mata o inimigo da frente.
## - Aberta sozinha, a sala dá Dash e Garra e grava num arquivo à parte; as saídas levam a entradas que existem.

const SPEED := 4 # relógio e física juntos: cada passo continua com 1/60 s

func _checks() -> void:
	Engine.physics_ticks_per_second = 60 * SPEED
	Engine.max_physics_steps_per_frame = 8 * SPEED
	Engine.time_scale = SPEED
	await _opened_alone()
	await _wake()
	await _stone()
	_exits_match_vale()
	var rules: Object = load("res://tests/ruinas_v2_route_check.gd").new()
	for scene: String in VALE_ROOMS:
		rules.call("_check_decor_grounded", load(VALE + scene).instantiate())
		rules.call("_check_nothing_floats", load(VALE + scene).instantiate())
	fails += int(rules.get("fails"))
	rules.free()

func _opened_alone() -> void:
	var saves := root.get_node("SaveManager")
	root.get_node("GameManager").call("new_game")
	change_scene_to_file(VALE + "vale_02_braco.tscn")
	await _settle_room()
	check(p.get("abilities").call("has", &"dash") and p.get("abilities").call("has", &"garra"), "aberta sozinha: chega com Dash e Garra")
	check(int(p.get("max_hp")) == 600, "aberta sozinha: vida esperada da faixa (600; tem %d)" % p.get("max_hp"))
	check(bool(saves.get("sandbox")) and str(saves.call("save_path")).ends_with("teste_de_sala.json"), "aberta sozinha: grava num arquivo à parte")
	saves.set("sandbox", false)
	await _enter_vale("vale_02_braco.tscn", "porta_dir")
	check(int(p.get("max_hp")) != 600 or bool(saves.get("sandbox")) == false, "vindo do jogo: a sala não mexe em nada")

## Dash parado no chão: quantos px ele anda.
func _dash_length(dir: String) -> float:
	await _wait(0.8)
	var x0: float = p.global_position.x
	Input.action_press(dir)
	Input.action_press("dash")
	await _tick()
	await _tick()
	Input.action_release("dash")
	Input.action_release(dir)
	for i in 60:
		await _tick()
		if not bool(p.get("is_dashing")):
			break
	return absf(p.global_position.x - x0)

func _wake() -> void:
	await _enter_vale("vale_01_pe.tscn", "do_pantano")
	var mark: Node = current_scene.get_node("Pegada22")
	await _put(10, 21)
	var plain := await _dash_length("move_right")
	check(plain < 110.0, "dash normal: %.0f px" % plain)
	await _put(22, 21)
	await _wait(0.1)
	check(int(mark.get("phase")) == 1, "pisar na pegada: o tremor começa")
	await _wait(0.8)
	check(int(mark.get("phase")) == 1 and current_scene.find_children("*", "ValeGiantRun", true, false).is_empty(), "o tremor avisa por 1 s antes de ele passar")
	await _wait(0.4)
	check(int(mark.get("phase")) == 2, "a esteira começa")
	var giant := 0
	for n: Node in current_scene.get_children():
		if n.has_method("_draw_runner"):
			giant += 1
	check(giant == 1, "o gigante cruza o fundo")
	var carried := await _dash_length("move_right")
	check(carried > plain + 80.0, "na esteira o dash vai mais longe: %.0f px" % carried)
	await _put(24, 21)
	var against := await _dash_length("move_left")
	check(against < 110.0, "contra a corrida, o dash é o normal: %.0f px" % against)
	await _put(30, 21)
	await _wait(2.6)
	check(int(mark.get("phase")) >= 3 or int(mark.get("phase")) == 0, "a esteira acaba")
	await _wait(2.0)
	check(int(mark.get("phase")) == 0, "a pegada descansa e volta a valer")
	root.get_node("GameManager").call("set_flag", "colosso_veloz_vencido")
	change_scene_to_file(VALE + "vale_01_pe.tscn")
	await _settle_room()
	await _put(22, 21)
	await _wait(0.4)
	check(int(current_scene.get_node("Pegada22").get("phase")) == 4, "com o Veloz vencido, a pegada fica apagada")

func _stone() -> void:
	await _enter_vale("vale_02_braco.tscn", "porta_dir")
	var script: Script = load("res://scripts/world/vale_rolling_stone.gd")
	await _put(54, 14)
	var hp: int = p.get("current_hp")
	script.call("spawn", current_scene, Vector2(mx(64), py(12)), -1)
	await _wait(2.2)
	check(hp - int(p.get("current_hp")) == 120, "a pedra tira 120 (%d)" % (hp - int(p.get("current_hp"))))
	await _wait(3.0)
	check(p.is_on_floor() and not bool(p.get("is_dead")), "e devolve ao chão seguro (%s)" % p.global_position)
	check(current_scene.find_children("PedraQueRola*", "", true, false).is_empty(), "a pedra se quebra no vão")
	# pesado quebra
	await _put(54, 14)
	var stone: Node = script.call("spawn", current_scene, Vector2(mx(64), py(12)), -1)
	await _tick()
	var box: Area2D = stone.get_node("PogoBox")
	check(box.is_in_group(&"pogo_obstacle") and box.collision_layer == 8, "aceita pogo")
	box.call("take_damage", 10, Vector2.INF, 0.0, false)
	await _tick()
	check(is_instance_valid(stone), "golpe leve não quebra")
	box.call("take_damage", 10, Vector2.INF, 0.0, true)
	await _tick()
	await _tick()
	check(not is_instance_valid(stone), "golpe pesado quebra")
	# inimigo na frente
	change_scene_to_file(VALE + "vale_02_braco.tscn")
	await _wait(0.6)
	p = current_scene.get_node("Player")
	var beast: Node = current_scene.get_node("Enemies/Carniceiro1")
	script.call("spawn", current_scene, Vector2(mx(64), py(12)), -1)
	await _wait(2.4)
	check(not is_instance_valid(beast) or bool(beast.get("is_dead")), "a pedra mata o inimigo que estiver na frente")

func _exits_match_vale() -> void:
	for scene: String in VALE_ROOMS:
		var room: Node = load(VALE + scene).instantiate()
		for x: Node in room.get_node("Exits").get_children():
			var target := str(x.get("target_scene"))
			check(ResourceLoader.exists(target), "%s/%s leva a uma sala que existe" % [scene, x.name])
			if not ResourceLoader.exists(target):
				continue
			var other: Node = load(target).instantiate()
			var found := false
			for e: Node in other.get_node("Entries").get_children():
				found = found or str(e.get("entry_id")) == str(x.get("target_entry"))
			check(found, "%s/%s: a entrada \"%s\" existe" % [scene, x.name, x.get("target_entry")])
			other.free()
		room.free()
