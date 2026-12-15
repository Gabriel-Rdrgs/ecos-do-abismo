@tool
extends Node2D
class_name RuinTerrainArt

## Arte do cenário das Ruínas. Fica como FILHO de um TileMapLayer que usa
## assets/tilesets/ruinas_tileset.tres e desenha a pedra por cima das células pintadas:
##   - tile (0,0) "sólido": peças "dual grid" (abaixo);
##   - tile (1,0) "plataforma": laje atravessável (pontas e meio).
## Você só pinta "sólido" ou "plataforma" no TileMapLayer; as junções saem sozinhas.
##
## Dual grid: cada peça de arte fica CENTRADA no canto entre 4 tiles e é escolhida pelos 4
## (quais são pedra): 16 combinações. Cada peça foi pintada inteira pela IA sobre um molde, então
## degraus, quinas de dentro e de fora e lajes finas já vêm desenhados (tools/art/terrain_templates.py,
## build_tileset_v2() em tools/art/process_art.py, lista das peças em RuinDualPieces).
## Para variar, cada canto escolhe uma variação pela posição (sempre a mesma no mesmo lugar),
## preferindo uma que tinha o mesmo vizinho de cima na pintura (as fiadas de pedra se alinham).
## Por cima vai a sombra (nó "Shade", assets/shaders/terrain_shade.gdshader): o fundo dos blocos
## grandes escurece, como silhueta. Roda no editor também (@tool).

const SOLID := Vector2i(0, 0)
const PLATFORM := Vector2i(1, 0)
const TILE: int = 32
const HALF: int = 16

const DUAL_TEX: Texture2D = preload("res://assets/tilesets/ruinas/ruinas_dual.png")
const SLAB_LEFT_TEX: Texture2D = preload("res://assets/tilesets/ruinas/ruinas_laje_esq.png")
const SLAB_MIDDLE_TEX: Array[Texture2D] = [
	preload("res://assets/tilesets/ruinas/ruinas_laje_meio1.png"),
	preload("res://assets/tilesets/ruinas/ruinas_laje_meio2.png"),
]
const SLAB_RIGHT_TEX: Texture2D = preload("res://assets/tilesets/ruinas/ruinas_laje_dir.png")
## Beiral: viga presa na parede (ponta livre à direita na textura) e a fiada de tijolos da escora.
const LEDGE_BEAM_TEX: Texture2D = preload("res://assets/tilesets/ruinas/ruinas_beiral_viga.png")
const LEDGE_BRACE_TEX: Texture2D = preload("res://assets/tilesets/ruinas/ruinas_beiral_escora.png")
## Quanto a viga entra na parede (px) e até onde a escora vai embaixo dela.
const LEDGE_EMBED: float = 6.0
const LEDGE_BRACE_REACH: float = 60.0
const SHADE_SHADER: Shader = preload("res://assets/shaders/terrain_shade.gdshader")

## Combinação -> colunas do atlas; (combinação, combinação de cima) -> colunas.
static var _by_mask: Dictionary = {}
static var _by_pair: Dictionary = {}

var _layer: TileMapLayer
var _shade: Node2D
var _shade_rect: Rect2

func _ready() -> void:
	_layer = get_parent() as TileMapLayer
	if _layer == null:
		push_warning("[RuinTerrainArt] Precisa ser filho de um TileMapLayer.")
		return
	_index_pieces()
	if not Engine.is_editor_hint():
		_layer.self_modulate.a = 0.0 # no jogo só a arte aparece (a textura do TileSet é só para o editor)
	_shade = Node2D.new()
	_shade.name = "Shade"
	_shade.material = ShaderMaterial.new()
	(_shade.material as ShaderMaterial).shader = SHADE_SHADER
	_shade.draw.connect(_on_shade_draw)
	add_child(_shade) # sem dono: não vai para o .tscn, é recriado ao abrir a cena
	_layer.changed.connect(queue_redraw)
	queue_redraw()

## Redesenha a arte depois de mudar células por código (o sinal `changed` do TileMapLayer não
## avisa quando uma célula é apagada no jogo, ex.: a parede rachada quebrando).
static func refresh_for(layer: TileMapLayer) -> void:
	if layer == null:
		return
	for child: Node in layer.get_children():
		if child is RuinTerrainArt:
			(child as RuinTerrainArt).queue_redraw()

static func _index_pieces() -> void:
	if not _by_mask.is_empty():
		return
	for piece: Vector3i in RuinDualPieces.PIECES:
		(_by_mask.get_or_add(piece.x, []) as Array).append(piece.z)
		(_by_pair.get_or_add(Vector2i(piece.x, piece.y), []) as Array).append(piece.z)

func _draw() -> void:
	if _layer == null:
		return
	var corners: Dictionary = {}
	for cell: Vector2i in _layer.get_used_cells():
		if _is_solid(cell):
			for offset: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				corners[cell + offset] = true
	for corner: Vector2i in corners:
		_draw_corner(corner)
	var ledge_cells: Dictionary = {}
	for cell: Vector2i in _layer.get_used_cells():
		if _is_platform(cell) and not _is_platform(cell + Vector2i.LEFT):
			_draw_run(cell, ledge_cells)
	for cell: Vector2i in _layer.get_used_cells():
		if _is_platform(cell) and not ledge_cells.has(cell):
			_draw_platform(cell)
	_update_shade()

func _is_solid(cell: Vector2i) -> bool:
	return _layer.get_cell_atlas_coords(cell) == SOLID

func _is_platform(cell: Vector2i) -> bool:
	return _layer.get_cell_atlas_coords(cell) == PLATFORM

## Combinação do canto `corner` (o canto de cima à esquerda da célula de mesmo número).
func _mask(corner: Vector2i) -> int:
	var mask := 0
	if _is_solid(corner + Vector2i(-1, -1)): mask |= 8
	if _is_solid(corner + Vector2i(0, -1)): mask |= 4
	if _is_solid(corner + Vector2i(-1, 0)): mask |= 2
	if _is_solid(corner): mask |= 1
	return mask

func _draw_corner(corner: Vector2i) -> void:
	var mask := _mask(corner)
	if mask == 0:
		return
	var options: Array = _by_pair.get(Vector2i(mask, _mask(corner + Vector2i.UP)), [])
	if options.is_empty():
		options = _by_mask[mask]
	var column: int = options[_hash(corner) % options.size()]
	var size := float(RuinDualPieces.TEX_SIZE)
	draw_texture_rect_region(DUAL_TEX,
		Rect2(Vector2(corner * TILE) - Vector2(HALF, HALF), Vector2(TILE, TILE)),
		Rect2(column * size, mask * size, size, size))

## Número "aleatório" fixo para cada posição (a mesma sala sempre fica igual).
func _hash(at: Vector2i) -> int:
	return absi((at.x * 73856093) ^ (at.y * 19349663))

## Laje atravessável: pontas quebradas nas bordas livres; encostada numa parede, o meio
## (parece que entra na pedra).
func _draw_platform(cell: Vector2i) -> void:
	var rect := Rect2(Vector2(cell * TILE), Vector2(TILE, TILE))
	var left_free := not _is_platform(cell + Vector2i.LEFT) and not _is_solid(cell + Vector2i.LEFT)
	var right_free := not _is_platform(cell + Vector2i.RIGHT) and not _is_solid(cell + Vector2i.RIGHT)
	if left_free and right_free:
		# laje de 1 tile: metade de cada ponta
		var half := Vector2(HALF, TILE)
		var src := half * 2.0
		draw_texture_rect_region(SLAB_LEFT_TEX, Rect2(rect.position, half), Rect2(Vector2.ZERO, src))
		draw_texture_rect_region(SLAB_RIGHT_TEX, Rect2(rect.position + Vector2(HALF, 0), half), Rect2(Vector2(src.x, 0), src))
	elif left_free:
		draw_texture_rect(SLAB_LEFT_TEX, rect, false)
	elif right_free:
		draw_texture_rect(SLAB_RIGHT_TEX, rect, false)
	else:
		draw_texture_rect(SLAB_MIDDLE_TEX[_hash(cell) % SLAB_MIDDLE_TEX.size()], rect, false)

## Uma fileira de plataforma que começa em `start`. Presa numa parede só de um lado vira beiral
## (viga que sai da pedra + escora inclinada); as outras células ficam com a laje comum.
func _draw_run(start: Vector2i, ledge_cells: Dictionary) -> void:
	var length := 1
	while _is_platform(start + Vector2i(length, 0)):
		length += 1
	var wall_left := _is_solid(start + Vector2i.LEFT)
	var wall_right := _is_solid(start + Vector2i(length, 0))
	if wall_left == wall_right:
		return # ponte entre duas paredes ou laje solta: desenho comum
	for i in length:
		ledge_cells[start + Vector2i(i, 0)] = true
	var top := float(start.y * TILE)
	var wall_x := float(start.x * TILE) if wall_left else float((start.x + length) * TILE)
	var dir := 1.0 if wall_left else -1.0
	# eixo local: parede em x = 0, viga crescendo para +x (espelhado quando a parede é à direita)
	draw_set_transform_matrix(Transform2D(Vector2(dir, 0), Vector2(0, 1), Vector2(wall_x, top)))
	var span := float(length * TILE)
	var beam_h := LEDGE_BEAM_TEX.get_height() * 0.5
	var below := Vector2i(start.x if wall_left else start.x + length - 1, start.y + 1)
	if not _is_solid(below) and not _is_platform(below):
		var reach := minf(LEDGE_BRACE_REACH, span * 0.6)
		var a := Vector2(-LEDGE_EMBED, beam_h + reach * 0.9) # pé da escora, dentro da parede
		var b := Vector2(reach, beam_h - 3.0)                # cabeça, embaixo da viga
		var thick := LEDGE_BRACE_TEX.get_height() * 0.5
		var along := a.distance_to(b)
		draw_set_transform_matrix(Transform2D(Vector2(dir, 0), Vector2(0, 1), Vector2(wall_x, top))
			* Transform2D((b - a).angle(), a))
		draw_texture_rect_region(LEDGE_BRACE_TEX, Rect2(0, -thick / 2.0, along, thick),
			Rect2(0, 0, minf(along * 2.0, LEDGE_BRACE_TEX.get_width()), LEDGE_BRACE_TEX.get_height()))
		draw_set_transform_matrix(Transform2D(Vector2(dir, 0), Vector2(0, 1), Vector2(wall_x, top)))
	# viga: a ponta livre (lado direito da textura) no fim; se for comprida, repete o meio
	var tex_w := float(LEDGE_BEAM_TEX.get_width())
	var total := span + LEDGE_EMBED
	var cap := minf(total, tex_w * 0.5)
	draw_texture_rect_region(LEDGE_BEAM_TEX, Rect2(total - cap - LEDGE_EMBED, -1, cap, beam_h),
		Rect2(tex_w - cap * 2.0, 0, cap * 2.0, LEDGE_BEAM_TEX.get_height()))
	var x := total - cap - LEDGE_EMBED
	while x > -LEDGE_EMBED + 0.5:
		var piece := minf(x + LEDGE_EMBED, tex_w * 0.35)
		draw_texture_rect_region(LEDGE_BEAM_TEX, Rect2(x - piece, -1, piece, beam_h),
			Rect2(tex_w * 0.1, 0, piece * 2.0, LEDGE_BEAM_TEX.get_height()))
		x -= piece
	draw_set_transform_matrix(Transform2D.IDENTITY)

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
