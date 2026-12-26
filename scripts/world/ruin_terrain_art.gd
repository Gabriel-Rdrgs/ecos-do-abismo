@tool
extends Node2D
class_name RuinTerrainArt

## Arte do cenário (Ruínas, Santuário: ver `skin`). Fica como FILHO de um TileMapLayer que usa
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

## Quanto a viga entra na parede (px) e até onde a escora vai embaixo dela.
const LEDGE_EMBED: float = 6.0
const LEDGE_BRACE_REACH: float = 60.0
## Arte de cada área ("skin"): atlas das peças, lista das peças (script gerado), lajes e beiral.
## Beiral: viga presa na parede (ponta livre à direita na textura) e, embaixo, OU a fiada de tijolos
## da escora inclinada (Ruínas) OU um suporte desenhado inteiro, encostado na parede (Santuário).
const SKINS: Dictionary = {
	"ruinas": {
		"dir": "res://assets/tilesets/ruinas/ruinas_",
		"pieces": "res://scripts/world/ruin_dual_pieces.gd",
		"brace": "beiral_escora",
	},
	"santuario": {
		"dir": "res://assets/tilesets/santuario/santuario_",
		"pieces": "res://scripts/world/santuario_dual_pieces.gd",
		"bracket": "beiral_suporte",
	},
	"vila": { # Vila Cerrada (feat/vila): tools/levels/vila/process_vila_art.py
		"dir": "res://assets/tilesets/vila/vila_",
		"pieces": "res://scripts/world/vila_dual_pieces.gd",
		"bracket": "beiral_suporte",
	},
	"cavernas": { # Cavernas de Cristal (feat/cavernas): tools/levels/cavernas/processar_terreno.py
		"dir": "res://assets/tilesets/cavernas/cavernas_",
		"pieces": "res://scripts/world/cavernas_dual_pieces.gd",
		"bracket": "beiral_suporte",
	},
	"vale": { # Vale dos Colossos: tools/levels/vale/processar_arte.py
		"dir": "res://assets/tilesets/vale/vale_",
		"pieces": "res://scripts/world/vale_dual_pieces.gd",
		"strip": "tira",
		"bracket": "beiral_suporte",
	},
	"pantano": { # Pântano da Podridão (feat/pantano): tools/levels/pantano/processar_arte.py
		"dir": "res://assets/tilesets/pantano/pantano_",
		"pieces": "res://scripts/world/pantano_dual_pieces.gd",
		"bracket": "beiral_suporte",
	},
}

## Qual arte usar (chave de SKINS). As Ruínas são o padrão.
@export var skin: String = "ruinas":
	set(value):
		skin = value
		if is_inside_tree():
			_load_skin()
			queue_redraw()

## Células cobertas por uma pintura única (a mão, o pé e a correia do Vale): continuam sólidas, mas a arte e a sombra as
## tratam como ar, e o chão em volta ganha a borda dele.
@export var painted_rects: Array[Rect2i] = []

var _dual_tex: Texture2D
var _tex_size: float
## Tira contínua da área (opcional), usada na ordem da pintura para as rachaduras seguirem de uma peça para a outra em
## vez de virar um xadrez. 7 colunas que se emendam; linhas: chão, miolo 1, 2 e 3, pedra lisa do fundo, teto.
var _strip: Texture2D
const STRIP_COLS: int = 7
const STRIP_DEEP: int = 3
const STRIP_CEILING: int = 5
const STRIP_INSET: float = 4.0 ## px
var _slab_left: Texture2D
var _slab_middle: Array[Texture2D] = []
var _slab_right: Texture2D
var _ledge_beam: Texture2D
var _ledge_brace: Texture2D
var _ledge_bracket: Texture2D
const SHADE_SHADER: Shader = preload("res://assets/shaders/terrain_shade.gdshader")

## Por skin: combinação -> colunas do atlas; (combinação, combinação de cima) -> colunas.
static var _index: Dictionary = {}
var _by_mask: Dictionary = {}
var _by_pair: Dictionary = {}

## Vãos secretos ainda fechados (BreakableWall.secret_rect): a arte e a sombra os tratam como pedra maciça, para o
## desenho em volta não entregar o esconderijo.
var hidden_rects: Array[Rect2i] = []

var _layer: TileMapLayer
var _shade: Node2D
var _shade_rect: Rect2

func _ready() -> void:
	_layer = get_parent() as TileMapLayer
	if _layer == null:
		push_warning("[RuinTerrainArt] Precisa ser filho de um TileMapLayer.")
		return
	_load_skin()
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

func _load_skin() -> void:
	var data: Dictionary = SKINS.get(skin, SKINS["ruinas"])
	var base: String = data["dir"]
	_dual_tex = load(base + "dual.png")
	_strip = load(base + data["strip"] + ".png") if data.has("strip") else null
	_slab_left = load(base + "laje_esq.png")
	_slab_middle = [load(base + "laje_meio1.png"), load(base + "laje_meio2.png")]
	_slab_right = load(base + "laje_dir.png")
	_ledge_beam = load(base + "beiral_viga.png")
	_ledge_brace = load(base + data["brace"] + ".png") if data.has("brace") else null
	_ledge_bracket = load(base + data["bracket"] + ".png") if data.has("bracket") else null
	var pieces_script: GDScript = load(data["pieces"])
	_tex_size = float(pieces_script.get("TEX_SIZE"))
	if not _index.has(skin):
		var by_mask: Dictionary = {}
		var by_pair: Dictionary = {}
		for piece: Vector3i in pieces_script.get("PIECES"):
			(by_mask.get_or_add(piece.x, []) as Array).append(piece.z)
			(by_pair.get_or_add(Vector2i(piece.x, piece.y), []) as Array).append(piece.z)
		_index[skin] = [by_mask, by_pair]
	_by_mask = _index[skin][0]
	_by_pair = _index[skin][1]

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

func _is_painted(cell: Vector2i) -> bool:
	for rect: Rect2i in painted_rects:
		if rect.has_point(cell):
			return true
	return false

## Pedra de verdade, mesmo coberta por uma pintura (é nela que o beiral se prende).
func _is_wall(cell: Vector2i) -> bool:
	return _layer.get_cell_atlas_coords(cell) == SOLID or _is_solid(cell)

func _is_solid(cell: Vector2i) -> bool:
	if _is_painted(cell):
		return false
	if _layer.get_cell_atlas_coords(cell) == SOLID:
		return true
	for rect: Rect2i in hidden_rects:
		if rect.has_point(cell):
			return true
	return false

func _is_platform(cell: Vector2i) -> bool:
	return _layer.get_cell_atlas_coords(cell) == PLATFORM and not _is_painted(cell)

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
	if _strip != null and mask in [3, 12, 15]:
		_draw_strip(corner, mask)
		return
	if _strip != null:
		_draw_strip_under(corner, mask)
	var options: Array = _by_pair.get(Vector2i(mask, _mask(corner + Vector2i.UP)), [])
	if options.is_empty():
		options = _by_mask[mask]
	var column: int = options[_hash(corner) % options.size()]
	var size := _tex_size
	draw_texture_rect_region(_dual_tex,
		Rect2(Vector2(corner * TILE) - Vector2(HALF, HALF), Vector2(TILE, TILE)),
		Rect2(column * size, mask * size, size, size))

func _draw_strip(corner: Vector2i, mask: int) -> void:
	var row := 0 if mask == 3 else STRIP_CEILING
	if mask == 15:
		row = _strip_row(corner)
	draw_texture_rect_region(_strip, Rect2(Vector2(corner * TILE) - Vector2(HALF, HALF), Vector2(TILE, TILE)),
		Rect2(Vector2(posmod(corner.x, STRIP_COLS), row) * _tex_size, Vector2(_tex_size, _tex_size)))

## Linha do miolo: uma a mais para cada peça de miolo acima desta.
func _strip_row(corner: Vector2i) -> int:
	var row := 1
	while row <= STRIP_DEEP and _mask(corner + Vector2i(0, -row)) == 15:
		row += 1
	return row

## Miolo por baixo de um canto ou parede, só nos quartos que são pedra: a peça de cima fica transparente do lado que
## encosta em mais pedra (processar_arte.py). A linha é a do vizinho de miolo, para uma continuar a outra.
func _draw_strip_under(corner: Vector2i, mask: int) -> void:
	var row := STRIP_DEEP + 1
	for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]:
		if _mask(corner + side) == 15:
			row = mini(row, _strip_row(corner + side))
	var half_tex := _tex_size / 2.0
	var from := Vector2(posmod(corner.x, STRIP_COLS), row) * _tex_size
	for quarter: Vector3i in [Vector3i(0, 0, 8), Vector3i(1, 0, 4), Vector3i(0, 1, 2), Vector3i(1, 1, 1)]:
		if mask & quarter.z:
			var at := Vector2(quarter.x, quarter.y)
			# para dentro: a beirada da peça é irregular e o miolo não pode aparecer fora dela
			draw_texture_rect_region(_strip, _inset(Rect2(Vector2(corner * TILE) - Vector2(HALF, HALF) + at * HALF, Vector2(HALF, HALF)), mask, quarter),
				_inset(Rect2(from + at * half_tex, Vector2(half_tex, half_tex)), mask, quarter, half_tex / HALF))

## Encolhe o quarto nos lados que dão para um quarto vazio.
func _inset(rect: Rect2, mask: int, quarter: Vector3i, unit: float = 1.0) -> Rect2:
	var bits := [[8, 4], [2, 1]]
	if not mask & int(bits[quarter.y][1 - quarter.x]):
		rect = rect.grow_side(SIDE_RIGHT if quarter.x == 0 else SIDE_LEFT, -STRIP_INSET * unit)
	if not mask & int(bits[1 - quarter.y][quarter.x]):
		rect = rect.grow_side(SIDE_BOTTOM if quarter.y == 0 else SIDE_TOP, -STRIP_INSET * unit)
	return rect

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
		draw_texture_rect_region(_slab_left, Rect2(rect.position, half), Rect2(Vector2.ZERO, src))
		draw_texture_rect_region(_slab_right, Rect2(rect.position + Vector2(HALF, 0), half), Rect2(Vector2(src.x, 0), src))
	elif left_free:
		draw_texture_rect(_slab_left, rect, false)
	elif right_free:
		draw_texture_rect(_slab_right, rect, false)
	else:
		draw_texture_rect(_slab_middle[_hash(cell) % _slab_middle.size()], rect, false)

## Uma fileira de plataforma que começa em `start`. Presa numa parede só de um lado vira beiral
## (viga que sai da pedra + escora inclinada); as outras células ficam com a laje comum.
func _draw_run(start: Vector2i, ledge_cells: Dictionary) -> void:
	var length := 1
	while _is_platform(start + Vector2i(length, 0)):
		length += 1
	var wall_left := _is_wall(start + Vector2i.LEFT)
	var wall_right := _is_wall(start + Vector2i(length, 0))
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
	var beam_h := _ledge_beam.get_height() * 0.5
	var below := Vector2i(start.x if wall_left else start.x + length - 1, start.y + 1)
	if not _is_solid(below) and not _is_platform(below):
		if _ledge_bracket != null:
			# suporte desenhado inteiro, encostado na parede, logo embaixo da viga
			var bw := minf(_ledge_bracket.get_width() * 0.5, span * 0.8)
			var bh := _ledge_bracket.get_height() * 0.5 * bw / (_ledge_bracket.get_width() * 0.5)
			draw_texture_rect(_ledge_bracket, Rect2(-LEDGE_EMBED, beam_h - 2.0, bw + LEDGE_EMBED, bh), false)
		else:
			var reach := minf(LEDGE_BRACE_REACH, span * 0.6)
			var a := Vector2(-LEDGE_EMBED, beam_h + reach * 0.9) # pé da escora, dentro da parede
			var b := Vector2(reach, beam_h - 3.0)                # cabeça, embaixo da viga
			var thick := _ledge_brace.get_height() * 0.5
			var along := a.distance_to(b)
			draw_set_transform_matrix(Transform2D(Vector2(dir, 0), Vector2(0, 1), Vector2(wall_x, top))
				* Transform2D((b - a).angle(), a))
			draw_texture_rect_region(_ledge_brace, Rect2(0, -thick / 2.0, along, thick),
				Rect2(0, 0, minf(along * 2.0, _ledge_brace.get_width()), _ledge_brace.get_height()))
			draw_set_transform_matrix(Transform2D(Vector2(dir, 0), Vector2(0, 1), Vector2(wall_x, top)))
	# viga: a ponta livre (lado direito da textura) no fim; se for comprida, repete o meio
	var tex_w := float(_ledge_beam.get_width())
	var total := span + LEDGE_EMBED
	var cap := minf(total, tex_w * 0.5)
	draw_texture_rect_region(_ledge_beam, Rect2(total - cap - LEDGE_EMBED, -1, cap, beam_h),
		Rect2(tex_w - cap * 2.0, 0, cap * 2.0, _ledge_beam.get_height()))
	var x := total - cap - LEDGE_EMBED
	while x > -LEDGE_EMBED + 0.5:
		var piece := minf(x + LEDGE_EMBED, tex_w * 0.35)
		draw_texture_rect_region(_ledge_beam, Rect2(x - piece, -1, piece, beam_h),
			Rect2(tex_w * 0.1, 0, piece * 2.0, _ledge_beam.get_height()))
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
	for rect: Rect2i in hidden_rects:
		image.fill_rect(Rect2i(rect.position - used.position, rect.size), Color.RED)
	var material := _shade.material as ShaderMaterial
	material.set_shader_parameter("mask", ImageTexture.create_from_image(image))
	material.set_shader_parameter("mask_origin", Vector2(used.position))
	material.set_shader_parameter("mask_size", Vector2(used.size))
	material.set_shader_parameter("tile", float(TILE))
	_shade_rect = Rect2(Vector2(used.position * TILE), Vector2(used.size * TILE))
	_shade.queue_redraw()

## O material da sombra, para o véu do segredo escurecer igual à pedra em volta.
func shade_material() -> Material:
	return _shade.material

func _on_shade_draw() -> void:
	_shade.draw_rect(_shade_rect, Color.WHITE)
