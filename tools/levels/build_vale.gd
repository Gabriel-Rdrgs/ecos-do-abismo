extends "res://tools/levels/level_builder.gd"

## Gera as salas do Vale dos Colossos (layout_vale.md) a partir de tools/levels/vale/*.txt (gerar_mapas.py, com a
## legenda). Feitas: C1 e C2, com arte PROVISÓRIA (terreno e fundo do Santuário; a Mariposa no papel da Gralha de Cal
## e o Oco no do Carniceiro). As artes pedidas estão em docs/05_ai_handoffs/prompts_arte_vale.md.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tools/levels/build_vale.gd
## ATENÇÃO: reescreve as cenas do zero (ajustes feitos à mão no editor se perdem).

const MOTH := "res://scenes/enemy/enemy_moth.tscn"
const OCO := "res://scenes/enemy/enemy_basic.tscn"
const STONE_TINT := Color(0.84, 0.9, 0.83)

func _run() -> void:
	out_dir = "res://scenes/world/vale/"
	maps_dir = "res://tools/levels/vale/"
	DirAccess.make_dir_recursive_absolute(out_dir)
	deco_dir = "res://assets/sprites/world/santuario/"
	skin = "santuario"
	backdrop_scene = "res://scenes/world/vale/vale_backdrop.tscn"
	foreground_scene = "res://scenes/world/vila/vila_foreground.tscn" # vento e poeira

	# C1. Pé do Colosso: entra-se embaixo (Pântano), a primeira pegada em chão largo e vazio, a volta pelos dedos,
	#     a correia da sandália com as Gralhas, e sai-se por cima, do mesmo lado. No alto (col. 20), a boca do
	#     ombro (C6): vê-se e não se alcança.
	begin_room("Vale01Pe", "01_pe.txt")
	open_sky(0, 13, -6, 0)
	open_sky(30, 77, -6, 0)
	open_sky(72, 77, 1, 4)
	close_passage(-6, -1, 17, 20) # até a M4 do Pântano existir
	entry("do_pantano", spawn_point(), 1)
	door_left(9, "vale_02_braco.tscn")
	area_title(6, 16, 21, "Vale dos Colossos Caídos", "Pé do Colosso", {"view_zoom": 0.66, "view_shift": Vector2(180, -60)})
	footprints()
	for c: Vector2i in cells_of("g"):
		crow(c.x, c.y - 1)
	grass(6, 20, 21, 1)
	grass(26, 48, 21, 2, 22.0)
	grass(54, 57, 17, 3)
	grass(62, 65, 13, 4)
	grass(0, 19, 9, 5, 20.0)
	grass(32, 43, 9, 6)
	finish("vale_01_pe.tscn", 72, fy(-5), fy(24))

	# C2. Braço Estendido: a mão fechada (sobe-se pelos nós dos dedos), o Carniceiro sozinho em chão plano e o vão de
	#     10, que só passa com a Passada. A pegada da direita solta uma pedra do alto da mão, que cai no vão. Âncora no
	#     cotovelo. A chaminé de pedra lisa sobe para a C5; a porta da esquerda dá na C3 (fechadas até elas existirem).
	begin_room("Vale02Braco", "02_braco.txt")
	open_sky(16, 89, -8, 2)
	open_sky(90, 101, -8, 2)
	close_passage(-6, -1, 10, 13)
	close_passage(8, 11, -8, -6)
	door_right(96, 14, "vale_01_pe.tscn")
	close_passage(74, 80, 11, 13) # o oco da mão: abre com as Três Batidas (6º Vagante)
	niche_back(90, 5, 6, 3)
	abyss(cx(38), cx(52), fy(19))
	room.get_node("KillZone").set("show_haze", false) # céu aberto: o vão já se lê como queda
	footprints({62: Vector2(cx(68), fy(5))})
	for c: Vector2i in cells_of("c"):
		var beast: Node = inst(OCO, room.get_node("Enemies"), "Carniceiro1", Vector2(mx(c.x), fy(c.y + 1) - 26))
		beast.set("tier", DifficultyTiers.Tier.F3)
		beast.set("max_hp", 200)
		beast.set("attack_damage", 120)
		beast.set("eco_reward", 70)
		beast.set("patrol_range", 96.0)
	grass(13, 17, 14, 1)
	grass(28, 38, 14, 2, 22.0)
	grass(51, 57, 14, 3, 20.0)
	grass(62, 65, 14, 4)
	grass(71, 83, 8, 5)
	finish("vale_02_braco.tscn", 96, fy(-5), fy(19.5))
	quit()

func begin_room(node_name: String, map_file: String) -> void:
	begin(node_name)
	fog_front = 0.5
	fog_back = 0.7
	room.set("ambience", &"vale")
	load_map(map_file)
	for ch: String in ["L", "X", "3", "Q", "Y"]: # pedra especial: também é sólida
		for c: Vector2i in cells_of(ch):
			layer.set_cell(c, 0, SOLID)
	(room.get_node("Terrain/Art") as CanvasItem).modulate = STONE_TINT
	marks.erase("h") # Último Eco 2: entra com a Investida (a frase dele espera o dev)
	place_marks()
	if not cells_of("L").is_empty():
		tile_art("ParedeLisa", "lisa", cells_of("L"))
	if not cells_of("X").is_empty():
		tile_art("CristalGrosso", "cristal", cells_of("X"))

## Último nó da sala: dá Dash, Garra e atributos a quem a abre sozinha no editor (AreaTestStart).
func _before_pack() -> void:
	var start := Node.new()
	start.name = "InicioDeTeste"
	start.set_script(load("res://scripts/world/area_test_start.gd"))
	own(start, room)

func tile_art(node_name: String, kind: String, cells: Array) -> void:
	var art := Node2D.new()
	art.name = node_name
	art.set_script(load("res://scripts/world/cavernas_tile_art.gd"))
	art.position = Vector2(0, 11)
	own(art, room)
	art.set("kind", kind)
	if kind == "lisa":
		art.set("smooth_sheet", load("res://assets/tilesets/ruinas/ruinas_parede_lisa.png"))
		art.set("smooth_scratches", load("res://assets/tilesets/ruinas/ruinas_parede_lisa_riscos.png"))
		art.set("smooth_tint", Color(0.7, 0.76, 0.7))
	var list: Array[Vector2i] = []
	list.assign(cells)
	art.set("cells", list)

## O céu do mapa: apaga a pedra que só marcava a borda do desenho.
func open_sky(c0: int, c1: int, r0: int, r1: int) -> void:
	for r in range(r0, r1 + 1):
		for c in range(c0, c1 + 1):
			layer.erase_cell(Vector2i(c, r))

## Passagem para uma sala que ainda não existe: fechada com pedra.
func close_passage(c0: int, c1: int, r0: int, r1: int) -> void:
	for r in range(r0, r1 + 1):
		for c in range(c0, c1 + 1):
			layer.set_cell(Vector2i(c, r), 0, SOLID)

## As pegadas do mapa (> e <). `stones` = {coluna da pegada: de onde cai a pedra}.
func footprints(stones: Dictionary = {}) -> void:
	for ch: String in [">", "<"]:
		for c: Vector2i in cells_of(ch):
			var f := Area2D.new()
			f.name = "Pegada%d" % c.x
			f.set_script(load("res://scripts/world/vale_footprint.gd"))
			f.position = Vector2(mx(c.x), fy(c.y + 1))
			own(f, room)
			f.set("run_direction", 1 if ch == ">" else -1)
			if stones.has(c.x):
				f.set("stone_from", stones[c.x])

func crow(c: int, row: int) -> void:
	var enemies := room.get_node("Enemies")
	var m := inst(MOTH, enemies, "Gralha%d" % (enemies.get_child_count() + 1), Vector2(mx(c), fy(row)))
	m.set("tier", DifficultyTiers.Tier.F3)
	m.set("max_hp", 30)
	m.set("attack_damage", 86)
	m.set("eco_reward", 15)

func grass(c0: int, c1: int, floor_row: int, seed_value: int, height := 16.0) -> void:
	var g := Node2D.new()
	g.name = "Capim%d" % room.get_node("Decor").get_child_count()
	g.set_script(load("res://scripts/world/vale_grass.gd"))
	g.position = Vector2(cx(c0), fy(floor_row))
	own(g, room.get_node("Decor"))
	g.set("length", cx(c1 + 1) - cx(c0))
	g.set("height", height)
	g.set("seed_value", seed_value)

## Letreiro da área (AreaTitleTrigger); `arrival` = os campos da chegada, com a câmera aberta.
func area_title(c0: int, c1: int, floor_row: int, title: String, subtitle: String, arrival: Dictionary = {}) -> void:
	var a := Area2D.new()
	a.name = "Letreiro"
	a.set_script(load("res://scripts/world/area_title_trigger.gd"))
	a.position = Vector2((cx(c0) + cx(c1 + 1)) / 2.0, fy(floor_row) - 64.0)
	own(a, room)
	a.set("title", title)
	a.set("subtitle", subtitle)
	for key: String in arrival:
		a.set(key, arrival[key])
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(cx(c1 + 1) - cx(c0), 128.0)
	shape.shape = rect
	own(shape, a)
