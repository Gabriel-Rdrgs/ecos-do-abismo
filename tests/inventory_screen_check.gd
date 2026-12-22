extends SceneTree

## Teste automático da tela do inventário (docs/02_technical/inventario.md, seção 2.4; passo 1.5).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/inventory_screen_check.gd
## Confere:
## - 6 abas; F avança, R volta, RB/LB no controle; o direcional do controle não troca de aba;
## - aba Consumíveis: a Lasca de Âmbar primeiro (mesmo fora do cinto), depois os consumíveis que tem;
## - confirmar tira do cinto / põe no 1º espaço vazio; cinto cheio: escolhe o espaço com ← / →
##   (confirmar troca, Esc cancela sem fechar a tela);
## - abas Memórias, Objetos (mapas, pergaminho, Âmbar de Colosso) e Habilidades listam o que o player tem;
## - aba Mapa em branco até o primeiro mapa do Cálamo;
## - ícone grande (o do Dash) fica do tamanho da célula.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
const AMBER := "lasca_de_ambar"
const NEEDLES := "agulhas_de_cristal"
const HOLY := "sebo_consagrado"
const LAMP := "sebo_de_lampadario"
const TAB_MEMORIES := 1
const TAB_OBJECTS := 2
const TAB_ABILITIES := 3
const TAB_MAP := 5
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _send(event: InputEvent) -> void:
	event.set("pressed", true)
	Input.parse_input_event(event)
	await process_frame
	var up: InputEvent = event.duplicate()
	up.set("pressed", false)
	Input.parse_input_event(up)
	await process_frame

func _action(action: String) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = action
	return ev

func _pad(button: int) -> InputEventJoypadButton:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	return ev

func _key(code: Key) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	return ev

func _ids(panel: Node) -> Array:
	var out: Array = []
	for e: Dictionary in panel.get("_entries"):
		out.append(e["id"])
	return out

func _run() -> void:
	var gm: Node = root.get_node("GameManager")
	var inv: Node = root.get_node("Inventory")
	gm.call("new_game")
	change_scene_to_file(PRACA)
	await create_timer(0.8).timeout
	var p: Node = current_scene.get_node("Player")
	var belt: Node = p.get("belt")
	var screen: Node = current_scene.find_children("InventoryScreen", "", true, false)[0]
	var panel: Node = screen.get_node("Inventory")
	var map: Node = screen.get("map_panel")

	# --- Abas ---
	screen.call("open", p, 0)
	await process_frame
	check(screen.call("is_open") and paused and panel.visible, "abre na aba Consumíveis, jogo pausado")
	check(_ids(panel) == [AMBER], "jogo novo: só a Lasca de Âmbar (%s)" % [_ids(panel)])
	await _send(_action("switch_item"))
	check(int(screen.get("tab")) == TAB_MEMORIES and int(panel.get("tab")) == TAB_MEMORIES, "F: próxima aba (Memórias)")
	await _send(_action("switch_spell"))
	check(int(screen.get("tab")) == 0, "R: aba anterior (Consumíveis)")
	await _send(_pad(JOY_BUTTON_RIGHT_SHOULDER))
	check(int(screen.get("tab")) == TAB_MEMORIES, "RB: próxima aba")
	await _send(_pad(JOY_BUTTON_LEFT_SHOULDER))
	check(int(screen.get("tab")) == 0, "LB: aba anterior")
	await _send(_pad(JOY_BUTTON_DPAD_RIGHT))
	check(int(screen.get("tab")) == 0, "o direcional do controle não troca de aba (anda na grade)")
	await _send(_action("switch_spell"))
	check(int(screen.get("tab")) == TAB_MAP and map.visible and not panel.visible, "R na 1ª aba dá a volta até o Mapa")
	check(map.get("is_blank") and not (map.get("_view") as Control).visible, "sem mapa do Cálamo: aba Mapa em branco")
	check((map.get("_empty_label") as Label).visible and (map.get("_empty_label") as Label).text.contains("nenhum mapa"),
		"com o aviso de que ainda não tem mapa")
	await _send(_action("switch_item"))
	check(int(screen.get("tab")) == 0, "F no Mapa dá a volta para Consumíveis")
	screen.call("set_tab", TAB_MAP) # com o mapa: desenho de volta
	gm.call("set_flag", "mapa_santuario")
	screen.call("set_tab", TAB_MAP)
	check(not map.get("is_blank") and (map.get("_view") as Control).visible, "com o mapa do Cálamo, o desenho aparece")

	# --- Consumíveis e cinto ---
	inv.call("add", NEEDLES, 3)
	inv.call("add", LAMP, 1)
	belt.call("unequip", AMBER)
	screen.call("set_tab", 0)
	await process_frame
	check(_ids(panel) == [AMBER, NEEDLES, LAMP], "âmbar primeiro (mesmo fora do cinto), depois os que tem (%s)" % [_ids(panel)])
	var rows: Array = panel.get("_rows")
	check(not (panel.get("_entries")[0] as Dictionary)["marked"], "âmbar fora do cinto: sem a marca")
	(rows[1] as Button).grab_focus()
	await process_frame
	await _send(_key(KEY_E))
	check(belt.get("equipped") == [NEEDLES, "", "", "", ""], "E num item fora do cinto: 1º espaço vazio (o do âmbar, que saiu) (%s)" % [belt.get("equipped")])
	check((panel.get("_name") as Label).text == "Agulhas de Cristal" and (panel.get("_status") as Label).text.contains("espaço"),
		"o painel mostra o item e o espaço dele (%s)" % (panel.get("_status") as Label).text)
	await _send(_key(KEY_J))
	check(belt.get("equipped") == ["", "", "", "", ""], "J num item do cinto: tira (o espaço fica vazio)")
	check(int(inv.call("count", NEEDLES)) == 3, "tirar do cinto não gasta nada")
	panel.call("activate", 0)
	check(belt.get("equipped")[0] == AMBER, "o âmbar volta para o cinto")

	# Cinto cheio: hoje só há 4 consumíveis, então o teste enche os 5 espaços repetindo dois.
	inv.call("add", HOLY, 1)
	belt.set("equipped", [AMBER, NEEDLES, LAMP, NEEDLES, LAMP] as Array[String])
	screen.call("set_tab", 0)
	await process_frame
	rows = panel.get("_rows")
	var holy := _ids(panel).find(HOLY)
	(rows[holy] as Button).grab_focus()
	await process_frame
	await _send(_action("ui_accept"))
	check(panel.get("picking") == HOLY and int(panel.get("pick_slot")) == 0, "cinto cheio: confirmar abre a escolha do espaço")
	await _send(_action("ui_right"))
	await _send(_action("ui_right"))
	await _send(_action("ui_left"))
	check(int(panel.get("pick_slot")) == 1, "← / → escolhem o espaço (%d)" % int(panel.get("pick_slot")))
	await _send(_action("switch_item"))
	check(int(screen.get("tab")) == 0, "escolhendo o espaço, F não troca de aba")
	await _send(_action("ui_cancel"))
	check(panel.get("picking") == "" and screen.call("is_open") and belt.get("equipped")[1] == NEEDLES,
		"Esc cancela a escolha (sem fechar a tela nem mudar o cinto)")
	(panel.get("_rows")[holy] as Button).grab_focus()
	await process_frame
	await _send(_key(KEY_E))
	await _send(_action("ui_left"))
	await _send(_key(KEY_E))
	check(belt.get("equipped") == [AMBER, NEEDLES, LAMP, NEEDLES, HOLY], "confirmar troca o espaço escolhido (%s)" % [belt.get("equipped")])

	# --- Outras abas ---
	screen.call("set_tab", TAB_MEMORIES)
	var known: Array = p.get("memories").get("known")
	check(_ids(panel).size() == known.size(), "Memórias: as conhecidas (%d)" % known.size())
	panel.call("activate", 0)
	screen.call("set_tab", TAB_OBJECTS)
	check(_ids(panel).has("mapa_santuario") and not _ids(panel).has("mapa_ruinas"), "Objetos: o mapa que tem (%s)" % [_ids(panel)])
	inv.call("add", "ambar_de_colosso", 2)
	screen.call("set_tab", TAB_OBJECTS)
	check(_ids(panel).has("ambar_de_colosso"), "Objetos: Âmbar de Colosso na bolsa aparece")
	screen.call("set_tab", TAB_ABILITIES)
	check(_ids(panel).is_empty() and (panel.get("_empty") as Label).visible, "Habilidades: vazia mostra o aviso")
	p.get("abilities").call("unlock", &"dash")
	screen.call("set_tab", TAB_ABILITIES)
	check(_ids(panel) == ["dash"], "Habilidades: o Dash depois de ganho")
	await process_frame
	var dash_icon: Control = (panel.get("_rows")[0] as Node).get_node("Icon")
	check(dash_icon.size.x <= 52.0 and dash_icon.size.y <= 52.0,
		"ícone grande (Dash) cabe na célula (%s)" % [dash_icon.size])

	await _send(_action("ui_cancel"))
	check(not screen.call("is_open") and not paused, "Esc fecha a tela e o jogo volta")
	print("FALHAS: %d" % fails)
	quit(fails)
