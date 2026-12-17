extends SceneTree

## Teste automático do mapa (tela de mapa: rascunho das salas visitadas).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/world_map_check.gd
## Confere:
## - data/world_map.tres está atualizado (igual ao que tools/map/build_world_map.gd monta agora),
##   tem todas as salas, toda porta encaixa e nenhuma sala fica por cima de outra;
## - o GameManager marca a sala como visitada ao entrar e a passa a limpo ao descansar; isso vai para o
##   save e volta;
## - o mapa mostra só as salas visitadas; a tela do inventário troca para a aba Mapa e volta.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
const ESCADA := "res://scenes/world/santuario/santuario_01_escada.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	_check_data()
	await _check_visits()
	print("FALHAS: %d" % fails)
	quit(fails)

func _check_data() -> void:
	var saved: Resource = load("res://data/world_map.tres")
	check(saved != null, "data/world_map.tres existe")
	if saved == null:
		return
	var builder: Object = load("res://tools/map/build_world_map.gd").new()
	var fresh: Resource = builder.call("build")
	var problems: Array = builder.get("problems")
	check(problems.is_empty(), "toda porta encaixa e nenhuma sala se sobrepõe %s" % [problems])
	var saved_rooms: Array = saved.get("rooms")
	var fresh_rooms: Array = fresh.get("rooms")
	check(saved_rooms.size() == fresh_rooms.size() and saved_rooms.size() >= 15, "todas as salas no mapa (%d)" % saved_rooms.size())
	var same := saved_rooms.size() == fresh_rooms.size()
	for i in mini(saved_rooms.size(), fresh_rooms.size()):
		var a: Dictionary = saved_rooms[i]
		var b: Dictionary = fresh_rooms[i]
		if a["scene"] != b["scene"] or a["origin"] != b["origin"] or a["size"] != b["size"] or a["cells"] != b["cells"]:
			same = false
	check(same, "world_map.tres atualizado (se falhar: rode tools/map/build_world_map.gd)")
	builder.free()

func _check_visits() -> void:
	var gm := root.get_node("GameManager")
	gm.call("new_game")
	var vision: Node = (load("res://scenes/world/ruinas/ruinas_09_visao.tscn") as PackedScene).instantiate()
	check(vision.get_node("Visao").get("destination_scene") == PRACA, "a visão das Ruínas marca a Praça do Santuário")
	vision.free()
	gm.call("set_flag", "destino::" + PRACA)
	check((gm.call("destinations") as Array).has(PRACA), "o marco de destino entra na lista do mapa")
	change_scene_to_file(PRACA)
	await create_timer(0.6).timeout
	check(not (gm.call("destinations") as Array).has(PRACA), "chegando à Praça, o marco some")
	var visited: Array = gm.get("visited_rooms")
	check(visited.has(PRACA), "a sala onde se entra fica marcada como visitada")
	check(not visited.has(ESCADA), "a sala ainda não visitada não está marcada")

	check(not (gm.get("mapped_rooms") as Array).has(PRACA), "a sala visitada ainda não está passada a limpo")
	var anchor: Node = current_scene.get_node("Checkpoint")
	gm.call("rest_at", current_scene.get_node("Player"), (anchor as Node2D).global_position, anchor)
	check((gm.get("mapped_rooms") as Array).has(PRACA), "descansar na Âncora passa a limpo as salas visitadas")
	var data: Dictionary = gm.call("_build_save_data", current_scene.get_node("Player"))
	check((data.get("visited_rooms", []) as Array).has(PRACA), "as salas visitadas vão para o save")
	gm.call("new_game")
	gm.call("_load_save_state", data)
	check((gm.get("visited_rooms") as Array).has(PRACA), "e voltam ao continuar")
	check((gm.get("mapped_rooms") as Array).has(PRACA), "as passadas a limpo também")

	var inv: Node = current_scene.find_children("InventoryScreen", "", true, false)[0]
	inv.call("open", current_scene.get_node("Player"), 3) # Habilidades, a aba antes do Mapa
	await process_frame
	var map: Node = inv.get("map_panel")
	check(inv.get_node("Inventory").visible and not map.visible, "o inventário abre na aba pedida (Habilidades)")
	var ev := InputEventAction.new()
	ev.action = &"switch_item"
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	await process_frame
	check(map.visible and not inv.get_node("Inventory").visible, "F troca para a próxima aba (Mapa)")
	check(map.get("is_blank"), "sem mapa do Cálamo, a aba Mapa fica em branco (mas as salas seguem anotadas)")
	var shown: Array = map.call("visible_rooms")
	check(shown.size() == 1 and (shown[0] as Dictionary)["scene"] == PRACA, "o mapa mostra só as salas visitadas")
	check(map.get("_player_world") != Vector2.INF, "o player aparece no mapa")
	gm.get("visited_rooms").append(ESCADA)
	check((map.call("visible_rooms") as Array).size() == 2, "sala nova visitada aparece no mapa")
	for f in ["00_leito", "03_limiar", "07_ancora_colosso"]:
		gm.get("visited_rooms").append("res://scenes/world/ruinas/ruinas_%s.tscn" % f)
	var zoom_in := InputEventAction.new()
	zoom_in.action = &"switch_spell"
	zoom_in.pressed = true
	Input.parse_input_event(zoom_in)
	await process_frame
	check(map.get("zoom_level") == 1, "R / direcional ↑ afasta o zoom (área)")
	map.call("set_zoom", 2, false)
	var view: Vector2 = map.get("VIEW_RECT").size
	var all_in := true
	for r: Dictionary in map.call("visible_rooms"):
		var p0: Vector2 = map.call("to_view", Vector2(r["origin"]))
		var p1: Vector2 = map.call("to_view", Vector2(r["origin"]) + Vector2(r["size"]) * 32.0)
		all_in = all_in and Rect2(Vector2.ZERO, view).grow(1.0).encloses(Rect2(p0, p1 - p0))
	check(all_in, "zoom \"mundo\": todas as salas do mapa cabem na tela (Ruínas e Santuário)")
	map.call("set_zoom", 0, false)
	map.call("close")
	await process_frame
	check(not paused, "fechar o mapa despausa o jogo")
