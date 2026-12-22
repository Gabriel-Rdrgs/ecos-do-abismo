extends SceneTree

## Teste automático do caminho do Cálamo (scripts/systems/calamo_route.gd; dev, 22/12).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/calamo_route_check.gd
## Confere: ele nunca fica na 1ª sala de uma área; é um só (na área ou na banca); vai embora ao descansar com o mapa
## comprado, com o chefe vencido ou com muitas salas vistas, e ao entrar em outra área; no lugar fica o bilhete, e o mapa
## da área passa para a loja do Santuário; as folhas do rastro só existem enquanto ele está lá.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const VILA := "res://scenes/world/vila/vila_%s.tscn"
const CAV := "res://scenes/world/cavernas/cavernas_%s.tscn"
const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
var fails := 0
var gm: Node
var route: GDScript

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _open(scene: String) -> void:
	change_scene_to_file(scene)
	await create_timer(0.6).timeout

func _start(rooms: Array) -> void:
	gm.call("new_game")
	gm.call("set_flag", "calamo_met")
	gm.call("set_flag", "calamo_mapas")
	for r: String in rooms:
		(gm.get("visited_rooms") as Array).append(r)
	route.call("on_room_entered")

func _calamo() -> Node2D:
	var found := current_scene.find_children("Calamo", "", true, false)
	return found[0] as Node2D if not found.is_empty() else null

func _area() -> String:
	return str(route.call("current_area"))

func _sells(shop: String) -> Array:
	var ids: Array = []
	for item: Resource in load("res://data/shops/%s.tres" % shop).call("visible_stock"):
		ids.append(item.get("item_id"))
	return ids

func _run() -> void:
	gm = root.get_node("GameManager")
	route = load("res://scripts/systems/calamo_route.gd")
	for first: String in [VILA % "01_portoes", CAV % "01_galeria"]:
		var room: Node = (load(first) as PackedScene).instantiate()
		check(room.find_children("Calamo", "", true, false).is_empty(), "%s: ele não está na entrada" % first.get_file())
		room.free()

	# antes de conhecê-lo: só no Santuário, e nenhum bilhete na área
	gm.call("new_game")
	(gm.get("visited_rooms") as Array).append(VILA % "01_portoes")
	check(_area() == "", "antes dos primeiros mapas, ele espera na banca")
	await _open(VILA % "03_capela")
	check(not _calamo().get("is_present") and _calamo().call("note_id") == "", "e na Capela não há ninguém nem bilhete")

	# na Vila
	_start([VILA % "01_portoes"])
	check(_area() == "vila", "entrou na Vila: ele vai para lá")
	await _open(VILA % "03_capela")
	var c := _calamo()
	check(c.get("is_present") and c.get_node("Sprite2D").visible and not c.get_node("Bilhete").visible, "está na Capela, sem bilhete")
	check(current_scene.get_node("Decor/FolhasDoCalamo67").visible, "com as folhas do rastro na porta")
	var p: Node2D = current_scene.get_node("Player")
	p.global_position = c.global_position + Vector2(40, -20)
	await create_timer(0.4).timeout
	check(c.call("can_talk") and _sells("calamo_vila").has("mapa_vila"), "dá para falar, e ele vende o mapa da Vila")
	route.call("on_rest")
	check(_area() == "vila", "descansar sem o mapa e sem avançar: ele continua lá")
	await _open(PRACA)
	c = _calamo()
	check(not c.get("is_present") and c.call("note_id") == "bilhete_banca_vila", "enquanto isso, a banca só tem um bilhete")
	gm.call("set_flag", "mapa_vila")
	check(_area() == "vila", "comprou o mapa: até descansar, ele fica")
	route.call("on_rest")
	check(_area() == "" and c.get("is_present") and c.get_node("Sprite2D").visible, "descansou: ele volta para a banca")
	await _open(VILA % "03_capela")
	c = _calamo()
	check(not c.get("is_present") and c.get_node("Bilhete").visible, "na Capela fica só o bilhete")
	check(not current_scene.get_node("Decor/FolhasDoCalamo67").visible, "e as folhas do rastro somem")
	p = current_scene.get_node("Player")
	p.global_position = c.global_position + Vector2(40, -20)
	await create_timer(0.4).timeout
	check(not c.call("can_talk") and c.get_node("Prompt").visible, "perto do bilhete: \"Ler\"")
	Input.action_press(&"interact")
	var ev := InputEventAction.new()
	ev.action = &"interact"
	ev.pressed = true
	Input.parse_input_event(ev)
	await create_timer(0.3).timeout
	var box := current_scene.get_node_or_null("DialogBox")
	check(box != null and box.get("data").get("id") == "bilhete_vila", "E abre o bilhete")
	if box != null:
		box.call("close")
	Input.action_release(&"interact")
	await create_timer(0.4).timeout
	check(not paused, "e o jogo volta")

	# avançou muito sem comprar
	_start([VILA % "01_portoes", VILA % "02_ruas"])
	gm.call("set_flag", "carrasco_vencido")
	route.call("on_rest")
	check(_area() == "" and _sells("calamo") == ["mapa_vila", "promessa_do_parry"], "Carrasco vencido + descanso: o mapa da Vila está à venda no Santuário")
	var saved: Dictionary = gm.call("_build_save_data", current_scene.get_node("Player"))
	check((saved["story_flags"] as Array).has("calamo_vila_saiu"), "e isso vai para o save")
	var six: Array = []
	for r: String in ["01_galeria", "02_mina", "03_poco", "04_laboratorio", "05_criptas"]:
		six.append(CAV % r)
	_start(six)
	route.call("on_rest")
	check(_area() == "cavernas", "Cavernas, 5 salas: ele ainda está lá")
	(gm.get("visited_rooms") as Array).append(CAV % "06_espelhos")
	route.call("on_rest")
	check(_area() == "", "6 salas + descanso: voltou")

	# entrou em outra área
	_start([VILA % "01_portoes", CAV % "01_galeria"])
	check(_area() == "cavernas" and route.call("has_left", "vila"), "entrou nas Cavernas: deixa a Vila para trás")
	check(_sells("calamo_cavernas") == ["mapa_vila", "promessa_do_parry"], "e leva o mapa da Vila com ele")
	await _open(CAV % "08_descida")
	check(_calamo().get("is_present"), "está na Descida Fria")
	gm.call("set_flag", "mapa_cavernas")
	route.call("on_rest")
	check(_area() == "" and _calamo().call("note_id") == "bilhete_cavernas", "mapa comprado + descanso: bilhete, e ele não volta para a Vila")
	for id: String in ["vila", "cavernas", "banca_vila", "banca_cavernas"]:
		check(ResourceLoader.exists("res://data/dialog/bilhete_%s.tres" % id), "o bilhete %s existe" % id)
	var inside: Resource = load("res://data/shops/calamo_vila.tres").get("stock")[0]
	var at_home: Resource = load("res://data/shops/calamo.tres").get("stock")[0]
	check(int(inside.get("price")) < int(at_home.get("price")), "o mapa é mais barato com ele na área")
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
