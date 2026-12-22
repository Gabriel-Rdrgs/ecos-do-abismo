extends SceneTree

## Teste das salas das Cavernas de Cristal (K1–K8), sem jogar: as cenas abrem, as portas e os poços apontam
## para salas e entradas que existem (e as duas pontas combinam), o player e as entradas não nascem dentro da
## pedra, nada flutua (as regras do ruinas_v2_route_check), as travas estão no lugar e os cristais que repetem
## vozes (um por sala, frases diferentes) falam quando o player chega, uma vez só; os lugares de NPC ficam vazios.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/cavernas_rooms_check.gd

const DIR := "res://scenes/world/cavernas/"
const ROOMS := ["cavernas_01_galeria.tscn", "cavernas_02_mina.tscn", "cavernas_03_poco.tscn", "cavernas_04_laboratorio.tscn",
	"cavernas_05_criptas.tscn", "cavernas_06_espelhos.tscn", "cavernas_07_coracao.tscn", "cavernas_08_descida.tscn"]
## Ligações que o lado de lá ainda não tem (a porta da Fenda Leste é do chat A, depois do merge).
const PENDING := ["res://scenes/world/santuario/santuario_04_fenda.tscn::porta_dir"]
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var links := {}
	for scene: String in ROOMS:
		check(ResourceLoader.exists(DIR + scene), "%s existe" % scene)
		var room: Node = load(DIR + scene).instantiate()
		_check_inside_free(room, scene)
		for x: Node in room.get_node("Exits").get_children():
			var target: String = x.get("target_scene")
			var entry: String = str(x.get("target_entry"))
			links[DIR + scene + "::" + x.name] = target + "::" + entry
			var key := target + "::" + entry
			if PENDING.has(key):
				print("     (pendente: %s -> %s, o chat A abre a passagem)" % [scene, key])
				continue
			check(ResourceLoader.exists(target), "%s/%s leva a uma sala que existe (%s)" % [scene, x.name, target])
			if ResourceLoader.exists(target):
				check(_entries_of(target).has(entry), "%s/%s: a entrada \"%s\" existe em %s" % [scene, x.name, entry, target.get_file()])
		room.free()
	_check_traps()
	await _check_npc_spots()
	_check_quest_places()
	await _check_echo_crystals()
	var rules: Object = load("res://tests/ruinas_v2_route_check.gd").new()
	for scene: String in ROOMS:
		rules.call("_check_decor_grounded", load(DIR + scene).instantiate())
		rules.call("_check_nothing_floats", load(DIR + scene).instantiate())
	fails += int(rules.get("fails"))
	rules.free()
	print("FALHAS: %d" % fails)
	quit(fails)

func _entries_of(scene: String) -> Array[String]:
	var room: Node = load(scene).instantiate()
	var list: Array[String] = []
	for e: Node in room.get_node("Entries").get_children():
		list.append(str(e.get("entry_id")))
	room.free()
	return list

## O PlayerSpawn e as entradas de porta estão no ar (não dentro da pedra).
func _check_inside_free(room: Node, scene: String) -> void:
	var terrain: TileMapLayer = room.get_node("Terrain")
	var points: Array = [["PlayerSpawn", (room.get_node("PlayerSpawn") as Node2D).position]]
	for e: Node in room.get_node("Entries").get_children():
		points.append([e.name, (e as Node2D).position])
	for p: Array in points:
		var pos: Vector2 = p[1]
		var cell := Vector2i(floori(pos.x / 32.0), floori((pos.y - 11.0) / 32.0))
		check(terrain.get_cell_source_id(cell) == -1, "%s: %s fora da pedra (%s)" % [scene, p[0], pos])

## Cada trava no lugar certo (o que o layout promete).
func _check_traps() -> void:
	var k1: Node = load(DIR + "cavernas_01_galeria.tscn").instantiate()
	check(k1.has_node("TravaLisa"), "K1: a chaminé tem parede lisa (Garra)")
	check(k1.has_node("Decor/LugarCalamo"), "K1: lugar do Cálamo no começo da área")
	k1.free()
	var k2: Node = load(DIR + "cavernas_02_mina.tscn").instantiate()
	check(k2.has_node("PortaoDeCristal") and k2.has_node("TrancaDaArena"), "K2: portão de cristal e a tranca da arena")
	k2.free()
	var k3: Node = load(DIR + "cavernas_03_poco.tscn").instantiate()
	check(k3.has_node("Checkpoint"), "K3: Âncora")
	var t3: TileMapLayer = k3.get_node("Terrain")
	check(t3.get_cell_source_id(Vector2i(15, -51)) != -1, "K3: a boca do Arquivo está fechada (entulho)")
	k3.free()
	var k4: Node = load(DIR + "cavernas_04_laboratorio.tscn").instantiate()
	check(k4.has_node("TravaCristal"), "K4: cristal grosso (Investida)")
	check(k4.has_node("Decor/LugarNara"), "K4: lugar da Nara")
	check(k4.has_node("Checkpoint"), "K4: Âncora (serve ao Cristal Vivo e ao Lapidário)")
	k4.free()
	var k5: Node = load(DIR + "cavernas_05_criptas.tscn").instantiate()
	check(not k5.has_node("Checkpoint") and k5.has_node("Escuro"), "K5: o escuro (Lamparina), sem Âncora (ela está na K4)")
	k5.free()
	var k6: Node = load(DIR + "cavernas_06_espelhos.tscn").instantiate()
	check(k6.has_node("Decor/LugarElowen") and k6.has_node("TravaEspelho"), "K6: lugar da Elowen e o teto espelhado")
	k6.free()
	var k7: Node = load(DIR + "cavernas_07_coracao.tscn").instantiate()
	check(k7.has_node("Pilar4"), "K7: quatro pilares de cristal")
	k7.free()
	# A Garra numa área antiga (dev, 18/12): o Salão das Ruínas tem a parede lisa e o nicho com o Fragmento.
	var salao: Node = load("res://scenes/world/ruinas/ruinas_04_salao.tscn").instantiate()
	var lisa: Node = salao.get_node_or_null("TravaLisa")
	check(lisa != null and (lisa.get("cells") as Array).size() == 6, "Salão (Ruínas): parede lisa na torre (col. 92, linhas -14 a -9)")
	var frag: Node2D = salao.get_node_or_null("Items/FragmentoDeMemoria2")
	check(frag != null and str(frag.get("memory_id")) == "", "Salão (Ruínas): Fragmento de Memória no nicho")
	if frag != null:
		var t: TileMapLayer = salao.get_node("Terrain")
		var cell := t.local_to_map(t.to_local(frag.position + Vector2(0, 30)))
		check(t.get_cell_source_id(cell) != -1 and cell.y == -14, "Salão (Ruínas): o Fragmento está no chão do nicho (linha -14, 9 acima da passagem)")
	salao.free()
	var k8: Node = load(DIR + "cavernas_08_descida.tscn").instantiate()
	check(k8.has_node("TravaGelo"), "K8: o gelo fecha a Descida Fria")
	k8.free()

## Cristais que repetem vozes: K1, K2, K4, K5, K6 e K8 têm um, cada um com uma frase diferente; o player
## chegando perto faz a frase aparecer (e sumir depois), e só uma vez por visita.
func _check_echo_crystals() -> void:
	var seen: Array[String] = []
	for scene: String in ROOMS:
		var room: Node = load(DIR + scene).instantiate()
		var cr: Node = room.get_node_or_null("Decor/CristalQueFala")
		var wants := not (scene.begins_with("cavernas_03") or scene.begins_with("cavernas_07"))
		check((cr != null) == wants, "%s: %s cristal que fala" % [scene, "tem" if wants else "não tem"])
		if cr != null:
			var text: String = cr.call("line")
			check(text != "" and not seen.has(text), "%s: frase própria (\"%s\")" % [scene, text])
			check(cr.get("whisper") != null, "%s: o cristal tem sussurro" % scene)
			seen.append(text)
		room.free()
	var crystal: Node2D = load("res://scripts/world/cavernas_echo_crystal.gd").new()
	crystal.set("dialog", load("res://data/dialog/cavernas_cristal_k1.tres"))
	crystal.position = Vector2(4000, 4000)
	root.add_child(crystal)
	var player: Node2D = load("res://scenes/player/player.tscn").instantiate()
	player.position = Vector2(3000, 4000)
	root.add_child(player)
	await _frames(4)
	check(not crystal.get("has_spoken") and not _caption(crystal).visible, "cristal: calado com o player longe")
	player.position = Vector2(4000, 3990)
	await _frames(6)
	check(crystal.get("has_spoken") and _caption(crystal).visible and _caption(crystal).text == crystal.call("line"), "cristal: fala quando o player chega")
	await create_timer(0.8).timeout
	check(_caption(crystal).modulate.a > 0.95, "cristal: a frase aparece inteira")
	await create_timer(float(crystal.get("hold_time")) + 1.5).timeout
	check(not _caption(crystal).visible, "cristal: a frase some sozinha")
	player.position = Vector2(3000, 4000)
	await _frames(4)
	player.position = Vector2(4000, 3990)
	await _frames(6)
	check(not _caption(crystal).visible, "cristal: não repete na mesma visita")
	player.queue_free()
	crystal.queue_free()
	await _frames(2)

## Os lugares de NPC das Cavernas ficam vazios até o arco de cada um chegar (o chat A põe os NPCs): o
## NpcSpot cria o NPC de quem estiver na lista dele, então o id do lugar não pode ser o de um NPC do Santuário
## (com "elowen", a Elowen da biblioteca aparecia no Salão dos Espelhos desde o começo).
func _check_npc_spots() -> void:
	var expected := {"cavernas_01_galeria.tscn": &"calamo", "cavernas_04_laboratorio.tscn": &"nara",
		"cavernas_06_espelhos.tscn": &"elowen_espelhos", "cavernas_08_descida.tscn": &"calamo_descida"}
	for scene: String in expected:
		var room: Node = load(DIR + scene).instantiate()
		root.add_child(room)
		await _frames(2)
		var spots := room.find_children("*", "NpcSpot", true, false)
		check(spots.size() == 1 and spots[0].get("npc_id") == expected[scene],
			"%s: um lugar de NPC (%s)" % [scene, expected[scene]])
		for spot: Node in spots:
			check(spot.get_child_count() == 0, "%s: o lugar %s está vazio (nenhum NPC aparece antes do arco)"
				% [scene, spot.get("npc_id")])
		room.queue_free()
		await _frames(2)

## Lugares das quests aprovados pelo dev (19/12): o cristal escondido da Nara na alcova alta do K3 (só com a
## Garra) e, no K8, a marca torta da Lira (etapa 4 do Cálamo) no fundo, depois de onde ele para (no alto).
func _check_quest_places() -> void:
	var k3: Node = load(DIR + "cavernas_03_poco.tscn").instantiate()
	var nara := k3.get_node_or_null("Decor/LugarCristalNara") as Node2D
	var layer := k3.get_node("Terrain") as TileMapLayer
	check(nara != null, "K3: lugar do cristal escondido da Nara")
	if nara != null:
		var cell := layer.local_to_map(layer.to_local(nara.position + Vector2(0, -8)))
		check(layer.get_cell_source_id(cell) == -1 and layer.get_cell_source_id(cell + Vector2i.DOWN) != -1
			and cell == Vector2i(-2, -27), "K3: o lugar da Nara fica no chão da alcova (%s)" % cell)
	k3.free()
	var k8: Node = load(DIR + "cavernas_08_descida.tscn").instantiate()
	var mark := k8.get_node_or_null("Decor/MarcaDaLira")
	check(mark != null and mark.get("flag_id") == "lira_marca_4", "K8: a marca torta da Lira (lira_marca_4)")
	var spot := k8.get_node_or_null("Decor/LugarCalamoDescida") as Node2D
	if mark != null and spot != null:
		check((mark as Node2D).position.y > spot.position.y + 32 * 30,
			"K8: a marca fica no fundo, bem abaixo do lugar do Cálamo (no alto)")
	k8.free()

func _frames(n: int) -> void:
	for i in n:
		await physics_frame

func _caption(crystal: Node) -> Label:
	return crystal.get("caption") as Label
