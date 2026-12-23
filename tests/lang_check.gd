extends SceneTree

## Versão em inglês: percorre as telas com o idioma trocado e procura português esquecido. Como rodar (na raiz):
##     godot --headless --path . -s res://tests/lang_check.gd
## A lista completa de textos (inclusive os que este teste não abre) é conferida por `python3 tools/i18n/textos.py`.
## Com OUT=<pasta> e janela, salva uma foto de cada tela.

const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
const TAB_COUNT := 6
## Nomes próprios com acento, que ficam iguais nas duas línguas.
const NAMES := ["Cálamo", "Dália", "Ásper", "Português"]

var fails := 0
var _portuguese: Array[String] = []
var _accents := RegEx.create_from_string("[ãõçáéíóúâêôàÃÕÇÁÉÍÓÚÂÊÔÀ]")

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func wait(sec: float) -> void:
	await create_timer(sec, true).timeout

func _ui(file: String) -> GDScript:
	return load("res://scripts/ui/%s.gd" % file)

func _all(folder: String) -> Array[Resource]:
	var out: Array[Resource] = []
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".tres"):
			out.append(load(folder.path_join(file)))
	return out

## Os textos que aparecem na tela, já como o jogador os vê.
func _shown() -> Array[String]:
	var out: Array[String] = []
	for node: Node in root.find_children("*", "Control", true, false):
		var control := node as Control
		if not control.is_visible_in_tree():
			continue
		if control is Label or control is Button:
			var text: String = control.atr(control.get("text"))
			if not text.strip_edges().is_empty():
				out.append(text)
	return out

func _is_portuguese(text: String) -> bool:
	var clean := text
	for proper: String in NAMES:
		clean = clean.replace(proper, "").replace(proper.to_upper(), "")
	if _accents.search(clean) != null:
		return true
	for words in _portuguese:
		if words in clean:
			return true
	return false

func _screen(what: String) -> void:
	var texts := _shown()
	var bad: Array[String] = []
	for text in texts:
		if _is_portuguese(text):
			bad.append(text.replace("\n", " / "))
	check(bad.is_empty() and not texts.is_empty(), "%s: %d textos em inglês %s" % [what, texts.size(), bad if not bad.is_empty() else ""])
	var out := OS.get_environment("OUT")
	if not out.is_empty():
		root.get_texture().get_image().save_png("%s/en_%s.png" % [out, what.to_snake_case().replace(" ", "_").replace(":", "")])

func _run() -> void:
	var gm: Node = root.get_node("GameManager")
	var inv: Node = root.get_node("Inventory")
	var lang: GDScript = load("res://scripts/systems/lang.gd")
	check(lang.call("current") == "pt_BR", "no editor e nos testes, o padrão é o português")
	check(TranslationServer.translate("Voltar") == "Voltar", "em português, o texto original")
	var po: Translation = load("res://assets/i18n/en.po")
	for source: String in po.get_message_list():
		var english := str(po.get_message(source))
		if source.length() >= 6 and english != source and not "%" in source and not "\n" in source and source.contains(" "):
			_portuguese.append(source)
	TranslationServer.set_locale("en")
	check(lang.call("current") == "en" and lang.call("other") == "pt_BR", "idioma trocado")

	change_scene_to_file("res://scenes/ui/title_screen.tscn")
	await wait(1.6)
	check((current_scene.get_node("LanguageButton") as Button).text == "Português", "título: o botão oferece a outra língua")
	_screen("Titulo")
	current_scene.call("_open_slots_panel")
	await wait(0.2)
	_screen("Slots")
	change_scene_to_file("res://scenes/ui/extras_screen.tscn")
	await wait(1.2)
	_screen("Extras")
	change_scene_to_file("res://scenes/ui/credits_ending.tscn")
	await wait(2.6)
	_screen("Fim da demo")

	gm.call("new_game")
	change_scene_to_file(PRACA)
	await wait(1.5)
	var p: Node = gm.call("current_player")
	for item: Resource in _all("res://data/items"):
		inv.call("add", item.get("id"), 1)
	for memory: Resource in _all("res://data/memories"):
		p.get("memories").call("learn", memory.get("id"))
	for weapon: Resource in _all("res://data/weapons"):
		p.get("weapons").call("learn", weapon.get("id"))
	for flag in ["mapa_santuario", "mapa_ruinas", "mapa_vila", "mapa_cavernas", "carrasco_vencido", "visto_oco", "visto_mariposa", "lembranca_oco"]:
		gm.call("set_flag", flag)
	p.call("_set_eco", 700)
	await wait(2.5)
	_screen("Sala")

	var screen: Node = current_scene.find_children("InventoryScreen", "", true, false)[0]
	screen.call("open", p, 0)
	for tab in TAB_COUNT:
		screen.call("set_tab", tab)
		await wait(0.35)
		var cells: Array = screen.get_node("Inventory").get("_rows") if tab < TAB_COUNT - 1 else []
		for i in cells.size():
			screen.get_node("Inventory").call("_show", screen.get_node("Inventory").get("_entries")[i])
			var bad := _shown().filter(_is_portuguese)
			if not bad.is_empty():
				check(false, "aba %d, item %d: %s" % [tab, i, bad])
		_screen("Inventario %d" % tab)
	screen.call("_close_current")
	await wait(0.6)

	var rest: Node = current_scene.find_child("RestMenu", true, false)
	rest.call("open", p)
	await wait(0.6)
	_screen("Ancora")
	rest.get("level_button").emit_signal("pressed")
	await wait(0.6)
	for stat: String in rest.get("_rows"):
		(rest.get("_rows")[stat]["button"] as Control).grab_focus()
		await process_frame
		_screen("Nivel " + stat)
	var memories := rest.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n.get_script() == _ui("memory_panel"))
	rest.call("_show_main")
	rest.call("_show_memory_panel")
	await wait(0.5)
	for memory: Resource in _all("res://data/memories"):
		(memories[0] as Node).call("_show_detail", memory)
		await process_frame
		if memory.get("id") in ["gume_eco", "lamina_sagrada", "luz_reconfortante"] or _shown().any(_is_portuguese):
			_screen("Memoria " + str(memory.get("id")))
	var rows: Dictionary = rest.get("memory_panel").get("_rows")
	var last: Control = rows.values()[-1]
	for row: Control in rows.values():
		row.grab_focus()
		await process_frame
		if row.get_global_rect().end.y > last.get_global_rect().end.y:
			last = row
	last.grab_focus()
	await wait(0.2)
	check(last.get_global_rect().end.y <= (rest.get("memory_panel").get("back_button") as Control).get_global_rect().position.y,
		"memórias: com todas aprendidas, a lista rola e a última linha aparece inteira")
	_screen("Memorias fim")
	rest.call("_show_main")
	rest.call("_show_weapon_panel")
	var weapons := rest.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n.get_script() == _ui("weapon_panel"))
	check(weapons.size() == 1, "painel de armas presente")
	await wait(0.5)
	_screen("Arma")
	change_scene_to_file(PRACA)
	paused = false
	await wait(1.2)
	p = gm.call("current_player")

	for shop: Resource in _all("res://data/shops"):
		var ui: Node = _ui("shop_screen").call("open", self, shop, p)
		await wait(0.4)
		for i in (ui.get("items") as Array).size():
			ui.call("_select", i)
			await process_frame
			if i == 0 or _shown().any(_is_portuguese):
				_screen("Loja %s %d" % [shop.resource_path.get_file().get_basename(), i])
		ui.queue_free()
		paused = false
		await process_frame
	var tallest := 0.0
	for lore: Resource in _all("res://data/lore"):
		var panel: Node = _ui("lore_panel").call("open", self, lore)
		await wait(0.12)
		if _shown().any(_is_portuguese) or lore.resource_path.ends_with("ruinas_guardiao_aviso.tres"):
			await wait(0.6)
			_screen("Estela " + lore.resource_path.get_file().get_basename())
		for label: Label in panel.find_children("*", "Label", true, false):
			tallest = maxf(tallest, label.get_global_rect().end.y)
		panel.queue_free()
		paused = false
		await process_frame
	check(tallest <= 648.0, "estelas: nenhuma passa da tela (%d)" % roundi(tallest))

	var dialog: Resource = (load("res://scripts/systems/dialog_data.gd") as GDScript).new()
	dialog.set("speaker", "Sábia Elowen")
	dialog.set("lines", PackedStringArray(["Não precisa se anunciar. Seu eco chega antes de você."]))
	var box: Node = _ui("dialog_box").call("open", self, dialog)
	await wait(0.4)
	box.call("complete_line")
	await process_frame
	await process_frame
	_screen("Dialogo")
	box.queue_free()
	paused = false
	var menu: Node = _ui("npc_menu").call("open", self, "Sábia Elowen", [["falar", "Falar"], ["loja", "Comprar"]],
		"Fale. Eu estava lendo, mas o livro espera. Ele não tem pressa.")
	await wait(0.4)
	menu.call("complete_greeting")
	await wait(0.4)
	_screen("Menu NPC")
	menu.queue_free()
	paused = false
	_ui("area_title").call("show_title", current_scene, "Cavernas de Cristal")
	await wait(1.0)
	_screen("Area")
	var pause_menu: Node = null
	for node in current_scene.find_children("*", "", true, false):
		if node.get_script() == load("res://scripts/ui/pause_menu.gd"):
			pause_menu = node
	pause_menu.call("open")
	await wait(0.5)
	_screen("Pausa")
	paused = false
	TranslationServer.set_locale("pt_BR")
	check(TranslationServer.translate("Voltar") == "Voltar", "de volta ao português")
	print("FALHAS: %d" % fails)
	quit(fails)
