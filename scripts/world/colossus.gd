@tool
extends Node2D
class_name Colossus

## Colosso semienterrado: estátua gigante afundada no chão até o peito, braços abertos agarrando o chão.
## O corpo é um "morro" escalável pelos dois lados (degraus de 3 tiles: entulho -> mão -> ombro -> cabeça),
## então quem cai entre dois colossos sempre consegue subir. Por cima, ombros e cabeça são caminho.
## Origem: canto de cima à esquerda do molde (15 x 12 tiles). O chão da sala fica logo abaixo da linha 11.
## A arte vem de `art` (desenhada sobre o molde: docs/05_ai_handoffs/prompts_arte_colossos.md); sem arte,
## desenha uma silhueta provisória de pedra.

const TILE := 32.0
const WIDTH := 15
const HEIGHT := 12
## Degraus do molde: [coluna inicial, coluna final, linha do topo] (o bloco vai do topo até o chão).
const STEPS: Array[Vector3i] = [
	Vector3i(0, 1, 9),    # entulho (esq.)
	Vector3i(2, 3, 6),    # mão esquerda
	Vector3i(4, 5, 3),    # ombro esquerdo
	Vector3i(6, 8, 0),    # cabeça (capuz)
	Vector3i(9, 10, 3),   # ombro direito
	Vector3i(11, 12, 6),  # mão direita
	Vector3i(13, 14, 9),  # entulho (dir.)
]
const STONE := Color(0.46, 0.48, 0.5)
const STONE_DARK := Color(0.27, 0.28, 0.31)
const OUTLINE := Color(0.14, 0.14, 0.16)

## Arte final (1 tile = 64 px na imagem, ou seja 960 x 768, desenhada no molde). Vazio = provisório.
@export var art: Texture2D:
	set(value):
		art = value
		queue_redraw()
@export var flip_h: bool = false:
	set(value):
		flip_h = value
		queue_redraw()

func _ready() -> void:
	if Engine.is_editor_hint() or has_node("Body"):
		return
	var body := StaticBody2D.new()
	body.name = "Body"
	body.collision_layer = 16 # Mundo
	body.collision_mask = 0
	for step in STEPS:
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2((step.y - step.x + 1) * TILE, (HEIGHT - step.z) * TILE)
		shape.shape = rect
		shape.position = Vector2(step.x * TILE, step.z * TILE) + rect.size / 2.0
		body.add_child(shape)
	add_child(body)

## Topo do degrau de cada coluna (em tiles, a partir do topo do molde).
static func top_row(col: int) -> int:
	for step in STEPS:
		if col >= step.x and col <= step.y:
			return step.z
	return HEIGHT

func _draw() -> void:
	var size := Vector2(WIDTH * TILE, HEIGHT * TILE)
	if art != null:
		var rect := Rect2(Vector2.ZERO, size)
		if flip_h:
			rect = Rect2(Vector2(size.x, 0), Vector2(-size.x, size.y))
		draw_texture_rect(art, rect, false)
		return
	_draw_placeholder()

## Silhueta provisória: degraus com cantos chanfrados, capuz arredondado, sombra embaixo e rachaduras.
func _draw_placeholder() -> void:
	var points := PackedVector2Array()
	var cut := 10.0
	points.append(Vector2(0, HEIGHT * TILE))
	for step in STEPS:
		var x0 := step.x * TILE
		var x1 := (step.y + 1) * TILE
		var y := step.z * TILE
		if step.z == 0: # capuz: topo arredondado
			for i in 9:
				var a := PI + PI * i / 8.0
				points.append(Vector2((x0 + x1) / 2.0 + cos(a) * (x1 - x0) / 2.0, y + 26.0 + sin(a) * 26.0))
		else:
			points.append(Vector2(x0, y + cut))
			points.append(Vector2(x0 + cut, y))
			points.append(Vector2(x1 - cut, y))
			points.append(Vector2(x1, y + cut))
	points.append(Vector2(WIDTH * TILE, HEIGHT * TILE))
	draw_colored_polygon(points, STONE)
	# sombra na parte de baixo (afundado no entulho)
	draw_rect(Rect2(0, (HEIGHT - 3) * TILE, WIDTH * TILE, 3 * TILE), Color(STONE_DARK, 0.55))
	# rosto escuro sob o capuz
	draw_circle(Vector2(7.5 * TILE, 1.7 * TILE), 30.0, STONE_DARK)
	# rachaduras
	for crack: PackedVector2Array in [
		PackedVector2Array([Vector2(150, 110), Vector2(170, 150), Vector2(160, 200)]),
		PackedVector2Array([Vector2(330, 130), Vector2(315, 175), Vector2(335, 230), Vector2(320, 270)]),
		PackedVector2Array([Vector2(80, 230), Vector2(100, 260)]),
	]:
		draw_polyline(crack, OUTLINE, 2.0)
	points.append(points[0])
	draw_polyline(points, OUTLINE, 3.0)
