extends SceneTree

## Base dos geradores de salas (Ruínas, Santuário...): lê os mapas ASCII, pinta o Terrain e monta a árvore
## padrão de uma sala (Backdrop, Terrain, Decor, Items, Entries, Exits, Enemies, Player, HUD, câmera, menus).
## Cada gerador herda daqui (`extends "res://tools/levels/level_builder.gd"`), define `out_dir` e `maps_dir`
## e escreve só o `_run()` com as salas dele.
##
## Legenda dos mapas (1 caractere = 1 tile de 32 px; a 1ª linha diz a coluna e a linha do canto):
##   #  pedra (sólido)            -  plataforma atravessável (viga, laje)
##   B  parede rachada (sólido que quebra; vizinhos na mesma coluna viram uma parede só)
##   ^  espinhos (em cima do chão; vizinhos na mesma linha viram um trecho só)
##   =  laje pendurada por 2 correntes (fixa)   ~  laje de 1 corrente (vira e derruba); vizinhos na linha = uma laje
##   p  PlayerSpawn (em pé no chão de baixo)   o  Oco (em pé)       m  Mariposa (voando aqui)
##   a  Veio de Âmbar   r  Fragmento de Memória   k  Âncora de Eco   D  porta de um lado só (4 de altura)

## Pasta onde as cenas são salvas e pasta dos mapas ASCII (cada gerador define as suas).
var out_dir := "res://scenes/world/ruinas/"
var maps_dir := "res://tools/levels/ruinas_v2/"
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

## Cada gerador escreve as salas dele aqui.
func _run() -> void:
	quit()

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
## Arte da área: skin do terreno e das lajes (RuinTerrainArt.SKINS) e as cenas de fundo e de frente.
var skin := "ruinas"
var backdrop_scene := "res://scenes/world/ruin_backdrop.tscn"
var foreground_scene := "res://scenes/world/ruin_foreground.tscn"
## Pasta da decoração da área. Arquivo que não existe nela vem das Ruínas (`DECO`): entulho, estátuas...
var deco_dir := DECO
## Grãos de poeira em cada facho de luz (LightShaft.dust); 0 = sem poeira (Ruínas).
var shaft_dust := 0

func begin(node_name: String) -> void:
	fog_front = 1.0
	fog_back = 1.0
	room = Node2D.new()
	room.name = node_name
	room.set_script(load("res://scripts/world/room.gd"))
	# Fundo com parallax (céu, camadas ao longe, névoa). Uma cena só por área:
	# trocar a arte em `backdrop_scene` muda o fundo de todas as salas dela.
	inst(backdrop_scene, room, "Backdrop", Vector2.ZERO)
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
	if skin != "ruinas":
		art.set("skin", skin)
	own(art, layer)
	slab_count = 0
	for n in ["Slabs", "Decor", "Hints", "Items", "Entries", "Exits"]:
		node2d(n)
	var enemies := node2d("Enemies")
	enemies.set_script(load("res://scripts/world/enemy_respawner.gd"))

## Lê o mapa ASCII: pinta o Terrain e guarda as letras de objeto em `marks`.
func load_map(file: String) -> void:
	marks.clear()
	var lines := FileAccess.get_file_as_string(maps_dir + file).split("\n", false)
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
	for i in cells_of("h").size():
		var c: Vector2i = cells_of("h")[i]
		inst("res://scenes/world/last_echo_pickup.tscn", items, "UltimoEco%d" % (i + 1), Vector2(mx(c.x), fy(c.y + 1) - 23))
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
		if skin != "ruinas":
			slab.set("skin", skin)
		i += width

func spawn_point() -> Vector2:
	var c: Vector2i = cells_of("p")[0]
	return Vector2(mx(c.x), py(c.y + 1))

func entry(id: String, pos: Vector2, facing: int, walk_in_time := 0.7, launch_speed := 0.0) -> void:
	var e := Marker2D.new()
	e.name = id.to_pascal_case()
	e.set_script(load("res://scripts/world/room_entry.gd"))
	e.position = pos
	own(e, room.get_node("Entries"))
	e.set("entry_id", StringName(id))
	e.set("facing", facing)
	e.set("walk_in_time", walk_in_time)
	if launch_speed > 0.0:
		e.set("launch_speed", launch_speed)

func exit_to(node_name: String, pos: Vector2, scene: String, target_entry: String) -> Node:
	var x := inst("res://scenes/world/room_exit.tscn", room.get_node("Exits"), node_name, pos)
	x.set("target_scene", scene_path(scene))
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
func drop_exit(c0: int, c1: int, r: int, scene: String, target_entry: String, node_name := "Queda") -> Area2D:
	var x := Area2D.new()
	x.name = node_name
	x.set_script(load("res://scripts/world/room_exit.gd"))
	x.position = Vector2((cx(c0) + cx(c1 + 1)) / 2.0, fy(r))
	x.collision_layer = 0
	x.collision_mask = 1
	x.monitorable = false
	own(x, room.get_node("Exits"))
	x.set("target_scene", scene_path(scene))
	x.set("target_entry", StringName(target_entry))
	x.set("walk_out", false)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(cx(c1 + 1) - cx(c0), 24)
	shape.shape = rect
	shape.debug_color = Color(0.25, 0.85, 0.8, 0.35)
	own(shape, x)
	return x

## Poço vertical entre duas salas (a de cima tem um buraco no chão, a de baixo um poço no teto, nas mesmas
## colunas c0..c1). Medidas: pulo inteiro ~3,4 tiles; o player tem 2 tiles de altura.
##
## Na sala de BAIXO: a saída para cima fica na linha `r` do poço (escolha r = linha do beiral de onde se pula
## - 5: a cabeça chega lá com folga). Ao passar, o player ganha um impulso para cima e some pelo poço.
## A entrada de quem cai da sala de cima fica 3 linhas abaixo (fora da saída), e ele cai com controle.
func shaft_up(c0: int, c1: int, r: int, scene: String, target_entry: String, entry_id: String, node_name := "Subida") -> void:
	var x := drop_exit(c0, c1, r, scene, target_entry, node_name)
	x.set("push_up", 420.0)
	entry(entry_id, Vector2((cx(c0) + cx(c1 + 1)) / 2.0, py(r + 3)), 1, 0.0)

## Na sala de CIMA: buraco no chão da linha `f` (colunas c0..c1). Quem cai passa pela saída 4 linhas abaixo
## do chão; quem sobe chega pela entrada `entry_id`, dentro do poço, encostado no lado `facing` (1 direita,
## -1 esquerda), saltando para fora e andando para esse lado até pousar na beirada.
func shaft_down(c0: int, c1: int, f: int, scene: String, target_entry: String, entry_id: String, facing: int, node_name := "Queda") -> void:
	drop_exit(c0, c1, f + 4, scene, target_entry, node_name)
	var c := c1 if facing > 0 else c0
	entry(entry_id, Vector2(mx(c), py(f + 2)), facing, 0.6, 560.0)

## Sopro do Eco (EchoDraft, só visual): coluna de fagulhas teal subindo pelas colunas c0..c1, de y0 (pé)
## até y1 (alto). Marca toda passagem por onde dá para SUBIR; quedas sem volta não têm.
func echo_draft(c0: int, c1: int, y0: float, y1: float) -> void:
	var d := Node2D.new()
	d.name = "SoproDoEco%d" % room.get_node("DecorBack").get_child_count()
	d.set_script(load("res://scripts/world/echo_draft.gd"))
	d.position = Vector2((cx(c0) + cx(c1 + 1)) / 2.0, y0)
	own(d, room.get_node("DecorBack"))
	d.set("width", cx(c1 + 1) - cx(c0))
	d.set("height", y0 - y1)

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
## (sala 9), mais 1 secreta atrás da parede falsa da sala 7 (dev, 21/12). A runa azul quer dizer "dá para ler": não use a estela como decoração solta.
func lore_stone(lore_id: String, x: float, y: float) -> void:
	var lore: Node = inst("res://scenes/world/lore_stone.tscn", room.get_node("Decor"), "Lapide_" + lore_id, Vector2(x, y))
	lore.set("lore_id", lore_id)

## Escuta (ListeningSpot): parado aqui por 2 s, ouve-se data/dialog/escuta_<id>.tres. Coluna e linha do chão.
## `sound`: "conversa" (ao longe) ou "medo" (cochicho de quem se esconde); ver prompts_escuta.md.
func listening(id: String, c: float, floor_row: int, needs_flag := "", sound := "conversa") -> void:
	var n := Area2D.new()
	n.name = "Escuta_" + id
	n.set_script(load("res://scripts/world/listening_spot.gd"))
	n.position = Vector2(cx(c) + 16.0, fy(floor_row))
	own(n, room.get_node("Decor"))
	n.set("dialog", load("res://data/dialog/escuta_%s.tres" % id))
	n.set("whisper", load("res://assets/audio/sfx/ia_escuta_%s.wav" % sound))
	n.set("needs_flag", needs_flag)

## Encontro cômico de Brás, o Invicto (vila, cavernas, pantano ou santuario).
func bras_encounter(mode: String, c: float, floor_row: int, hits: int = 1, face_left: bool = false) -> void:
	var n := Node2D.new()
	n.name = "BrasOInvicto"
	n.set_script(load("res://scripts/world/bras_encounter.gd"))
	n.position = Vector2(mx(c), fy(floor_row))
	own(n, room)
	n.set("mode", mode)
	n.set("hits_to_free", hits)
	n.set("face_left", face_left)

## Quanto cada decoração afunda no chão (px do jogo, na escala da frente). Montes de pedra têm
## pedrinhas soltas embaixo: com o pé exatamente na linha do chão pareciam flutuar (dev, 15/12).
const DECO_SINK := {"deco_entulho.png": 6.0, "deco_coluna_caida.png": 4.0, "deco_cristais.png": 2.0,
	"deco_sino_caido.png": 4.0, "deco_velas.png": 1.0, "deco_anel.png": 5.0, "deco_dedo.png": 6.0, "deco_marco.png": 5.0,
	"deco_migalhas.png": 5.0, "deco_ninho.png": 4.0, "deco_sandalias.png": 2.0}

## Textura de decoração: a da área (`deco_dir`) se existir, senão a das Ruínas.
func deco_texture(file: String) -> Texture2D:
	return load(deco_dir + file) if ResourceLoader.exists(deco_dir + file) else load(DECO + file)

const BREAKABLE_DECO: Dictionary = {
	"deco_cristais.png": { "material": "crystal", "eco": 2 },
	"deco_entulho.png": { "material": "stone", "eco": 1 },
	"cripta_vaso.png": { "material": "pottery", "eco": 2 },
	"lab_frascos.png": { "material": "glass", "eco": 1 },
	"cristal_pequeno.png": { "material": "crystal", "eco": 2 },
}

func deco(file: String, x: float, y: float, back := false) -> void:
	var s := Sprite2D.new()
	var parent := room.get_node("DecorBack" if back else "Decor")
	s.name = file.get_basename().to_pascal_case() + str(parent.get_child_count())
	s.texture = deco_texture(file)
	s.offset = Vector2(0, -s.texture.get_height() / 2.0)
	var sink: float = DECO_SINK.get(file, 0.0) * (0.8 if back else 1.0)
	s.position = Vector2(x, y + 2 + sink)
	if back:
		s.scale = Vector2(0.4, 0.4)
		s.modulate = Color(0.78, 0.84, 0.88, 0.8)
	else:
		s.scale = Vector2(0.5, 0.5)
	own(s, parent)
	if not back and BREAKABLE_DECO.has(file):
		var cfg: Dictionary = BREAKABLE_DECO[file]
		var bp := Node.new()
		bp.name = "Quebravel"
		bp.set_script(load("res://scripts/world/breakable_prop.gd"))
		bp.set("material_kind", cfg["material"])
		bp.set("eco_drop", cfg["eco"])
		own(bp, s)

## Depósito de Eco minerável (estilo Geo Rock de Hollow Knight): 3 golpes, dá Eco a cada golpe
## e fica salvo como coletado ao quebrar de vez.
func eco_deposit(node_name: String, x: float, floor_y: float, tex_file: String = "deco_cristais.png") -> void:
	var s := Sprite2D.new()
	var parent := room.get_node("Decor")
	s.name = node_name
	s.texture = deco_texture(tex_file)
	s.offset = Vector2(0, -s.texture.get_height() / 2.0)
	s.position = Vector2(x, floor_y + 2.0)
	s.scale = Vector2(0.58, 0.58)
	s.modulate = Color(0.82, 1.08, 1.18, 1.0)
	own(s, parent)
	var bp := Node.new()
	bp.name = "Deposito"
	bp.set_script(load("res://scripts/world/breakable_prop.gd"))
	bp.set("material_kind", "crystal")
	bp.set("hits_to_break", 3)
	bp.set("eco_per_hit", 4)
	bp.set("eco_drop", 6)
	bp.set("persistent_deposit", true)
	own(bp, s)

## Colosso semienterrado (cena Colossus, 10 x 12 tiles; degraus à direita, costas lisas à esquerda) com o canto de cima à esquerda em (c0, top_row).
## Não entra no mapa ASCII: a colisão é da própria cena (deixe essas células vazias no mapa).
func colossus(c0: int, top_row: int, variant := "", tint := Color.WHITE, mist := Color(0.76, 0.79, 0.84, 0.22)) -> Node:
	var parent := room.get_node("Colossi")
	var col: Node = inst("res://scenes/world/colossus.tscn", parent, "Colosso%d" % (parent.get_child_count() + 1),
		Vector2(cx(c0), fy(top_row)))
	var art := "res://assets/sprites/world/ruinas/colosso_enterrado%s.png" % variant
	if not ResourceLoader.exists(art): # variação ainda não gerada: usa a arte principal
		art = "res://assets/sprites/world/ruinas/colosso_enterrado.png"
	if ResourceLoader.exists(art):
		col.set("art", load(art))
	col.set("tint", tint)
	col.set("mist_color", mist)
	# Entulho integrado nas duas pontas da base: esconde a transição reta do recorte do sprite
	var floor_y := fy(top_row + 12)
	deco("deco_entulho.png", cx(c0 + 10) - 8.0, floor_y)
	var r_rubble := room.get_node("Decor").get_child(room.get_node("Decor").get_child_count() - 1) as CanvasItem
	if r_rubble != null:
		r_rubble.modulate = tint.lerp(Color.WHITE, 0.15)
		var r_bp := r_rubble.get_node_or_null("Quebravel")
		if r_bp != null:
			r_rubble.remove_child(r_bp)
			r_bp.free()
	deco("deco_entulho.png", cx(c0) + 12.0, floor_y)
	var l_rubble := room.get_node("Decor").get_child(room.get_node("Decor").get_child_count() - 1) as Sprite2D
	if l_rubble != null:
		l_rubble.flip_h = true
		l_rubble.scale = Vector2(0.42, 0.42)
		l_rubble.modulate = tint.lerp(Color.WHITE, 0.1)
		var l_bp := l_rubble.get_node_or_null("Quebravel")
		if l_bp != null:
			l_rubble.remove_child(l_bp)
			l_bp.free()
	return col

## Decoração pendurada (estandarte/lanterna): o topo fica em `ceiling_y` (a face de baixo do teto).
## Reage automaticamente à passagem do jogador e a golpes de espada (ReactiveProp).
func hang(file: String, x: float, ceiling_y: float) -> void:
	var s := Sprite2D.new()
	var parent := room.get_node("Decor")
	s.name = "Pendurado" + file.get_basename().to_pascal_case() + str(parent.get_child_count())
	s.texture = deco_texture(file)
	s.scale = Vector2(0.5, 0.5)
	s.offset = Vector2(0, s.texture.get_height() / 2.0)
	s.position = Vector2(x, ceiling_y - 2.0)
	own(s, parent)
	var rp := Node.new()
	rp.name = "Reativo"
	rp.set_script(load("res://scripts/world/reactive_prop.gd"))
	rp.set("kind", "banner")
	rp.set("sound", &"sineta" if file.contains("lanterna") else &"swing")
	own(rp, s)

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
	if shaft_dust > 0:
		l.set("dust", shaft_dust)

## Área da visão (VisionTrigger) nas colunas c0..c1, do chão da linha floor_row até 4 tiles acima.
## `destination`: sala que a visão marca no mapa.
func vision_trigger(c0: int, c1: int, floor_row: int, cutscene: String, destination: String = "") -> void:
	var v := Area2D.new()
	v.name = "Visao"
	v.set_script(load("res://scripts/world/vision_trigger.gd"))
	v.position = Vector2((cx(c0) + cx(c1 + 1)) / 2.0, fy(floor_row) - 64.0)
	v.collision_layer = 0
	v.collision_mask = 1
	v.monitorable = false
	own(v, room)
	v.set("cutscene", load(cutscene))
	if not destination.is_empty():
		v.set("destination_scene", destination)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(cx(c1 + 1) - cx(c0), 128.0)
	shape.shape = rect
	own(shape, v)

## Memória com nome próprio (Olhar Faminto, Fôlego do Colosso...) em pé no chão da linha `floor_row`.
func memory(node_name: String, id: String, c: int, floor_row: int) -> void:
	var m := inst("res://scenes/world/memory_pickup.tscn", room.get_node("Items"), node_name, Vector2(mx(c), fy(floor_row) - 23))
	m.set("memory_id", id)

## Folhas do Cálamo caídas (CalamoPaper): o rastro até ele, só enquanto ele está na área.
func calamo_paper(area: String, c: int, floor_row: int) -> void:
	var n := Node2D.new()
	n.name = "FolhasDoCalamo%d" % c
	n.set_script(load("res://scripts/npc/calamo_paper.gd"))
	n.position = Vector2(mx(c), fy(floor_row))
	own(n, room.get_node("Decor"))
	n.set("area", area)
	n.set("seed_value", c + floor_row)

## Pergaminho no chão (ScrollPickup): marca `flag` na história ao ser pego.
func scroll(node_name: String, flag: String, c: int, floor_row: int) -> Node:
	var s := inst("res://scenes/world/scroll_pickup.tscn", room.get_node("Items"), node_name, Vector2(mx(c), fy(floor_row) - 16))
	s.set("flag_id", flag)
	return s

## Marca de trilha da Lira (LiraMark): origem no chão `floor_y`, risco `height` px acima, flecha em graus.
func lira_mark(flag: String, x: float, floor_y: float, angle: float, height := 40.0, zone_width := 120.0) -> void:
	var m := inst("res://scenes/world/lira_mark.tscn", room.get_node("Decor"), "MarcaDaLira", Vector2(x, floor_y))
	m.set("zone_width", zone_width)
	m.set("flag_id", flag)
	m.set("arrow_angle", angle)
	m.set("mark_height", height)

## Saída e entrada extras (além das portas esquerda/direita padrão), com nomes próprios.
func side_door(exit_name: String, entry_id: String, right: bool, w: int, f: int, scene: String, target_entry: String) -> void:
	if right:
		exit_to(exit_name, Vector2(cx(w) + 44, fy(f) - 64), scene, target_entry)
		entry(entry_id, Vector2(cx(w) + 78, py(f)), -1)
	else:
		exit_to(exit_name, Vector2(-44, fy(f) - 64), scene, target_entry)
		entry(entry_id, Vector2(-78, py(f)), 1)

## limit_right: borda direita da câmera (padrão: 1 tile depois da sala).
## Para gerar só algumas salas (as outras ficam como estão), passe os arquivos na variável ONLY_ROOMS:
##     ONLY_ROOMS=ruinas_03_limiar.tscn,ruinas_07_ancora_colosso.tscn godot --headless --path . -s res://tools/levels/build_ruinas_v2.gd
func finish(file: String, w: int, limit_top: float, limit_bottom: float, limit_right := -1.0, limit_left := -32.0) -> void:
	var spawn := spawn_point()
	var sp := Marker2D.new()
	sp.name = "PlayerSpawn"
	sp.position = spawn
	own(sp, room)
	inst("res://scenes/player/player.tscn", room, "Player", spawn)
	# Na frente do player: cinza e fagulhas de eco no ar, névoa rasteira.
	var fg: Node = inst(foreground_scene, room, "Foreground", Vector2.ZERO)
	if not is_equal_approx(fog_front, 1.0):
		fg.set("fog_amount", fog_front)
	if not is_equal_approx(fog_back, 1.0):
		room.get_node("Backdrop").set("fog_amount", fog_back)
	inst("res://scenes/ui/hud.tscn", room, "HUD", Vector2.ZERO)
	var cam: Camera2D = inst("res://scenes/world/game_camera.tscn", room, "GameCamera", spawn)
	cam.limit_left = int(limit_left)
	cam.limit_right = int(cx(w) + 32) if limit_right < 0.0 else int(limit_right)
	cam.limit_top = int(limit_top)
	cam.limit_bottom = int(limit_bottom)
	inst("res://scenes/ui/pause_menu.tscn", room, "PauseMenu", Vector2.ZERO)
	inst("res://scenes/ui/rest_menu.tscn", room, "RestMenu", Vector2.ZERO)
	var only := OS.get_environment("ONLY_ROOMS")
	if not only.is_empty() and not file in only.split(",", false):
		print(file, " pulada (ONLY_ROOMS)")
		room.free()
		return
	_before_pack()
	var packed := PackedScene.new()
	packed.pack(room)
	print(file, " ", error_string(ResourceSaver.save(packed, out_dir + file)))
	room.free()

## Últimos nós da sala, depois do Player, da HUD e dos menus (cada gerador usa se precisar).
func _before_pack() -> void:
	pass

## Caminho da cena de destino: nome solto = sala desta área (`out_dir`); "res://..." = outra área.
func scene_path(scene: String) -> String:
	return scene if scene.begins_with("res://") else out_dir + scene

## Três Batidas (KnockingWall): cava `hidden` na pedra, fecha com a parede `door` (as duas em tiles, já sólidas no
## mapa) e põe o Vagante perdido lá dentro. side = lado da sala: -1 esquerda da parede, 1 direita.
func knocking_wall(id: String, door: Rect2i, hidden: Rect2i, side: int) -> void:
	for y in range(hidden.position.y, hidden.end.y):
		for x in range(hidden.position.x, hidden.end.x):
			layer.erase_cell(Vector2i(x, y))
	niche_back(hidden.position.x, hidden.position.y, hidden.size.x, hidden.size.y)
	var wall: Node = inst("res://scenes/world/breakable_wall.tscn", room, "ParedeDasBatidas", Vector2.ZERO)
	wall.set("terrain", layer)
	wall.set("cells", door)
	wall.set("secret_rect", hidden)
	var knock := Area2D.new()
	knock.name = "TresBatidas"
	knock.set_script(load("res://scripts/world/knocking_wall.gd"))
	knock.position = Vector2(mx(door.position.x), fy(door.end.y))
	knock.collision_layer = 0
	knock.collision_mask = 1
	knock.monitorable = false
	own(knock, room)
	knock.set("lost_id", id)
	knock.set("room_side", side)
	knock.set("wall_path", knock.get_path_to(wall))
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(72, 80)
	shape.shape = rect
	shape.position = Vector2(side * 50.0, -40.0)
	own(shape, knock)
	inst("res://scenes/world/world_prompt.tscn", knock, "Prompt", Vector2(side * 50.0, -92.0))

## Fundo de um nicho cavado numa parede com céu atrás (sem ele, a parede fica vazada): a mesma alvenaria da área,
## escurecida e sem colisão. Canto de cima à esquerda na célula (c, r), tamanho em tiles. Entra uma célula para
## dentro da pedra em volta, para não aparecer a borda do desenho.
func niche_back(c: int, r: int, w: int, h: int) -> void:
	var back := TileMapLayer.new()
	back.name = "FundoDoNicho"
	back.tile_set = layer.tile_set
	back.position = layer.position
	back.collision_enabled = false
	back.modulate = Color(0.3, 0.3, 0.34)
	own(back, room.get_node("DecorBack"))
	for y in range(r - 1, r + h + 1):
		for x in range(c - 1, c + w + 1):
			var inside := x >= c and x < c + w and y >= r and y < r + h
			if inside or layer.get_cell_source_id(Vector2i(x, y)) != -1:
				back.set_cell(Vector2i(x, y), 0, SOLID)
	var art := Node2D.new()
	art.name = "Art"
	art.set_script(load("res://scripts/world/ruin_terrain_art.gd"))
	if skin != "ruinas":
		art.set("skin", skin)
	art.material = layer.get_node("Art").material # nas Cavernas é o material que dá a cor da rocha
	own(art, back)

## Diz quem é o Último Eco da sala (letra `h` no mapa) e para que lado ele olha.
func last_echo(echo_id: String, facing: int) -> void:
	var echo := room.get_node("Items/UltimoEco1")
	echo.set("echo_id", echo_id)
	echo.set("facing", facing)

## Parede lisa (só a Garra sobe), feita para as Cavernas: os tiles continuam sólidos e um CavernasTileArt
## ("lisa", grupo `parede_lisa`) desenha as lajes de mármore com riscos de garra por cima. Coluna `c`, linhas r0..r1.
func smooth_wall(c: int, r0: int, r1: int, tint := Color(0.6, 0.6, 0.63)) -> void:
	var art := Node2D.new()
	art.name = "TravaLisa"
	art.set_script(load("res://scripts/world/cavernas_tile_art.gd"))
	art.position = Vector2(0, 11)
	own(art, room)
	art.set("kind", "lisa")
	art.set("smooth_sheet", load("res://assets/tilesets/ruinas/ruinas_parede_lisa.png")) # mármore do templo
	art.set("smooth_tint", tint) # o padrão combina com a alvenaria das Ruínas
	art.set("smooth_scratches", load("res://assets/tilesets/ruinas/ruinas_parede_lisa_riscos.png")) # só os riscos
	var list: Array[Vector2i] = []
	for r in range(r0, r1 + 1):
		list.append(Vector2i(c, r))
	art.set("cells", list)

## Nicho com uma Lasca de Eco (Marta, npcs_interativos.md 1.5): fundo escuro do vão `w` x `h` (já aberto no mapa .txt), a Lasca no
## chão dele e, com `smooth` = [coluna, linha de cima, linha de baixo], a parede lisa por onde se sobe. Nas Cavernas a lisa vem da letra L.
func echo_shard_niche(node_name: String, c: int, r: int, w: int, h: int, smooth: Array = [], tint := Color(0.6, 0.6, 0.63)) -> Node:
	niche_back(c, r, w, h)
	if not smooth.is_empty():
		smooth_wall(smooth[0], smooth[1], smooth[2], tint)
	return echo_shard(node_name, mx(c + w / 2), fy(r + h))

## Lasca de Eco (EchoShard) com a base em (x, floor_y). O nome do nó vai para o save: não mude depois de publicado.
func echo_shard(node_name: String, x: float, floor_y: float) -> Node:
	return inst("res://scenes/world/echo_shard.tscn", room.get_node("Items"), node_name, Vector2(x, floor_y - 22.0))
