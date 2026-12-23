extends SceneTree

## Teste automático das Três Batidas (LostVagantes, KnockingWall, VaganteHouse, RescuedVagante; Fase 7D).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/lost_vagantes_check.gd
## Confere, para cada Vagante perdido:
## - a parede está fechada; ele bate quando há alguém por perto; golpe não abre;
## - responder (Bater) abre a parede, solta a marca "batida_<id>" e o nicho é um espaço vazio com chão;
## - ao voltar à sala, a parede continua aberta e ele não está mais lá;
## - na Vila, a janela da casa fica acesa e o presente espera na porta: entrega uma vez, o valor certo;
## - no Santuário, ele aparece só depois de achado.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const WALLS := {
	"ruinas_ponte": "ruinas/ruinas_05_corredor",
	"vila_porao": "vila/vila_02_ruas",
	"cavernas_criptas": "cavernas/cavernas_05_criptas",
	"cavernas_poco": "cavernas/cavernas_03_poco",
}
const HOUSES := {
	"vila/vila_01_portoes": ["ruinas_ponte", "vila_porao", "cavernas_criptas"],
	"vila/vila_02_ruas": ["cavernas_poco"],
}
var fails := 0
var gm: Node
var p: Node2D
var data: GDScript

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _open(room: String) -> void:
	change_scene_to_file("res://scenes/world/%s.tscn" % room)
	await create_timer(0.4).timeout
	p = current_scene.get_node("Player")
	p.set_physics_process(false)

func _run() -> void:
	gm = root.get_node("GameManager")
	data = load("res://scripts/systems/lost_vagantes.gd")
	gm.call("new_game")
	check(WALLS.keys() == (data.get("ALL") as Dictionary).keys(), "todo Vagante perdido tem a sua parede no teste")
	for id: String in data.get("ALL"):
		check((data.call("words", id) as String).length() <= 120 and not (data.call("note", id) as String).is_empty(), "%s: frase e bilhete" % id)
	await _open("santuario/santuario_02_praca")
	check(_rescued().size() == 0, "Santuário: ninguém ainda")
	for id: String in WALLS:
		await _wall(id)
	await _open("santuario/santuario_02_praca")
	check(_rescued().size() == WALLS.size(), "Santuário: os %d achados estão lá" % WALLS.size())
	for room: String in HOUSES:
		await _houses(room)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _rescued() -> Array:
	return current_scene.get_node("Decor").get_children().filter(func(n: Node) -> bool: return n.name.begins_with("Resgatado_") and n.get("visible"))

func _wall(id: String) -> void:
	await _open(WALLS[id])
	var knock: Node2D = current_scene.get_node("TresBatidas")
	var wall: Node2D = current_scene.get_node("ParedeDasBatidas")
	var terrain: TileMapLayer = wall.get("terrain")
	var cells: Rect2i = wall.get("cells")
	var hidden: Rect2i = wall.get("secret_rect")
	var side: int = knock.get("room_side")
	check(knock.get("lost_id") == id and terrain.get_cell_source_id(cells.position) != -1, "%s: parede fechada" % id)
	var empty := true
	for y in range(hidden.position.y, hidden.end.y):
		for x in range(hidden.position.x, hidden.end.x):
			empty = empty and terrain.get_cell_source_id(Vector2i(x, y)) == -1
	var floor_ok := true
	for x in range(hidden.position.x, hidden.end.x):
		floor_ok = floor_ok and terrain.get_cell_source_id(Vector2i(x, hidden.end.y)) != -1
	var front := cells.position.x + side
	check(empty and floor_ok and terrain.get_cell_source_id(Vector2i(front, cells.end.y)) != -1 \
		and terrain.get_cell_source_id(Vector2i(front, cells.end.y - 1)) == -1, "%s: nicho vazio, com chão dentro e fora" % id)
	var cam: Camera2D = current_scene.get_node("GameCamera")
	var tile := 32.0
	check(cam.limit_left <= hidden.position.x * tile and cam.limit_right >= hidden.end.x * tile, "%s: o nicho cabe na câmera" % id)
	var veil := wall.get_node_or_null("SecretVeil") as CanvasItem
	var rock: Material = (terrain.get_node("Art") as CanvasItem).material
	var back := current_scene.get_node("DecorBack/FundoDoNicho/Art") as CanvasItem
	check(veil != null and veil.material == rock and back.material == rock, "%s: a pedra falsa e o fundo usam o material da sala" % id)
	# longe: silêncio
	p.global_position = knock.global_position + Vector2(side * 2000.0, -28.0)
	knock.get("_timer").start(0.05)
	await create_timer(0.2).timeout
	check(knock.get("_knocks_left") == 3, "%s: sem ninguém por perto, não bate" % id)
	p.global_position = knock.global_position + Vector2(side * 50.0, -28.0)
	knock.get("_timer").start(0.05)
	await create_timer(1.0).timeout
	check(knock.get("_knocks_left") == 0, "%s: perto, bate três vezes" % id)
	check((knock.get_node("Prompt") as Node2D).visible, "%s: placa Bater" % id)
	check(not (wall.get_node("HurtBox") as Area2D).monitorable, "%s: golpe não abre" % id)
	knock.call("answer")
	await create_timer(1.2).timeout
	check(not gm.call("has_flag", "batida_" + id), "%s: ainda espera a resposta dele" % id)
	await create_timer(1.8).timeout
	check(gm.call("has_flag", "batida_" + id) and terrain.get_cell_source_id(cells.position) == -1, "%s: respondeu e abriu" % id)
	await _open("santuario/santuario_03_passagem")
	await _open(WALLS[id])
	terrain = current_scene.get_node("ParedeDasBatidas").get("terrain") if current_scene.has_node("ParedeDasBatidas") else current_scene.get_node("Terrain")
	check(terrain.get_cell_source_id(cells.position) == -1 and current_scene.get_node("TresBatidas").get("figure") == null, "%s: de volta, aberta e vazia" % id)

func _houses(room: String) -> void:
	await _open(room)
	var inv := root.get_node("Inventory")
	for id: String in HOUSES[room]:
		var house: Node2D = current_scene.get_node("CasaDe_" + id)
		check((house.get_node("Numero") as Label).text == str(data.call("house", id)), "%s: número na porta" % id)
		var facade: Node = null
		for f: Node in current_scene.get_node("DecorBack").get_children():
			if f.get("keep_lit_flag") == "batida_" + id:
				facade = f
		check(facade != null and absf(facade.global_position.x - house.global_position.x) < 100.0, "%s: a fachada é a dele" % id)
		if facade != null:
			facade.call("trigger")
			await create_timer(1.2).timeout
			check(facade.call("lit_windows") == 1, "%s: uma janela fica acesa" % id)
		var gift: Dictionary = (data.get("ALL")[id] as Dictionary)["gift"]
		var eco: int = p.get("eco")
		var slots: int = p.get("memories").get("extra_slots")
		var items: Dictionary = gift.get("items", {})
		var before := {}
		for item: String in items:
			before[item] = inv.call("count", item)
		if not items.is_empty():
			var first: String = items.keys()[0]
			var room_left: int = inv.call("room_for", first)
			inv.call("add", first, room_left)
			check(not house.call("take", p) and house.call("has_gift"), "%s: bolsa cheia, o presente espera" % id)
			inv.call("set_count", first, before[first])
		check(house.call("take", p), "%s: pega o presente" % id)
		var ok: bool = p.get("eco") == eco + int(gift.get("eco", 0)) and p.get("memories").get("extra_slots") == slots + int(gift.get("memory_slot", 0))
		for item: String in items:
			ok = ok and inv.call("count", item) == int(before[item]) + int(items[item])
		check(ok, "%s: o valor certo" % id)
		check(not house.call("take", p) and not house.call("has_gift"), "%s: uma vez só" % id)
