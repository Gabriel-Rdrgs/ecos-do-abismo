@tool
extends Node2D
class_name Colossus

## Colosso semienterrado: estátua gigante afundada no chão, de costas para a esquerda, braço direito
## estendido até o chão. É assimétrico DE PROPÓSITO (decisão de 14/12):
##   - lado DIREITO em degraus de 3 tiles (entulho -> mão -> ombro -> cabeça): quem caiu depois dele sobe
##     e retoma a rota de cima pela cabeça (o colosso funciona como "ponto de retomada");
##   - lado ESQUERDO liso (costas e manto): o chão de baixo nunca vira atalho para a frente.
## Origem: canto de cima à esquerda do molde (10 x 12 tiles). O chão da sala fica logo abaixo da linha 11.
## Não espelhe (`flip_h` é só para outras salas que precisem do lado liso à direita).
## A arte vem de `art` (desenhada sobre o molde: docs/05_ai_handoffs/prompts_arte_colossos.md); sem arte,
## desenha uma silhueta provisória de pedra.

const TILE := 32.0
const WIDTH := 10
const HEIGHT := 12
## Degraus do molde: [coluna inicial, coluna final, linha do topo] (o bloco vai do topo até o chão).
const STEPS: Array[Vector3i] = [
	Vector3i(0, 3, 0),    # cabeça (capuz) e costas: parede lisa do lado esquerdo
	Vector3i(4, 5, 3),    # ombro
	Vector3i(6, 7, 6),    # mão apoiada no chão
	Vector3i(8, 9, 9),    # entulho
]
const STONE := Color(0.46, 0.48, 0.5)
const STONE_DARK := Color(0.27, 0.28, 0.31)
const OUTLINE := Color(0.14, 0.14, 0.16)

## Arte final (1 tile = 64 px na imagem, ou seja 640 x 768, desenhada no molde). Vazio = provisório.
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
	# rosto escuro sob o capuz (olhando para a direita)
	draw_circle(Vector2(2.9 * TILE, 1.8 * TILE), 26.0, STONE_DARK)
	# rachaduras
	for crack: PackedVector2Array in [
		PackedVector2Array([Vector2(40, 90), Vector2(60, 150), Vector2(45, 230), Vector2(70, 300)]),
		PackedVector2Array([Vector2(170, 130), Vector2(155, 175), Vector2(175, 230)]),
		PackedVector2Array([Vector2(215, 220), Vector2(235, 255)]),
	]:
		draw_polyline(crack, OUTLINE, 2.0)
	points.append(points[0])
	draw_polyline(points, OUTLINE, 3.0)
