extends SceneTree

## Teste automático do Cálamo, o Cartógrafo (scenes/npc/calamo.tscn).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/calamo_check.gd
## Confere: ele aparece na banca da praça do Santuário; no 1º encontro está desenhando e leva um susto
## quando o player chega perto (marca "calamo_met", que vai para o save); já conhecido, espera em pé e
## gesticula com o player perto. Conversa (DialogBox): a 1ª dá os mapas do Santuário e das Ruínas (o mapa
## passa a mostrar as salas que o Cálamo desenhou, menos as que ele pulou); depois, as conversas curtas.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gm := root.get_node("GameManager")
	gm.call("new_game")
	change_scene_to_file(PRACA)
	await create_timer(0.6).timeout
	var calamo := _calamo()
	check(calamo != null, "o Cálamo está na banca da praça")
	if calamo == null:
		return _end()
	var player: Node2D = current_scene.get_node("Player")
	check(calamo.get("anim") == "desenhando", "1º encontro: sentado desenhando")
	player.global_position = calamo.global_position + Vector2(-40, -20)
	await create_timer(0.3).timeout
	check(calamo.get("anim") == "susto", "o player chega perto: ele leva um susto")
	check(gm.call("has_flag", "calamo_met"), "o encontro fica marcado")
	await create_timer(1.0).timeout
	check(calamo.get("_frame") == 2, "e fica em pé, abraçado na prancheta")
	await _check_first_talk(calamo, gm)
	var data: Dictionary = gm.call("_build_save_data", player)
	check((data.get("story_flags", []) as Array).has("calamo_met"), "o encontro vai para o save")

	# volta à sala: já conhecido, espera em pé
	change_scene_to_file(PRACA)
	await create_timer(0.6).timeout
	calamo = _calamo()
	check(calamo.get("anim") == "falando" and calamo.get("_frame") == 0, "já conhecido: em pé, parado")
	player = current_scene.get_node("Player")
	player.global_position = calamo.global_position + Vector2(-40, -20)
	await create_timer(1.2).timeout
	check(calamo.get("_frame") > 0, "com o player perto, gesticula")
	calamo.call("talk")
	var menu: Node = current_scene.get_node_or_null("NpcMenu")
	check(menu != null and _box() == null, "depois dos mapas: falar abre o menu (Conversar / Comprar / Sair)")
	var first_greeting := ""
	if menu != null:
		first_greeting = str(menu.get("greeting"))
		check(first_greeting != "" and not menu.call("is_greeting_done"), "o menu abre com uma saudação sendo digitada")
		check((menu.get("buttons") as Array)[0].modulate.a < 0.1, "as opções só entram depois da saudação")
		menu.call("complete_greeting")
		await create_timer(0.4).timeout
		check((menu.get("buttons") as Array)[0].modulate.a > 0.9, "E completa a saudação e as opções aparecem")
		menu.call("_choose", &"talk")
	await create_timer(0.1).timeout
	var box: Node = _box()
	check(box != null and box.get("data").get("id") == "calamo_conversa_1", "Conversar: conversa curta")
	if box != null:
		box.call("close")
	await create_timer(0.5).timeout
	calamo.call("talk")
	menu = current_scene.get_node_or_null("NpcMenu")
	check(menu != null and str(menu.get("greeting")) != first_greeting, "na visita seguinte, outra saudação")
	if menu != null:
		menu.call("_choose", &"shop")
	await create_timer(0.1).timeout
	box = _box()
	check(box != null and box.get("data").get("id") == "calamo_nada_a_venda", "Comprar: nada à venda (ainda)")
	check(current_scene.get_node_or_null("ShopScreen") == null, "e não abre tela de loja")
	if box != null:
		box.call("close")
	await create_timer(0.5).timeout
	calamo.call("talk")
	menu = current_scene.get_node_or_null("NpcMenu")
	if menu != null:
		menu.call("_choose", &"")
	await create_timer(0.3).timeout
	check(_box() == null and not paused and calamo.call("can_talk"), "Sair fecha e dá para falar de novo")
	_end()

func _check_first_talk(calamo: Node2D, gm: Node) -> void:
	check(calamo.call("can_talk"), "depois do susto dá para falar com ele")
	var maps: GDScript = load("res://scripts/systems/cartographer_maps.gd")
	check((maps.call("notes") as Array).is_empty(), "sem os mapas dele, nenhuma anotação no mapa")
	var prompt: Node2D = calamo.get_node("Prompt")
	check(prompt.visible, "a placa \"Falar\" aparece")
	calamo.call("talk")
	var box: Node = _box()
	check(box != null, "E abre a caixa de conversa")
	if box == null:
		return
	check(paused, "o jogo pausa durante a conversa")
	check(box.get("data").get("id") == "calamo_encontro", "a 1ª conversa é o encontro")
	await create_timer(0.1).timeout
	check(not box.call("is_line_complete"), "a fala aparece letra a letra")
	box.call("complete_line")
	check(box.call("is_line_complete"), "E mostra a fala inteira")
	var lines: int = (box.get("data").get("lines") as PackedStringArray).size()
	for i in lines:
		box.call("next_line")
	await create_timer(0.5).timeout
	check(_box() == null and not paused, "depois da última fala a caixa fecha e o jogo volta")
	check(gm.call("has_flag", "mapa_santuario") and gm.call("has_flag", "mapa_ruinas"), "ele dá os mapas do Santuário e das Ruínas")
	var panel := MapPanelProbe.new()
	var shown: Array = panel.rooms_shown()
	check(shown.has("res://scenes/world/santuario/santuario_03_passagem.tscn"), "o mapa mostra a sala que ele desenhou, mesmo sem visitar")
	check(not shown.has("res://scenes/world/santuario/santuario_04_fenda.tscn"), "mas não a Fenda, onde ele não foi")
	var notes: Array = maps.call("notes")
	var data: Resource = load("res://data/world_map.tres")
	var known := true
	for n: Dictionary in notes:
		known = known and not (data.call("room", n["scene"]) as Dictionary).is_empty() and str(n["text"]) != ""
	check(notes.size() == 10 and known, "com os mapas vêm as 10 anotações, cada uma numa sala que existe (%d)" % notes.size())

func _box() -> Node:
	return current_scene.get_node_or_null("DialogBox")

func _calamo() -> Node2D:
	var found := current_scene.find_children("Calamo", "", true, false)
	return found[0] as Node2D if not found.is_empty() else null

func _end() -> void:
	print("FALHAS: %d" % fails)
	quit(fails)


## O que o mapa mostraria (a mesma regra do MapPanel.visible_rooms), sem montar a tela.
class MapPanelProbe:
	func rooms_shown() -> Array:
		var list: Array = []
		var gm: Node = Engine.get_main_loop().root.get_node("GameManager")
		var data: Resource = load("res://data/world_map.tres")
		var maps: GDScript = load("res://scripts/systems/cartographer_maps.gd")
		for r: Dictionary in data.get("rooms"):
			if (gm.get("visited_rooms") as Array).has(r["scene"]) or maps.call("shows", r):
				list.append(r["scene"])
		return list
