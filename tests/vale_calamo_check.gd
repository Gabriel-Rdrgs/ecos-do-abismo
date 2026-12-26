extends "res://tests/vale_route_check.gd"

## Verifica o Cálamo na C3 (costela alta), o rastro de folhas na C2/C3, a loja calamo_vale,
## a rota (CalamoRoute) e o mapa do Vale dos Colossos (CartographerMaps + world_map.tres).
## Rode: godot --headless --path . -s res://tests/vale_calamo_check.gd

func _checks() -> void:
	var route: GDScript = load("res://scripts/systems/calamo_route.gd")
	var maps: GDScript = load("res://scripts/systems/cartographer_maps.gd")
	var shop_cls: GDScript = load("res://scripts/systems/shop_data.gd")
	var item_cls: GDScript = load("res://scripts/systems/item_data.gd")
	var dialog_cls: GDScript = load("res://scripts/systems/dialog_data.gd")

	# C2: rastro de folhas do Cálamo
	await _enter_vale("vale_02_braco.tscn", "porta_dir")
	var gm := root.get_node("GameManager")
	gm.call("set_flag", "calamo_mapas")
	route.call("on_room_entered")
	check(current_scene.has_node("Decor/FolhasDoCalamo30") and current_scene.has_node("Decor/FolhasDoCalamo12"),
		"C2: folhas do Cálamo marcam o rastro até a C3")
	check(str(route.call("current_area")) == "vale", "CalamoRoute move o Cálamo para o Vale ao entrar")

	# C3: Cálamo na costela alta + folha na entrada
	await _enter_vale("vale_03_peito.tscn", "porta_dir")
	gm.call("set_flag", "calamo_mapas")
	route.call("on_room_entered")
	var calamo := current_scene.get_node_or_null("Calamo")
	check(calamo != null and current_scene.has_node("Decor/FolhasDoCalamo86"),
		"C3: Cálamo está na costela alta e folha na entrada")
	if calamo == null:
		return
	calamo.call("refresh_route")
	check(bool(calamo.get("is_present")), "Cálamo está presente na C3 enquanto o jogador explora o Vale")
	check(str(calamo.get("shop_id")) == "calamo_vale", "Cálamo na C3 usa a loja calamo_vale")

	# Loja, item e bilhetes do Vale
	var shop: Variant = shop_cls.call("find", "calamo_vale")
	var item: Variant = item_cls.call("find", "mapa_vale")
	check(shop != null and item != null, "loja calamo_vale e item mapa_vale carregam")
	check(dialog_cls.call("find", "bilhete_vale") != null and dialog_cls.call("find", "bilhete_banca_vale") != null,
		"bilhetes do Cálamo para o Vale e para a banca existem")

	# CartographerMaps: mostra C1..C3, C5..C7, esconde a pista do Veloz (C4) e traz as anotações
	maps.call("give", "vale")
	check(bool(maps.call("has_map", "vale")), "CartographerMaps registra o mapa do Vale")
	check(bool(maps.call("shows", {"area": "vale", "scene": VALE + "vale_03_peito.tscn"})),
		"mapa do Vale mostra a C3 (Peito Aberto)")
	check(not bool(maps.call("shows", {"area": "vale", "scene": VALE + "vale_04_leito.tscn"})),
		"mapa do Vale esconde a pista do Veloz (C4) até ser visitada")
	var all_notes: Array = maps.call("notes")
	var vale_notes := all_notes.filter(func(n: Dictionary) -> bool:
		return str(n.get("scene", "")).begins_with(VALE))
	check(vale_notes.size() >= 5, "mapa do Vale traz as anotações do Cálamo (%d)" % vale_notes.size())

	# Descansar depois de ter o mapa manda o Cálamo de volta ao Santuário
	route.call("on_rest")
	check(bool(route.call("has_left", "vale")) and not bool(calamo.get("is_present")),
		"após descansar com o mapa, Cálamo volta para a banca do Santuário")
