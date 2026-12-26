@tool
extends Node2D
class_name PantanoFringe

## O que passa da borda do terreno do Pântano e o shader do terreno não alcança (ele só pinta dentro da forma):
## capim, musgo e cogumelinhos EM CIMA de todo chão exposto, e raízes pendendo DEBAIXO de todo teto.
## As texturas saem de tools/levels/pantano/processar_arte.py e repetem alinhadas ao MUNDO (como o terreno):
## dois trechos de chão lado a lado continuam o mesmo capim.
## O gerador (build_pantano.gd) põe um nó destes por sala, na posição do Terrain, com as bordas em células:
## `tops`/`ceilings` = Vector3i(coluna inicial, linha, quantas colunas).

@export var tops: Array[Vector3i] = []
@export var ceilings: Array[Vector3i] = []
@export var grass: Texture2D = preload("res://assets/tilesets/pantano/pantano_franja_capim.png")
@export var roots: Texture2D = preload("res://assets/tilesets/pantano/pantano_franja_raizes.png")
## Faixas de dentro (musgo e turfa debaixo do chão, turfa em cima do teto): o shader do terreno só alcança 16 px
## de fundo; estas vão mais fundo e somem no miolo escuro.
@export var floor_band: Texture2D = preload("res://assets/tilesets/pantano/pantano_faixa_chao.png")
@export var ceiling_band: Texture2D = preload("res://assets/tilesets/pantano/pantano_faixa_teto.png")

const T := 32.0
const TEXELS_PER_PX := 2.0
## Quanto a franja entra no terreno (px do jogo; igual ao OVERLAP do processador).
const OVERLAP := 3.0
## Nas pontas de um trecho a franja some nesta largura (px): a quina do terreno é arredondada.
const END_INSET := 3.0

func _ready() -> void:
	z_index = 1 # por cima do terreno, atrás do player
	queue_redraw()

func _draw() -> void:
	for run in ceilings:
		_strip(ceiling_band, run, float(run.y + 1) * T - _px_h(ceiling_band), true)
		_strip(roots, run, float(run.y + 1) * T - OVERLAP)
	for run in tops:
		_strip(floor_band, run, float(run.y) * T)
		_strip(grass, run, float(run.y) * T - _px_h(grass) + OVERLAP)

func _px_h(tex: Texture2D) -> float:
	return tex.get_height() / TEXELS_PER_PX

## Desenha a textura de x0 a x1 (px), com o pedaço da textura escolhido pela posição no mundo.
## `flip`: de cabeça para baixo (a faixa do teto é guardada com a borda em cima).
func _strip(tex: Texture2D, run: Vector3i, y: float, flip := false) -> void:
	if tex == null:
		return
	var x0 := float(run.x) * T + END_INSET
	var x1 := float(run.x + run.z) * T - END_INSET
	var tw := tex.get_width() / TEXELS_PER_PX
	var h := _px_h(tex)
	var origin := global_position.x
	var x := x0
	while x < x1:
		var u := fposmod(x + origin, tw)
		var w := minf(tw - u, x1 - x)
		var src := Rect2(u * TEXELS_PER_PX, 0, w * TEXELS_PER_PX, tex.get_height())
		if flip:
			draw_set_transform(Vector2(0, 2.0 * y + h), 0.0, Vector2(1, -1))
		draw_texture_rect_region(tex, Rect2(x, y, w, h), src)
		draw_set_transform(Vector2.ZERO)
		x += w
