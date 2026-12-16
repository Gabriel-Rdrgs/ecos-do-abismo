extends SceneTree

## Gera as Áreas 0–9 das Ruínas Cinzentas (layout v2) a partir dos mapas em ASCII desta pasta.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tools/levels/build_ruinas_v2.gd
## ATENÇÃO: reescreve as cenas ruinas_00..09 do zero. Ajustes feitos à mão no editor se perdem;
## use isto só para o rascunho (ou mude o mapa .txt e gere de novo antes de ajustar no editor).
##
## Legenda dos mapas (1 caractere = 1 tile de 32 px; a 1ª linha diz a coluna e a linha do canto):
##   #  pedra (sólido)            -  plataforma atravessável (viga, laje)
##   B  parede rachada (sólido que quebra; vizinhos na mesma coluna viram uma parede só)
##   ^  espinhos (em cima do chão; vizinhos na mesma linha viram um trecho só)
##   =  laje pendurada por 2 correntes (fixa)   ~  laje de 1 corrente (vira e derruba); vizinhos na linha = uma laje
##   p  PlayerSpawn (em pé no chão de baixo)   o  Oco (em pé)       m  Mariposa (voando aqui)
##   a  Veio de Âmbar   r  Fragmento de Memória   k  Âncora de Eco   D  porta de um lado só (4 de altura)
## Portas, entradas, placas, decoração e câmera ficam no código abaixo, sala por sala.

const OUT := "res://scenes/world/ruinas/"
const MAPS := "res://tools/levels/ruinas_v2/"
const SOLID := Vector2i(0, 0)
const PLAT := Vector2i(1, 0)
const DECO := "res://assets/sprites/world/ruinas/"

var room: Node2D
var layer: TileMapLayer
## Objetos achados no mapa: letra -> lista de células (Vector2i).
var marks: Dictionary = {}
var slab_count: int = 0

func _initialize() -> void:
	_run.call_deferred()

## Topo da linha r (o TileMapLayer fica 11 px abaixo da origem, como nas outras salas).
func fy(r: float) -> float: return 11.0 + 32.0 * r
## Centro do player em pé com o chão no topo da linha r.
func py(r: float) -> float: return fy(r) - 28.0
func cx(c: float) -> float: return 32.0 * c
## Meio da coluna c.
func mx(c: int) -> float: return 32.0 * c + 16.0

func own(n: Node, parent: Node) -> Node:
	parent.add_child(n)
	n.owner = room
	return n

func node2d(node_name: String) -> Node2D:
	var n := Node2D.new()
	n.name = node_name
	return own(n, room)

func inst(path: String, parent: Node, node_name: String, pos: Vector2) -> Node:
	var n: Node = load(path).instantiate()
	n.name = node_name
	if n is Node2D:
		n.position = pos
	return own(n, parent)

## Névoa da sala (RuinParallax.fog_amount): frente (na altura do player e rasteira) e fundo.
## Voltam a 1 a cada begin(); a sala muda antes do finish().
var fog_front := 1.0
var fog_back := 1.0

func begin(node_name: String) -> void:
	fog_front = 1.0
	fog_back = 1.0
	room = Node2D.new()
	room.name = node_name
	room.set_script(load("res://scripts/world/room.gd"))
	# Fundo com parallax (céu, ruínas ao longe, névoa). Uma cena só para as 9 salas:
	# trocar a arte em `ruin_backdrop.tscn` muda o fundo de todas.
	inst("res://scenes/world/ruin_backdrop.tscn", room, "Backdrop", Vector2.ZERO)
	node2d("DecorBack")
	node2d("Colossi")
	layer = TileMapLayer.new()
	layer.name = "Terrain"
	layer.tile_set = load("res://assets/tilesets/ruinas_tileset.tres")
	layer.position = Vector2(0, 11)
	own(layer, room)
	var art := Node2D.new()
	art.name = "Art"
	art.set_script(load("res://scripts/world/ruin_terrain_art.gd"))
	own(art, layer)
	slab_count = 0
	for n in ["Slabs", "Decor", "Hints", "Items", "Entries", "Exits"]:
		node2d(n)
	var enemies := node2d("Enemies")
	enemies.set_script(load("res://scripts/world/enemy_respawner.gd"))

## Lê o mapa ASCII: pinta o Terrain e guarda as letras de objeto em `marks`.
func load_map(file: String) -> void:
	marks.clear()
	var lines := FileAccess.get_file_as_string(MAPS + file).split("\n", false)
	var header := lines[0].split(" ", false) # "# coluna C linha R"
	var c0 := int(header[2])
	var r0 := int(header[4])
	for i in range(1, lines.size()):
		var line := lines[i]
		for j in line.length():
			var cell := Vector2i(c0 + j, r0 + i - 1)
			var ch := line[j]
			match ch:
				"#", "B":
					layer.set_cell(cell, 0, SOLID)
				"-":
					layer.set_cell(cell, 0, PLAT)
			if ch != "#" and ch != "-" and ch != ".":
				if not marks.has(ch):
					marks[ch] = []
				marks[ch].append(cell)

func cells_of(ch: String) -> Array:
	return marks.get(ch, [])

## Coloca os objetos marcados no mapa.
func place_marks() -> void:
	var enemies := room.get_node("Enemies")
	var items := room.get_node("Items")
	for i in cells_of("o").size():
		var c: Vector2i = cells_of("o")[i]
		inst("res://scenes/enemy/enemy_basic.tscn", enemies, "Oco%d" % (i + 1), Vector2(mx(c.x), fy(c.y + 1) - 26))
	for i in cells_of("m").size():
		var c: Vector2i = cells_of("m")[i]
		inst("res://scenes/enemy/enemy_moth.tscn", enemies, "Mariposa%d" % (i + 1), Vector2(mx(c.x), fy(c.y) + 16))
	for i in cells_of("a").size():
		var c: Vector2i = cells_of("a")[i]
		inst("res://scenes/world/amber_vein.tscn", items, "VeioDeAmbar%d" % (i + 1), Vector2(mx(c.x), fy(c.y + 1) - 20))
	for i in cells_of("r").size():
		var c: Vector2i = cells_of("r")[i]
		inst("res://scenes/world/memory_pickup.tscn", items, "FragmentoDeMemoria%d" % (i + 1), Vector2(mx(c.x), fy(c.y + 1) - 23))
	for c: Vector2i in cells_of("k"):
		inst("res://scenes/world/checkpoint.tscn", room, "Checkpoint", Vector2(mx(c.x), fy(c.y + 1)))
	for i in cells_of("D").size():
		var c: Vector2i = cells_of("D")[i]
		var door: Node = inst("res://scenes/world/one_way_door.tscn", room, "PortaTrancada%d" % (i + 1), Vector2(mx(c.x), fy(c.y + 1) - 64))
		door.set("open_side", -1) # abre só por trás (pela esquerda): o atalho vem de lá
	_place_walls()
	_place_spikes()
	_place_slabs("=", 2)
	_place_slabs("~", 1)

## Cada coluna de "B" seguidos vira uma parede rachada.
func _place_walls() -> void:
	var cells := cells_of("B")
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
	var n := 0
	var i := 0
	while i < cells.size():
		var start: Vector2i = cells[i]
		var height := 1
		while i + height < cells.size() and cells[i + height] == start + Vector2i(0, height):
			height += 1
		n += 1
		var wall: Node = inst("res://scenes/world/breakable_wall.tscn", room, "ParedeRachada%d" % n, Vector2.ZERO)
		wall.set("terrain", layer)
		wall.set("cells", Rect2i(start.x, start.y, 1, height))
		i += height

## Cada linha de "^" seguidos vira um trecho de espinhos (em cima do chão de baixo).
func _place_spikes() -> void:
	var cells := cells_of("^")
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	var n := 0
	var i := 0
	while i < cells.size():
		var start: Vector2i = cells[i]
		var width := 1
		while i + width < cells.size() and cells[i + width] == start + Vector2i(width, 0):
			width += 1
		n += 1
		var spikes: Node = inst("res://scenes/world/spikes.tscn", room, "Espinhos%d" % n, Vector2(cx(start.x), fy(start.y + 1)))
		spikes.set("width_tiles", width)
		i += width

## Cada linha de "=" (duas correntes, fixa) ou "~" (uma corrente, gira) seguidos vira uma laje pendurada.
func _place_slabs(ch: String, chains: int) -> void:
	var cells := cells_of(ch)
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	var i := 0
	while i < cells.size():
		var start: Vector2i = cells[i]
		var width := 1
		while i + width < cells.size() and cells[i + width] == start + Vector2i(width, 0):
			width += 1
		slab_count += 1
		var slab: Node = inst("res://scenes/world/hanging_slab.tscn", room.get_node("Slabs"), "Laje%d" % slab_count,
			Vector2(cx(start.x) + 16.0 * width, fy(start.y)))
		slab.set("chain_count", chains)
		slab.set("width_tiles", width)
		i += width

func spawn_point() -> Vector2:
	var c: Vector2i = cells_of("p")[0]
	return Vector2(mx(c.x), py(c.y + 1))

func entry(id: String, pos: Vector2, facing: int, walk_in_time := 0.7) -> void:
	var e := Marker2D.new()
	e.name = id.to_pascal_case()
	e.set_script(load("res://scripts/world/room_entry.gd"))
	e.position = pos
	own(e, room.get_node("Entries"))
	e.set("entry_id", StringName(id))
	e.set("facing", facing)
	e.set("walk_in_time", walk_in_time)

func exit_to(node_name: String, pos: Vector2, scene: String, target_entry: String) -> Node:
	var x := inst("res://scenes/world/room_exit.tscn", room.get_node("Exits"), node_name, pos)
	x.set("target_scene", OUT + scene)
	x.set("target_entry", StringName(target_entry))
	return x

## Porta à esquerda com o chão na linha f (o mapa já tem a abertura e o corredor).
func door_left(f: int, scene: String, target_entry := "porta_dir") -> void:
	exit_to("ParaEsquerda", Vector2(-44, fy(f) - 64), scene, target_entry)
	entry("porta_esq", Vector2(-78, py(f)), 1)

## Porta à direita da sala de largura w (colunas 0..w-1), chão na linha f.
func door_right(w: int, f: int, scene: String, target_entry := "porta_esq") -> void:
	exit_to("ParaDireita", Vector2(cx(w) + 44, fy(f) - 64), scene, target_entry)
	entry("porta_dir", Vector2(cx(w) + 78, py(f)), -1)

## Saída no fundo de um buraco (colunas c0..c1, na altura da linha r): o player cai por ela.
## Montada aqui (não instanciada) para a forma larga e baixa ficar salva na cena.
func drop_exit(c0: int, c1: int, r: int, scene: String, target_entry: String) -> void:
	var x := Area2D.new()
	x.name = "Queda"
	x.set_script(load("res://scripts/world/room_exit.gd"))
	x.position = Vector2((cx(c0) + cx(c1 + 1)) / 2.0, fy(r))
	x.collision_layer = 0
	x.collision_mask = 1
	x.monitorable = false
	own(x, room.get_node("Exits"))
	x.set("target_scene", OUT + scene)
	x.set("target_entry", StringName(target_entry))
	x.set("walk_out", false)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(cx(c1 + 1) - cx(c0), 24)
	shape.shape = rect
	shape.debug_color = Color(0.25, 0.85, 0.8, 0.35)
	own(shape, x)

## Placa de tutorial: `actions` são ações do InputMap (ex.: ["attack"]); a placa mostra a tecla
## no teclado e o botão no controle, e troca sozinha (TutorialHint + ActionPrompt).
func hint(c: int, floor_row: int, actions: Array, text: String) -> void:
	var hints := room.get_node("Hints")
	var h := inst("res://scenes/world/tutorial_hint.tscn", hints, "Dica%d" % hints.get_child_count(), Vector2(mx(c), fy(floor_row) - 84))
	var list: Array[StringName] = []
	for a: String in actions:
		list.append(StringName(a))
	h.set("actions", list)
	h.set("text", text)

## Decoração em pé no chão (y = topo do chão). back = atrás do cenário, menor e apagada na névoa.
## Lápide de runa azul com lore (LoreStone): "E  Ler" abre o texto de data/lore/<lore_id>.tres.
## Poucas por nível (decisão do dev, 15/12): nas Ruínas, 2 no caminho (sala 5 na entrada, sala 7) e 1 depois do chefe
## (sala 9). A runa azul quer dizer "dá para ler": não use a estela como decoração solta.
func lore_stone(lore_id: String, x: float, y: float) -> void:
	var lore: Node = inst("res://scenes/world/lore_stone.tscn", room.get_node("Decor"), "Lapide_" + lore_id, Vector2(x, y))
	lore.set("lore_id", lore_id)

## Quanto cada decoração afunda no chão (px do jogo, na escala da frente). Montes de pedra têm
## pedrinhas soltas embaixo: com o pé exatamente na linha do chão pareciam flutuar (dev, 15/12).
const DECO_SINK := {"deco_entulho.png": 6.0, "deco_coluna_caida.png": 4.0, "deco_cristais.png": 2.0}

func deco(file: String, x: float, y: float, back := false) -> void:
	var s := Sprite2D.new()
	var parent := room.get_node("DecorBack" if back else "Decor")
	s.name = file.get_basename().to_pascal_case() + str(parent.get_child_count())
	s.texture = load(DECO + file)
	s.offset = Vector2(0, -s.texture.get_height() / 2.0)
	var sink: float = DECO_SINK.get(file, 0.0) * (0.8 if back else 1.0)
	s.position = Vector2(x, y + 2 + sink)
	if back:
		s.scale = Vector2(0.4, 0.4)
		s.modulate = Color(0.78, 0.84, 0.88, 0.8)
	else:
		s.scale = Vector2(0.5, 0.5)
	own(s, parent)

## Colosso semienterrado (cena Colossus, 10 x 12 tiles; degraus à direita, costas lisas à esquerda) com o canto de cima à esquerda em (c0, top_row).
## Não entra no mapa ASCII: a colisão é da própria cena (deixe essas células vazias no mapa).
func colossus(c0: int, top_row: int, variant := "") -> void:
	var parent := room.get_node("Colossi")
	var col: Node = inst("res://scenes/world/colossus.tscn", parent, "Colosso%d" % (parent.get_child_count() + 1),
		Vector2(cx(c0), fy(top_row)))
	var art := "res://assets/sprites/world/ruinas/colosso_enterrado%s.png" % variant
	if not ResourceLoader.exists(art): # variação ainda não gerada: usa a arte principal
		art = "res://assets/sprites/world/ruinas/colosso_enterrado.png"
	if ResourceLoader.exists(art):
		col.set("art", load(art))

## Decoração pendurada (estandarte): o topo fica em `ceiling_y` (a face de baixo do teto).
func hang(file: String, x: float, ceiling_y: float) -> void:
	var s := Sprite2D.new()
	var parent := room.get_node("Decor")
	s.name = "Pendurado" + file.get_basename().to_pascal_case() + str(parent.get_child_count())
	s.texture = load(DECO + file)
	s.scale = Vector2(0.5, 0.5)
	s.offset = Vector2(0, s.texture.get_height() / 2.0)
	s.position = Vector2(x, ceiling_y - 2.0)
	own(s, parent)

## Coluna de sustentação (só visual, atrás do cenário) em pé no chão `floor_y`, até a face de baixo
## do piso de cima `top_y`: os andares largos ficam apoiados em vez de soltos no ar.
func pillar(x: float, floor_y: float, top_y: float) -> void:
	var parent := room.get_node("DecorBack")
	var col := Node2D.new()
	col.name = "Sustentacao%d" % parent.get_child_count()
	col.set_script(load("res://scripts/world/support_pillar.gd"))
	col.position = Vector2(x, floor_y + 2.0)
	col.modulate = Color(0.66, 0.7, 0.76)
	own(col, parent)
	col.set("height", floor_y + 2.0 - top_y)

## Corrente pendurada de y0 até y1 (emenda vários pedaços de deco_corrente).
func chain(x: float, y0: float, y1: float) -> void:
	var tex: Texture2D = load(DECO + "deco_corrente.png")
	var piece := tex.get_height() * 0.5
	var y := y0
	var parent := room.get_node("Decor")
	while y < y1 - 4.0:
		var s := Sprite2D.new()
		s.name = "Corrente%d" % parent.get_child_count()
		s.texture = tex
		s.centered = false
		s.offset = Vector2(-tex.get_width() / 2.0, 0)
		s.scale = Vector2(0.5, 0.5)
		s.position = Vector2(x, y)
		s.region_enabled = true
		s.region_rect = Rect2(0, 0, tex.get_width(), minf(tex.get_height(), (y1 - y) / 0.5))
		own(s, parent)
		y += piece

## Abismo (KillZone): tira vida e devolve ao último chão seguro; desenha névoa e brasas nos buracos.
## Retângulo de x0 a x1, do y `top` até 96 px abaixo.
func abyss(x0: float, x1: float, top: float) -> void:
	var k := Area2D.new()
	k.name = "KillZone"
	k.set_script(load("res://scripts/world/kill_zone.gd"))
	k.position = Vector2((x0 + x1) / 2.0, top + 48.0)
	k.collision_layer = 0
	k.collision_mask = 1 | 8 # corpo do player + HurtBox dos inimigos
	k.monitorable = false
	own(k, room)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(x1 - x0, 96.0)
	shape.shape = rect
	own(shape, k)

## Facho de luz (LightShaft, só visual) descendo de uma rachadura do teto: topo em (x, top_y), até floor_y.
func light_shaft(x: float, top_y: float, floor_y: float) -> void:
	var l := Node2D.new()
	l.name = "FachoDeLuz%d" % room.get_node("DecorBack").get_child_count()
	l.set_script(load("res://scripts/world/light_shaft.gd"))
	l.position = Vector2(x, top_y)
	own(l, room.get_node("DecorBack"))
	l.set("length", floor_y - top_y + 40.0)

## Área da visão (VisionTrigger) nas colunas c0..c1, do chão da linha floor_row até 4 tiles acima.
func vision_trigger(c0: int, c1: int, floor_row: int, cutscene: String) -> void:
	var v := Area2D.new()
	v.name = "Visao"
	v.set_script(load("res://scripts/world/vision_trigger.gd"))
	v.position = Vector2((cx(c0) + cx(c1 + 1)) / 2.0, fy(floor_row) - 64.0)
	v.collision_layer = 0
	v.collision_mask = 1
	v.monitorable = false
	own(v, room)
	v.set("cutscene", load(cutscene))
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(cx(c1 + 1) - cx(c0), 128.0)
	shape.shape = rect
	own(shape, v)

## Fim do level (DemoEnd): passagem à direita da sala de largura w, chão na linha f. O player sai
## andando por ela, a tela escurece e rolam os créditos.
func demo_end(w: int, f: int) -> void:
	var d := Area2D.new()
	d.name = "FimDaDemo"
	d.set_script(load("res://scripts/world/demo_end.gd"))
	d.position = Vector2(cx(w) + 44, fy(f) - 64)
	d.collision_layer = 0
	d.collision_mask = 1
	d.monitorable = false
	own(d, room.get_node("Exits"))
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(24, 128)
	shape.shape = rect
	shape.debug_color = Color(0.25, 0.85, 0.8, 0.35)
	own(shape, d)

## Memória com nome próprio (Olhar Faminto, Fôlego do Colosso...) em pé no chão da linha `floor_row`.
func memory(node_name: String, id: String, c: int, floor_row: int) -> void:
	var m := inst("res://scenes/world/memory_pickup.tscn", room.get_node("Items"), node_name, Vector2(mx(c), fy(floor_row) - 23))
	m.set("memory_id", id)

## Saída e entrada extras (além das portas esquerda/direita padrão), com nomes próprios.
func side_door(exit_name: String, entry_id: String, right: bool, w: int, f: int, scene: String, target_entry: String) -> void:
	if right:
		exit_to(exit_name, Vector2(cx(w) + 44, fy(f) - 64), scene, target_entry)
		entry(entry_id, Vector2(cx(w) + 78, py(f)), -1)
	else:
		exit_to(exit_name, Vector2(-44, fy(f) - 64), scene, target_entry)
		entry(entry_id, Vector2(-78, py(f)), 1)

## limit_right: borda direita da câmera (padrão: 1 tile depois da sala).
func finish(file: String, w: int, limit_top: float, limit_bottom: float, limit_right := -1.0) -> void:
	var spawn := spawn_point()
	var sp := Marker2D.new()
	sp.name = "PlayerSpawn"
	sp.position = spawn
	own(sp, room)
	inst("res://scenes/player/player.tscn", room, "Player", spawn)
	# Na frente do player: cinza e fagulhas de eco no ar, névoa rasteira.
	var fg: Node = inst("res://scenes/world/ruin_foreground.tscn", room, "Foreground", Vector2.ZERO)
	if not is_equal_approx(fog_front, 1.0):
		fg.set("fog_amount", fog_front)
	if not is_equal_approx(fog_back, 1.0):
		room.get_node("Backdrop").set("fog_amount", fog_back)
	inst("res://scenes/ui/hud.tscn", room, "HUD", Vector2.ZERO)
	var cam: Camera2D = inst("res://scenes/world/game_camera.tscn", room, "GameCamera", spawn)
	cam.limit_left = -32
	cam.limit_right = int(cx(w) + 32) if limit_right < 0.0 else int(limit_right)
	cam.limit_top = int(limit_top)
	cam.limit_bottom = int(limit_bottom)
	inst("res://scenes/ui/pause_menu.tscn", room, "PauseMenu", Vector2.ZERO)
	inst("res://scenes/ui/rest_menu.tscn", room, "RestMenu", Vector2.ZERO)
	var packed := PackedScene.new()
	packed.pack(room)
	print(file, " ", error_string(ResourceSaver.save(packed, OUT + file)))
	room.free()

func _run() -> void:
	# 0. Leito de Cinzas (1,5 tela): logo depois da intro, o Eco-Vagante se forma das cinzas aqui
	#    (Awakening: animação "wake" do player). À esquerda a fenda do Abismo, de onde as almas sobem
	#    (só para ver: a borda de 3 tiles não deixa cair); um facho de luz desce da rachadura do teto e
	#    chama para a direita. Chão plano até a porta: nada de pulo aqui (o pulo é ensinado na sala 1).
	begin("Ruinas00Leito")
	load_map("00_leito.txt")
	place_marks()
	door_right(40, 7, "ruinas_01_despertar.tscn")
	abyss(cx(0), cx(7), fy(10) + 24.0)
	var wake := Node2D.new()
	wake.name = "Despertar"
	wake.set_script(load("res://scripts/world/awakening.gd"))
	wake.position = spawn_point()
	own(wake, room)
	hint(17, 7, ["move_left", "move_right"], "Andar")
	light_shaft(cx(27.5), fy(-8), fy(7))
	deco("estatua_colosso.png", cx(31), fy(7), true)
	deco("deco_cristais.png", cx(10), fy(7))
	deco("deco_rosto_colosso.png", cx(23), fy(7))
	deco("deco_entulho.png", cx(35), fy(7))
	deco("deco_coluna_quebrada.png", cx(38), fy(7))
	chain(cx(15) + 16, fy(-2), fy(2))
	finish("ruinas_00_leito.tscn", 40, fy(-4.5), fy(10))

	# 1. Despertar (3 telas): primeiros passos depois do Leito, rampa de entulho, degrau alto, fosso com espinhos
	#    e, no fim, a queda sem volta para a Escadaria.
	begin("Ruinas01Despertar")
	load_map("01_despertar.txt")
	place_marks()
	drop_exit(61, 66, 11, "ruinas_02_escadaria.tscn", "queda")
	door_left(7, "ruinas_00_leito.tscn") # volta para o Leito de Cinzas (a dica "Andar" ficou lá)
	hint(10, 7, ["jump"], "Pular") # antes do primeiro degrau (col. 14): o primeiro pulo obrigatório
	deco("estatua_colosso.png", cx(22), fy(5), true)
	deco("estatua_colosso.png", cx(56), fy(4), true)
	deco("deco_entulho.png", cx(10), fy(7))
	deco("deco_coluna_quebrada.png", cx(20), fy(5))
	deco("deco_coluna_caida.png", cx(36), fy(2))
	deco("deco_rosto_colosso.png", cx(45), fy(4))
	deco("deco_cristais.png", cx(58), fy(4))
	finish("ruinas_01_despertar.tscn", 67, fy(-2.5), fy(11))

	# 2. Escadaria Partida (2 x 3 telas): desce em zigue-zague; 1º Oco sozinho no patamar largo,
	#    buracos levam ao andar de baixo (não matam), parede rachada com um Fragmento de Memória.
	#    Nada solto no ar: os andares largos ficam em colunas de sustentação (fundo) e a volta do fundo
	#    para o andar do meio é por beirais presos na parede.
	begin("Ruinas02Escadaria")
	load_map("02_escadaria.txt")
	place_marks()
	entry("queda", Vector2(mx(4) + 16, fy(-26)), 1, 0.0) # cai do Despertar pelo poço do teto
	door_right(48, 4, "ruinas_03_limiar.tscn")
	hint(11, -20, ["attack"], "Atacar")
	hint(22, -13, ["heavy_attack"], "Golpe pesado: lento e forte") # antes do 1º Oco (col. 34)
	# postura: depois do 1º Oco, onde o player cai do patamar (col. 42-44); o 2º Oco (col. 18) serve de treino
	hint(38, -4, ["heavy_attack"], "Inimigo dourado: golpe de misericórdia")
	# parry: no andar de baixo, antes do 3º Oco (col. 28): aparar também deixa o inimigo dourado
	hint(20, 3, ["parry"], "Aparar: no instante do golpe")
	pillar(cx(12), fy(-4), fy(-18))   # sob a sacada A
	pillar(cx(19), fy(-4), fy(-11))   # sob o patamar B
	pillar(cx(38), fy(-4), fy(-11))
	pillar(cx(10), fy(4), fy(-2))     # sob o andar C
	pillar(cx(24), fy(4), fy(-2))
	deco("estatua_colosso.png", cx(30), fy(-13), true)
	deco("estatua_colosso.png", cx(16), fy(4), true)
	deco("deco_entulho.png", cx(8), fy(-20))
	deco("deco_coluna_caida.png", cx(28), fy(-13))
	hang("deco_estandarte.png", cx(40), fy(-24))
	deco("deco_cristais.png", cx(44), fy(-4))
	deco("deco_coluna_quebrada.png", cx(36), fy(4))
	finish("ruinas_02_escadaria.tscn", 48, fy(-25), fy(12))

	# 3. Âncora do Limiar (2 x 2 telas): a Âncora no santuário de baixo; logo depois, o fosso de espinhos
	#    largo demais para pular: ensina o golpe para baixo (pogo), perto da Âncora. Depois uma colunata
	#    partida (colunas em pé no chão), um beiral de parede e a laje de uma corrente sobem até a torre da
	#    saída. Teto baixo (abóbada) no meio; no alto à esquerda, a sacada da porta trancada (atalho de 7).
	begin("Ruinas03Limiar")
	load_map("03_limiar.txt")
	place_marks()
	door_left(6, "ruinas_02_escadaria.tscn")
	door_right(48, -6, "ruinas_04_salao.tscn")
	# A sacada do alto à esquerda, atrás da porta trancada (só abre do lado da sacada), fica guardada para o
	# backtracking futuro (decisão do dev, 15/12): o atalho que vinha da sala 7 foi fechado, porque chegava
	# a um lugar vazio. Quando houver o que encontrar ali (ex.: com o Dash), ligue de novo com side_door().
	hint(13, 6, ["move_down", "attack"], "No ar: golpe para baixo. Quica nos espinhos!")
	deco("estatua_colosso.png", cx(22), fy(6), true)
	hang("deco_estandarte.png", cx(14), fy(-7))
	hang("deco_estandarte.png", cx(24), fy(-7))
	deco("deco_coluna_caida.png", cx(2), fy(-6))
	deco("deco_cristais.png", cx(35), fy(6))
	finish("ruinas_03_limiar.tscn", 48, fy(-10.5), fy(12))

	# 4. Salão dos Colossos (4 x 2 telas): a rota de cima (lajes penduradas, cabeças de dois colossos) é o
	#    desafio e leva à saída alta (o Veio de Âmbar do nível fica perto do chefe, na sala 7). A rota de baixo é só
	#    caminho de volta: quem cai sobe no colosso que ficou para trás (degraus do lado direito; as costas
	#    são lisas) e retoma pela cabeça dele; antes do 1º colosso, escadaria até a entrada. A torre da saída
	#    é parede lisa. Embaixo: 6 Ocos, uma Mariposa, fosso de espinhos. Desvio alto: Fragmento de Memória.
	begin("Ruinas04Salao")
	load_map("04_salao.txt")
	place_marks()
	colossus(28, -6)
	colossus(55, -6, "_b")
	door_left(-6, "ruinas_03_limiar.tscn")
	door_right(96, -4, "ruinas_05_corredor.tscn")
	hint(86, -4, ["heal"], "Curar com âmbar")
	deco("estatua_colosso.png", cx(22), fy(6), true)
	deco("estatua_colosso.png", cx(52), fy(6), true)
	deco("deco_coluna_caida.png", cx(18), fy(6))
	deco("deco_cristais.png", cx(92), fy(-4))
	hang("deco_estandarte.png", cx(88), fy(-18))
	finish("ruinas_04_salao.tscn", 96, fy(-18), fy(12))

	# 5. Ponte das Correntes (4 telas): o grande abismo. Dois caminhos:
	#    - principal: a ponte partida em pilares que somem na névoa, com lajes penduradas nos vãos (fixas e que
	#      viram), duas Mariposas sobre o vazio e um Oco; do patamar da saída anda-se direto até a porta.
	#      Cair tira vida e devolve à ponte.
	#    - opcional (mais difícil): no 2º pilar, a laje que vira e a laje fixa sobem até um alçapão no teto; a
	#      galeria de cima tem um fosso de espinhos (pogo), uma Mariposa e a parede rachada que guarda o
	#      Fôlego do Colosso (a única relíquia do nível). A galeria termina num buraco que só desce, no patamar da saída.
	begin("Ruinas05Ponte")
	load_map("05_ponte.txt")
	place_marks()
	door_left(0, "ruinas_04_salao.tscn")
	door_right(96, -1, "ruinas_06_galeria.tscn")
	abyss(cx(10), cx(80), fy(8))
	hint(46, 0, ["cast_spell"], "Magia: acerta de longe")
	# aviso das chamas logo na entrada, antes do 1º buraco (decisão do dev, 15/12)
	lore_stone("estela_abismo", cx(7), fy(0))
	deco("estatua_colosso.png", cx(5), fy(0), true)
	deco("estatua_colosso.png", cx(91), fy(-1), true)
	deco("deco_coluna_quebrada.png", cx(39), fy(0))
	deco("deco_entulho.png", cx(18), fy(0))
	deco("deco_cristais.png", cx(94), fy(-1))
	memory("FolegoDoColosso", "folego_do_colosso", 76, -9)
	deco("deco_cristais.png", cx(72), fy(-9))
	deco("deco_entulho.png", cx(45), fy(-9))
	hang("deco_estandarte.png", cx(10), fy(-8))
	hang("deco_estandarte.png", cx(66), fy(-8))
	finish("ruinas_05_corredor.tscn", 96, fy(-16), fy(9))

	# 6. Poço da Galeria (1,8 x 3,6 telas): sobe em quatro andares; cada um se atravessa (laje fixa sobre
	#    um buraco, fosso de espinhos, laje que vira com a Mariposa em cima) e se sobe por beirais na parede
	#    do outro lado. Cair leva só ao andar de baixo. No topo, a Estátua do Colosso Veloz (só decoração:
	#    o Dash passou para depois do chefe, na sala 9 — decisão do dev, 15/12: a luta sem dash é melhor).
	#    Segredo: na parede direita do andar 2, a parede rachada esconde o nicho da Lança Cristalina
	#    (a câmera vai até a coluna 49 para mostrar o nicho dentro da parede).
	begin("Ruinas06Poco")
	load_map("06_poco.txt")
	place_marks()
	door_left(6, "ruinas_05_corredor.tscn")
	door_right(44, -30, "ruinas_07_ancora_colosso.tscn")
	memory("LancaCristalina", "lanca_cristalina", 47, -12)
	for x: float in [cx(8), cx(30)]:
		pillar(x, fy(6), fy(-1))     # sob o andar 1
		pillar(x + 64.0, fy(-12), fy(-19))  # sob o andar 3
	pillar(cx(12), fy(-3), fy(-10))  # sob o andar 2
	pillar(cx(32), fy(-21), fy(-28)) # sob o andar 4
	deco("estatua_colosso.png", cx(14), fy(6), true)
	deco("estatua_colosso.png", cx(34), fy(-30))
	deco("deco_coluna_caida.png", cx(12), fy(-21))
	deco("deco_entulho.png", cx(26), fy(-3))
	deco("deco_cristais.png", cx(9), fy(-12))
	hang("deco_estandarte.png", cx(20), fy(-36))
	hang("deco_estandarte.png", cx(40), fy(-36))
	finish("ruinas_06_galeria.tscn", 44, fy(-37), fy(9), cx(49)) # a câmera mostra o nicho dentro da parede

	# 7. Âncora do Colosso (2,7 x 2 telas): a segunda Âncora e três fossos de espinhos no nível do chão, largos
	#    demais para pular: passam com o golpe para baixo (pogo), cada um mais difícil — reto (revisão da sala 3),
	#    subindo 2 tiles até o bloco alto, e saindo de uma laje que vira. Sem Dash (ele vem depois do chefe).
	#    O único Veio de Âmbar do nível fica logo depois do 1º vão (volta fácil à Âncora para queimá-lo).
	#    (O nicho no teto, que guardava o Fôlego do Colosso, foi fechado: o Fôlego está na sala 5.)
	#    (O poço do último patamar e a passagem para a sala 3 foram fechados: reservados ao backtracking futuro.)
	begin("Ruinas07AncoraColosso")
	load_map("07_colosso.txt")
	place_marks()
	door_left(0, "ruinas_06_galeria.tscn")
	door_right(64, -1, "ruinas_08_arena.tscn")
	(room.get_node("Items/VeioDeAmbar1") as Node).name = "VeioDeAmbar"
	deco("estatua_colosso.png", cx(24), fy(0), true)
	deco("estatua_colosso.png", cx(40), fy(-2), true)
	lore_stone("estela_vagantes", cx(23), fy(0))
	deco("deco_cristais.png", cx(57), fy(-1))
	deco("deco_coluna_quebrada.png", cx(42), fy(-2))
	hang("deco_estandarte.png", cx(30), fy(-12))
	hang("deco_estandarte.png", cx(58), fy(-12))
	finish("ruinas_07_ancora_colosso.tscn", 64, fy(-12.5), fy(9))

	# 8. Arena do Guardião: chão largo, duas lajes fixas para fugir da investida. A porta da direita
	#    é um pilar que só some quando o chefe (Guardião das Sombras, scenes/enemy/boss_guardiao.tscn) morre.
	begin("Ruinas08Arena")
	fog_front = 0.4 # menos névoa: a luta precisa ser legível (pedido do dev)
	fog_back = 0.7
	load_map("08_arena.txt")
	place_marks()
	door_left(4, "ruinas_07_ancora_colosso.tscn")
	door_right(40, 4, "ruinas_09_visao.tscn")
	var boss: Node2D = inst("res://scenes/enemy/boss_guardiao.tscn", room, "Guardiao", Vector2(mx(26), fy(4) - 1))
	boss.set("start_facing", -1) # olhando para a entrada
	var gate: Node = inst("res://scenes/world/boss_gate.tscn", room, "BossGate", Vector2(cx(40) + 16, fy(4) - 64))
	gate.set("boss", boss)
	deco("estatua_colosso.png", cx(6), fy(4), true)
	deco("estatua_colosso.png", cx(34), fy(4), true)
	hang("deco_estandarte.png", cx(4), fy(-10))
	hang("deco_estandarte.png", cx(20), fy(-10))
	hang("deco_estandarte.png", cx(36), fy(-10))
	finish("ruinas_08_arena.tscn", 40, fy(-10.5), fy(9))

	# 9. Câmara da Visão: a Estátua do Colosso Veloz dá o Dash no pedestal (recompensa do chefe);
	#    logo na entrada, a visão (VisionTrigger: a memória do Colosso, fim da fatia).
	#    A Lança Cristalina foi para o nicho secreto da sala 6.
	#    Saída à direita (DemoEnd): fim do level 1 → "Fim da demonstração" e créditos → título.
	begin("Ruinas09Visao")
	load_map("09_visao.txt")
	place_marks()
	door_left(4, "ruinas_08_arena.tscn")
	inst("res://scenes/world/ability_pickup.tscn", room.get_node("Items"), "DashColossoVeloz", Vector2(mx(15), fy(2) - 40))
	vision_trigger(6, 9, 4, "res://data/cutscenes/visao_ruinas.tres")
	demo_end(24, 4) # passagem à direita: fim do level 1 e créditos
	deco("estatua_colosso.png", cx(19), fy(4), true)
	lore_stone("estela_escolha", cx(5), fy(4))
	hang("deco_estandarte.png", cx(10), fy(-6))
	hang("deco_estandarte.png", cx(20), fy(-6))
	finish("ruinas_09_visao.tscn", 24, fy(-6.5), fy(9))
	quit()
