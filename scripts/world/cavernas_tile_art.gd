extends Node2D
class_name CavernasTileArt

## Arte das travas das Cavernas, por cima dos tiles sólidos:
##   "lisa"    parede lisa (só a Garra sobe): pedra polida clara com riscos de garra
##   "cristal" cristal grosso (só a Investida quebra): bloco teal translúcido com facetas
##   "gelo"    gelo (a saída para a Cidade Afundada, fechada): azul-branco, sem brilho teal
##   "espelho" cristal que reflete (teto do Salão dos Espelhos): ciano claro com brilho
## O gerador põe um nó destes por tipo, com as células. Fica na mesma posição do Terrain (y = 11).
## Quando a arte do tileset das Cavernas chegar, este nó some e o tileset desenha tudo.
## As paredes lisas ficam no grupo `parede_lisa` (a Garra do player pergunta `is_smooth(posição)`); servem
## também fora das Cavernas (o nicho da Garra no Salão das Ruínas).

@export var kind: String = "lisa"
@export var cells: Array[Vector2i] = []
## Parede lisa: folha com as 8 lajes da área, lado a lado (tools/levels/cavernas/processar_parede_lisa.py).
## Cada célula sorteia uma (sempre a mesma para a mesma célula). Vazio = desenho em código.
@export var smooth_sheet: Texture2D = preload("res://assets/tilesets/cavernas/cavernas_parede_lisa.png")
## Riscos de garra (só eles, fundo transparente; mesma ordem das lajes). Com eles, a parede lisa é o próprio
## terreno da sala com os riscos por cima, e as lajes não são desenhadas: assim ela é a mesma parede, arranhada.
@export var smooth_scratches: Texture2D = preload("res://assets/tilesets/cavernas/cavernas_parede_lisa_riscos.png")
## Força dos riscos (a cor multiplica o desenho deles).
@export var smooth_scratch_tint: Color = Color(1, 1, 1, 1)
## Brilho de pedra polida na face da parede lisa (a borda que dá para o ar): uma faixa clara que some para dentro.
@export var smooth_sheen: Color = Color(0.85, 0.95, 1.0, 0.16)
const SMOOTH_SHEEN_WIDTH := 10.0
## Para a parede lisa (lajes) casar com o terreno da sala: a cor multiplica as lajes (a arte vem clara demais) e
## `smooth_alpha` < 1 deixa a pedra de baixo aparecer um pouco. `smooth_outline` = o contorno escuro do bloco.
@export var smooth_tint: Color = Color(0.5, 0.54, 0.6) # rocha fria das Cavernas
@export_range(0.0, 1.0) var smooth_alpha: float = 1.0
@export var smooth_outline: bool = false
## Fração de cada lado da laje que não é desenhada (a moldura chanfrada da arte): sem ela as lajes viram uma
## superfície contínua em vez de uma grade de azulejos.
@export_range(0.0, 0.3) var smooth_inset: float = 0.12

## Arte das outras travas (processar_cenario.py): o cristal grosso é um bloco só, esticado no retângulo das
## células; gelo e espelho são faixas de 4 células, repetidas em cada linha. Vazio = desenho em código.
@export var crystal_art: Texture2D = preload("res://assets/sprites/world/cavernas/trava_cristal.png")
@export var ice_art: Texture2D = preload("res://assets/sprites/world/cavernas/trava_gelo.png")
## Gelo em bloco (8 x 6 células, o do K8): uma peça só, esticada no retângulo, como o cristal grosso. Grupos de
## gelo com uma linha só (chão) continuam com a faixa `ice_art`.
@export var ice_block_art: Texture2D = preload("res://assets/sprites/world/cavernas/trava_gelo_bloco.png")
@export var mirror_art: Texture2D = preload("res://assets/sprites/world/cavernas/trava_espelho.png")
const STRIP_CELLS := 4
const STRIP_INNER := 0.45 # fração de cima da faixa (a borda) que as linhas de dentro do bloco não usam

const T := 32.0
const CRYSTAL_GROUP: StringName = &"cristal_investida"

var _broken: bool = false

func _ready() -> void:
	z_index = 2
	if kind == "lisa":
		add_to_group(&"parede_lisa")
	elif kind == "cristal":
		add_to_group(CRYSTAL_GROUP)
	queue_redraw()

## Bordas da parede lisa (com arte): onde encosta na rocha, uma sombra que afunda a parede nela; onde dá para
## o ar, um contorno fino como o do terreno. Assim ela parece parte da parede, não uma faixa colada por cima.
const SMOOTH_SINK := 12.0
const SMOOTH_SINK_COLOR := Color(0.02, 0.025, 0.035, 0.55)
const SMOOTH_EDGE_COLOR := Color(0.05, 0.06, 0.07, 0.7)

## Faixa de brilho nos lados da célula que dão para o ar (fora do grupo e sem terreno).
func _draw_sheen(c: Vector2i, r: Rect2, group: Dictionary) -> void:
	var terrain := get_parent().get_node_or_null("Terrain") as TileMapLayer
	var clear := Color(smooth_sheen, 0.0)
	for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]:
		if group.has(c + d) or (terrain != null and terrain.get_cell_source_id(c + d) != -1):
			continue
		var x := r.position.x if d == Vector2i.LEFT else r.end.x
		var inward := -float(d.x) * SMOOTH_SHEEN_WIDTH
		draw_polygon(PackedVector2Array([Vector2(x, r.position.y), Vector2(x, r.end.y),
				Vector2(x + inward, r.end.y), Vector2(x + inward, r.position.y)]),
			PackedColorArray([smooth_sheen, smooth_sheen, clear, clear]))

func _draw_smooth_edges(c: Vector2i, r: Rect2, group: Dictionary) -> void:
	var terrain := get_parent().get_node_or_null("Terrain") as TileMapLayer
	for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if group.has(c + d):
			continue
		var rock := terrain != null and terrain.get_cell_source_id(c + d) != -1
		var a: Vector2 # os dois cantos do lado `d` da célula
		var b: Vector2
		match d:
			Vector2i.UP: a = r.position; b = Vector2(r.end.x, r.position.y)
			Vector2i.DOWN: a = Vector2(r.position.x, r.end.y); b = r.end
			Vector2i.LEFT: a = r.position; b = Vector2(r.position.x, r.end.y)
			_: a = Vector2(r.end.x, r.position.y); b = r.end
		if rock:
			var inward := -Vector2(d) * SMOOTH_SINK
			var clear := Color(SMOOTH_SINK_COLOR, 0.0)
			draw_polygon(PackedVector2Array([a, b, b + inward, a + inward]),
				PackedColorArray([SMOOTH_SINK_COLOR, SMOOTH_SINK_COLOR, clear, clear]))
		else:
			draw_line(a, b, SMOOTH_EDGE_COLOR, 1.5)

## A célula sob este ponto (coordenadas do mundo) é uma das paredes deste nó?
func is_smooth(world_pos: Vector2) -> bool:
	var local := to_local(world_pos)
	return cells.has(Vector2i(floori(local.x / T), floori(local.y / T)))

func is_crystal_broken() -> bool:
	return _broken

## Retângulo do cristal grosso em coordenadas globais (usado pela Investida).
func crystal_global_rect() -> Rect2:
	if cells.is_empty():
		return Rect2()
	var b := _bounds()
	return Rect2(to_global(b.position), b.size)

## Quebra o cristal grosso quando a Investida passa por ele (só `kind == "cristal"`).
func shatter(direction: int, player: Player) -> void:
	if _broken or kind != "cristal" or cells.is_empty():
		return
	var rect := crystal_global_rect()
	var center := rect.get_center()
	if player != null:
		GameManager.register_collected(self, player)
	_spawn_shards(rect, direction)
	apply_collected()
	AudioManager.play(&"crystal_break", center)
	GameFeel.hitstop(0.06)
	GameFeel.shake(6.0, 0.28)

## Apaga os tiles sólidos do cristal e esconde a arte (também ao carregar o save).
func apply_collected() -> void:
	if _broken or kind != "cristal":
		return
	_broken = true
	remove_from_group(CRYSTAL_GROUP)
	var terrain := get_parent().get_node_or_null("Terrain") as TileMapLayer
	if terrain != null:
		for c: Vector2i in cells:
			terrain.erase_cell(c)
		RuinTerrainArt.refresh_for(terrain)
	visible = false
	queue_redraw()

func _spawn_shards(rect: Rect2, direction: int) -> void:
	var p := CPUParticles2D.new()
	p.name = "CrystalShards"
	p.one_shot = true
	p.explosiveness = 0.92
	p.amount = 34
	p.lifetime = 0.65
	p.position = rect.get_center()
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = rect.size * 0.45
	p.direction = Vector2(float(direction), -0.35).normalized()
	p.spread = 38.0
	p.gravity = Vector2(0, 620)
	p.initial_velocity_min = 180.0
	p.initial_velocity_max = 380.0
	p.scale_amount_min = 3.0
	p.scale_amount_max = 7.0
	p.color = Color(0.42, 0.92, 0.88, 0.95)
	get_parent().add_child(p)
	p.emitting = true
	var timer := Timer.new()
	timer.one_shot = true
	timer.wait_time = p.lifetime + 0.2
	timer.timeout.connect(p.queue_free)
	p.add_child(timer)
	timer.start()

## O retângulo (em px) que cobre todas as células.
func _bounds() -> Rect2:
	var lo := cells[0]
	var hi := cells[0]
	for c in cells:
		lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
		hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
	return Rect2(Vector2(lo) * T, Vector2(hi - lo + Vector2i.ONE) * T)

func _strip_art() -> Texture2D:
	match kind:
		"gelo": return ice_art
		"espelho": return mirror_art
	return null

func _draw() -> void:
	if cells.is_empty():
		return
	if kind == "cristal" and crystal_art != null:
		draw_texture_rect(crystal_art, _bounds(), false)
		return
	if kind == "gelo" and ice_block_art != null and _bounds().size.y > T:
		draw_texture_rect(ice_block_art, _bounds(), false)
		return
	var strip := _strip_art()
	if strip != null:
		var cw := strip.get_width() / float(STRIP_CELLS)
		var sh := float(strip.get_height())
		var top := _bounds().position.y / T
		for c in cells:
			# a faixa inteira na linha de cima do bloco; nas de baixo, só o miolo da faixa (sem a borda clara de cima)
			var inner := c.y > top
			var col := posmod(c.x, STRIP_CELLS)
			var src := Rect2(col * cw, sh * STRIP_INNER, cw, sh * (1.0 - STRIP_INNER)) if inner else Rect2(col * cw, 0, cw, sh)
			var r := Rect2(c.x * T, c.y * T, T, T)
			# linhas de dentro alternam espelhadas na vertical: as emendas encontram a mesma cor (sem listras)
			if inner and int(c.y - top) % 2 == 0:
				draw_set_transform(Vector2(0, 2.0 * r.position.y + T), 0.0, Vector2(1, -1))
			draw_texture_rect_region(strip, r, src)
			draw_set_transform(Vector2.ZERO)
		return
	var group := {}
	for c in cells:
		group[c] = true
	for c in cells:
		var r := Rect2(c.x * T, c.y * T, T, T)
		match kind:
			"lisa" when smooth_scratches != null:
				var n := maxi(smooth_scratches.get_width() / smooth_scratches.get_height(), 1)
				var side := float(smooth_scratches.get_height())
				var pick := absi(c.x * 7 + c.y * 13) % n
				_draw_sheen(c, r, group)
				draw_texture_rect_region(smooth_scratches, r, Rect2(pick * side, 0, side, side), smooth_scratch_tint)
				continue
			"lisa" when smooth_sheet != null:
				var n := maxi(smooth_sheet.get_width() / smooth_sheet.get_height(), 1)
				var side := float(smooth_sheet.get_height())
				var pick := absi(c.x * 7 + c.y * 13) % n
				var tint := Color(smooth_tint, smooth_alpha)
				var cut := side * smooth_inset
				draw_texture_rect_region(smooth_sheet, r,
					Rect2(pick * side + cut, cut, side - 2.0 * cut, side - 2.0 * cut), tint)
			"lisa":
				draw_rect(r, Color(0.56, 0.6, 0.66))
				draw_rect(r.grow(-3), Color(0.66, 0.7, 0.76))
				var h := (c.x * 7 + c.y * 13) % 3
				for i in 3:
					var x := r.position.x + 7.0 + i * 8.0
					draw_line(Vector2(x, r.position.y + 4 + h * 3), Vector2(x + 3, r.position.y + 26), Color(0.42, 0.45, 0.5), 1.5)
			"cristal":
				draw_rect(r, Color(0.18, 0.62, 0.6, 0.85))
				draw_line(r.position, r.end, Color(0.7, 1.0, 0.95, 0.5), 1.5)
				draw_line(Vector2(r.end.x, r.position.y), Vector2(r.position.x + 10, r.end.y), Color(0.7, 1.0, 0.95, 0.35), 1.0)
			"gelo":
				draw_rect(r, Color(0.78, 0.88, 0.96))
				draw_line(r.position + Vector2(4, 22), r.position + Vector2(26, 6), Color(1, 1, 1, 0.8), 2.0)
			"espelho":
				draw_rect(r, Color(0.55, 0.85, 0.95))
				draw_rect(Rect2(r.position + Vector2(0, 24), Vector2(T, 8)), Color(0.85, 0.98, 1.0))
		if kind == "lisa" and smooth_sheet != null and not smooth_outline:
			_draw_smooth_edges(c, r, group)
			continue
		# contorno só nas bordas que dão para fora do grupo (o bloco parece uma peça só)
		var edge := Color(0.1, 0.12, 0.16, 0.9)
		if not group.has(c + Vector2i.UP): draw_line(r.position, Vector2(r.end.x, r.position.y), edge, 2.0)
		if not group.has(c + Vector2i.DOWN): draw_line(Vector2(r.position.x, r.end.y), r.end, edge, 2.0)
		if not group.has(c + Vector2i.LEFT): draw_line(r.position, Vector2(r.position.x, r.end.y), edge, 2.0)
		if not group.has(c + Vector2i.RIGHT): draw_line(Vector2(r.end.x, r.position.y), r.end, edge, 2.0)
