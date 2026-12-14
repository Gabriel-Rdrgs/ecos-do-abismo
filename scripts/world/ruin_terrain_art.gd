@tool
extends Node2D
class_name RuinTerrainArt

## Arte do cenário das Ruínas. Fica como FILHO de um TileMapLayer que usa
## assets/tilesets/ruinas_tileset.tres e desenha, por cima das células pintadas, a pedra:
##   - tile (0,0) "sólido": miolo, paredes, teto, chão e quinas, escolhidos pelos vizinhos;
##   - tile (1,0) "plataforma": plataforma atravessável (pontas e meio).
## Você só pinta "sólido" ou "plataforma" no TileMapLayer; as bordas e quinas saem sozinhas.
##
## Como funciona (em camadas, uma por cima da outra):
##   1. miolo em todas as células sólidas (textura contínua no mundo, sem emendas);
##   2. faixas de borda de 1 tile em cada face exposta: paredes, depois teto, depois chão
##      (o chão fica por cima). No canto de dentro a parede continua meio tile, sumindo;
##   3. quinas externas;
##   4. sombra (nó filho "Shade" com assets/shaders/terrain_shade.gdshader): cada pixel escurece
##      pela distância até o ar, então a face fica clara e o miolo some no escuro (silhueta),
##      sem emendas entre tiles.
## Roda no editor também (@tool). Texturas geradas por build_tileset() em tools/art/process_art.py
## (2 px de textura = 1 px no jogo).

const SOLID := Vector2i(0, 0)
const PLATFORM := Vector2i(1, 0)
const TILE: int = 32
const HALF: int = 16
## Pixels de textura por pixel do jogo.
const TEX: int = 2
## Em laje fina (ar em cima e embaixo) o chão só ocupa os SLAB_FLOOR px de cima.
const SLAB_FLOOR: int = 20
const SHADE_SHADER: Shader = preload("res://assets/shaders/terrain_shade.gdshader")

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

var _layer: TileMapLayer
var _shade: Node2D
var _shade_rect: Rect2

func _ready() -> void:
	_layer = get_parent() as TileMapLayer
	if _layer == null:
		push_warning("[RuinTerrainArt] Precisa ser filho de um TileMapLayer.")
		return
	_shade = Node2D.new()
	_shade.name = "Shade"
	_shade.material = ShaderMaterial.new()
	(_shade.material as ShaderMaterial).shader = SHADE_SHADER
	_shade.draw.connect(_on_shade_draw)
	add_child(_shade) # sem dono: não vai para o .tscn, é recriado ao abrir a cena
	_layer.changed.connect(queue_redraw)
	queue_redraw()

func _draw() -> void:
	if _layer == null:
		return
	var solids: Array[Vector2i] = []
	for cell: Vector2i in _layer.get_used_cells():
		if _layer.get_cell_atlas_coords(cell) == SOLID:
			solids.append(cell)
	for cell in solids:
		_draw_world(FILL_TEX, _cell_rect(cell), true, true)
	# bordas: paredes, teto e chão (nessa ordem: quem vem depois fica por cima)
	for cell in solids:
		_draw_walls(cell)
	for cell in solids:
		if not _is_solid(cell + Vector2i.DOWN):
			_draw_world(CEILING_TEX, _cell_rect(cell), true, false)
	for cell in solids:
		if not _is_solid(cell + Vector2i.UP):
			var rect := _cell_rect(cell)
			if not _is_solid(cell + Vector2i.DOWN):
				rect.size.y = SLAB_FLOOR # laje fina: o teto aparece embaixo
			_draw_world(FLOOR_TEX, rect, true, false)
	for cell in solids:
		_draw_corners(cell)
	_update_shade()
	for cell: Vector2i in _layer.get_used_cells():
		if _layer.get_cell_atlas_coords(cell) == PLATFORM:
			_draw_platform(cell)

func _is_solid(cell: Vector2i) -> bool:
	return _layer.get_cell_atlas_coords(cell) == SOLID

func _is_platform(cell: Vector2i) -> bool:
	return _layer.get_cell_atlas_coords(cell) == PLATFORM

func _cell_rect(cell: Vector2i) -> Rect2:
	return Rect2(Vector2(cell * TILE), Vector2(TILE, TILE))

## Máscara de 1 pixel por tile (vermelho = sólido) para o shader da sombra.
func _update_shade() -> void:
	var used := _layer.get_used_rect()
	if used.size == Vector2i.ZERO:
		return
	var image := Image.create(used.size.x, used.size.y, false, Image.FORMAT_R8)
	for cell: Vector2i in _layer.get_used_cells():
		if _is_solid(cell):
			image.set_pixelv(cell - used.position, Color.RED)
	var material := _shade.material as ShaderMaterial
	material.set_shader_parameter("mask", ImageTexture.create_from_image(image))
	material.set_shader_parameter("mask_origin", Vector2(used.position))
	material.set_shader_parameter("mask_size", Vector2(used.size))
	material.set_shader_parameter("tile", float(TILE))
	_shade_rect = Rect2(Vector2(used.position * TILE), Vector2(used.size * TILE))
	_shade.queue_redraw()

func _on_shade_draw() -> void:
	_shade.draw_rect(_shade_rect, Color.WHITE)

## Paredes da célula: faixa de 1 tile a partir da face. No canto de dentro (a parede
## encontra um chão ou teto do lado), a faixa continua meio tile para dentro do bloco vizinho,
## sumindo aos poucos: o chão "encosta" em tijolos, não num retângulo escuro.
func _draw_walls(cell: Vector2i) -> void:
	for side: int in [-1, 1]:
		var out := cell + Vector2i(side, 0)
		if _is_solid(out):
			continue
		var tex := WALL_LEFT_TEX if side < 0 else WALL_RIGHT_TEX
		var x := float(cell.x * TILE)
		var top := float(cell.y * TILE)
		_draw_wall_band(tex, Rect2(x, top, TILE, TILE), 0.0, 1.0, 1.0)
		for vertical: int in [-1, 1]:
			# canto de dentro: o vizinho (em cima/embaixo) é sólido e do lado de fora dele há chão/teto
			if _is_solid(cell + Vector2i(0, vertical)) and _is_solid(out + Vector2i(0, vertical)):
				var y := top + TILE if vertical > 0 else top - HALF
				# some aos poucos para dentro do bloco
				var fade_in := 1.0 if vertical > 0 else 0.0
				_draw_wall_band(tex, Rect2(x, y, TILE, HALF), 0.0, fade_in, 1.0 - fade_in)

## Um pedaço da faixa de parede com opacidade indo de `alpha_top` a `alpha_bottom`.
func _draw_wall_band(tex: Texture2D, dest: Rect2, src_x: float, alpha_top: float, alpha_bottom: float) -> void:
	var size := tex.get_size()
	var v0 := fposmod(dest.position.y * TEX, size.y) / size.y
	var v1 := v0 + dest.size.y * TEX / size.y
	var u0 := src_x / size.x
	var u1 := (src_x + dest.size.x * TEX) / size.x
	var top := Color(1, 1, 1, alpha_top)
	var bottom := Color(1, 1, 1, alpha_bottom)
	draw_polygon(
		PackedVector2Array([dest.position, dest.position + Vector2(dest.size.x, 0), dest.end, dest.position + Vector2(0, dest.size.y)]),
		PackedColorArray([top, top, bottom, bottom]),
		PackedVector2Array([Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)]),
		tex)

## Quinas externas (ar dos dois lados): peça própria por cima do chão/teto e da parede.
func _draw_corners(cell: Vector2i) -> void:
	var up := not _is_solid(cell + Vector2i.UP)
	var down := not _is_solid(cell + Vector2i.DOWN)
	var left := not _is_solid(cell + Vector2i.LEFT)
	var right := not _is_solid(cell + Vector2i.RIGHT)
	var corners: Array[int] = []
	if up and left: corners.append(0)
	if up and right: corners.append(1)
	if down and left: corners.append(2)
	if down and right: corners.append(3)
	for index in corners:
		# laje ou pilar fino: cada quina só ocupa a sua metade
		var part := Rect2(0, 0, TILE, TILE)
		if up and down:
			part = Rect2(0, 0 if index < 2 else HALF, TILE, HALF)
		if left and right:
			part = part.intersection(Rect2(0 if index % 2 == 0 else HALF, 0, HALF, TILE))
		var dest := Rect2(Vector2(cell * TILE) + part.position, part.size)
		var src := Rect2(Vector2(index * TILE, 0) + part.position, part.size)
		draw_texture_rect_region(CORNERS_TEX, dest, Rect2(src.position * TEX, src.size * TEX))

## Desenha `rect` tirando o pedaço da textura pela posição no mundo (repete a textura).
## Nos eixos sem repetição usa a textura a partir de `fixed`.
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
