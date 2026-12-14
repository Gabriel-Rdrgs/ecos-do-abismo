@tool
extends Node2D
class_name RuinTerrainArt

## Arte do cenário das Ruínas. Fica como FILHO de um TileMapLayer que usa
## assets/tilesets/ruinas_tileset.tres e desenha, por cima das células pintadas, a pedra:
##   - tile (0,0) "sólido": chão, parede, teto e miolo, escolhidos pelos vizinhos;
##   - tile (1,0) "plataforma": plataforma atravessável (pontas e meio).
## Você só pinta "sólido" ou "plataforma" no TileMapLayer; as bordas e quinas saem sozinhas.
##
## Como funciona: cada tile é desenhado em 4 quartos (16 × 16 px). Cada quarto olha os
## vizinhos do lado dele: sem vizinho em cima = chão, embaixo = teto, ao lado = parede,
## dois lados = quina. O pedaço da arte é tirado de tiras contínuas na posição do mundo,
## então pedras não "cortam" entre um tile e o vizinho. Roda no editor também (@tool).
## Texturas geradas por build_tileset() em tools/art/process_art.py (2 px de textura = 1 px no jogo).

const SOLID := Vector2i(0, 0)
const PLATFORM := Vector2i(1, 0)
const TILE: int = 32
const HALF: int = 16
## Pixels de textura por pixel do jogo.
const TEX: int = 2
## Perto da face o miolo não é desenhado: a borda pintada tem recortes (o ar aparece ali).
const FACE_MARGIN: int = 8

const FILL_TEX: Texture2D = preload("res://assets/tilesets/ruinas/ruinas_miolo.png")
const FLOOR_TEX: Texture2D = preload("res://assets/tilesets/ruinas/ruinas_chao.png")
const CEILING_TEX: Texture2D = preload("res://assets/tilesets/ruinas/ruinas_teto.png")
const WALL_LEFT_TEX: Texture2D = preload("res://assets/tilesets/ruinas/ruinas_parede_esq.png")
const WALL_RIGHT_TEX: Texture2D = preload("res://assets/tilesets/ruinas/ruinas_parede_dir.png")
## Quinas lado a lado: 0 sup. esq., 1 sup. dir., 2 inf. esq., 3 inf. dir.
const CORNERS_TEX: Texture2D = preload("res://assets/tilesets/ruinas/ruinas_quinas.png")
const PLATFORM_LEFT_TEX: Texture2D = preload("res://assets/tilesets/ruinas/ruinas_plataforma_esq.png")
const PLATFORM_MID_TEX: Texture2D = preload("res://assets/tilesets/ruinas/ruinas_plataforma_meio.png")
const PLATFORM_RIGHT_TEX: Texture2D = preload("res://assets/tilesets/ruinas/ruinas_plataforma_dir.png")

## Borda de cada quarto: -1 começo (cima/esquerda), 0 miolo, 1 fim (baixo/direita).
enum Edge { START = -1, NONE = 0, END = 1 }

var _layer: TileMapLayer

func _ready() -> void:
	_layer = get_parent() as TileMapLayer
	if _layer == null:
		push_warning("[RuinTerrainArt] Precisa ser filho de um TileMapLayer.")
		return
	_layer.changed.connect(queue_redraw)
	queue_redraw()

func _draw() -> void:
	if _layer == null:
		return
	for cell: Vector2i in _layer.get_used_cells():
		var atlas := _layer.get_cell_atlas_coords(cell)
		if atlas == SOLID:
			_draw_solid(cell)
		elif atlas == PLATFORM:
			_draw_platform(cell)

func _is_solid(cell: Vector2i) -> bool:
	return _layer.get_cell_atlas_coords(cell) == SOLID

func _is_platform(cell: Vector2i) -> bool:
	return _layer.get_cell_atlas_coords(cell) == PLATFORM

func _draw_solid(cell: Vector2i) -> void:
	var up := _is_solid(cell + Vector2i.UP)
	var down := _is_solid(cell + Vector2i.DOWN)
	var left := _is_solid(cell + Vector2i.LEFT)
	var right := _is_solid(cell + Vector2i.RIGHT)
	var origin := Vector2(cell * TILE)
	for qy: int in 2:
		for qx: int in 2:
			# o quarto de cima prefere a borda de cima; o de baixo, a de baixo
			var v := _edge(qy == 0, up, down)
			var h := _edge(qx == 0, left, right)
			var rect := Rect2(origin + Vector2(qx * HALF, qy * HALF), Vector2(HALF, HALF))
			_draw_fill(rect, origin, v, h)
			_draw_edge(rect, origin, v, h)

## Qual borda vale para um quarto. first: é o quarto de cima (ou da esquerda).
func _edge(first: bool, start_solid: bool, end_solid: bool) -> Edge:
	if first:
		return Edge.START if not start_solid else (Edge.END if not end_solid else Edge.NONE)
	return Edge.END if not end_solid else (Edge.START if not start_solid else Edge.NONE)

## Miolo escuro, alinhado com o mundo, sem chegar perto da face.
func _draw_fill(rect: Rect2, origin: Vector2, v: Edge, h: Edge) -> void:
	var r := rect
	if v == Edge.START:
		r = r.intersection(Rect2(origin + Vector2(0, FACE_MARGIN), Vector2(TILE, TILE)))
	elif v == Edge.END:
		r = r.intersection(Rect2(origin, Vector2(TILE, TILE - FACE_MARGIN)))
	if h == Edge.START:
		r = r.intersection(Rect2(origin + Vector2(FACE_MARGIN, 0), Vector2(TILE, TILE)))
	elif h == Edge.END:
		r = r.intersection(Rect2(origin, Vector2(TILE - FACE_MARGIN, TILE)))
	if r.has_area():
		_draw_world(FILL_TEX, r, true, true)

func _draw_edge(rect: Rect2, origin: Vector2, v: Edge, h: Edge) -> void:
	var local := (rect.position - origin) * TEX # posição do quarto dentro do tile, na textura
	if v != Edge.NONE and h != Edge.NONE:
		var index := (0 if v == Edge.START else 2) + (0 if h == Edge.START else 1)
		draw_texture_rect_region(CORNERS_TEX, rect, Rect2(Vector2(index * TILE * TEX, 0) + local, rect.size * TEX))
	elif v == Edge.START:
		_draw_world(FLOOR_TEX, rect, true, false, local.y)
	elif v == Edge.END:
		_draw_world(CEILING_TEX, rect, true, false, local.y)
	elif h == Edge.START:
		_draw_world(WALL_LEFT_TEX, rect, false, true, local.x)
	elif h == Edge.END:
		_draw_world(WALL_RIGHT_TEX, rect, false, true, local.x)

## Desenha `rect` tirando o pedaço da textura pela posição no mundo (repete a textura).
## Nos eixos sem repetição usa `fixed` (posição dentro do tile).
func _draw_world(texture: Texture2D, rect: Rect2, repeat_x: bool, repeat_y: bool, fixed: float = 0.0) -> void:
	var size := texture.get_size()
	var src := Rect2(Vector2.ZERO, rect.size * TEX)
	src.position.x = fposmod(rect.position.x * TEX, size.x) if repeat_x else fixed
	src.position.y = fposmod(rect.position.y * TEX, size.y) if repeat_y else fixed
	draw_texture_rect_region(texture, rect, src)

func _draw_platform(cell: Vector2i) -> void:
	var rect := Rect2(Vector2(cell * TILE), Vector2(TILE, TILE))
	var has_left := _is_platform(cell + Vector2i.LEFT)
	var has_right := _is_platform(cell + Vector2i.RIGHT)
	if not has_left and not has_right:
		# plataforma de 1 tile: metade de cada ponta
		var half := Vector2(HALF, TILE)
		draw_texture_rect_region(PLATFORM_LEFT_TEX, Rect2(rect.position, half), Rect2(Vector2.ZERO, half * TEX))
		draw_texture_rect_region(PLATFORM_RIGHT_TEX, Rect2(rect.position + Vector2(HALF, 0), half), Rect2(Vector2(HALF * TEX, 0), half * TEX))
	elif not has_left:
		draw_texture_rect(PLATFORM_LEFT_TEX, rect, false)
	elif not has_right:
		draw_texture_rect(PLATFORM_RIGHT_TEX, rect, false)
	else:
		_draw_world(PLATFORM_MID_TEX, rect, true, false)
