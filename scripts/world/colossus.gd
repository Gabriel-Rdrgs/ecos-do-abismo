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
## A arte vem de `art` (desenhada sobre o molde: docs/05_ai_handoffs/arquivo/prompts_arte_colossos.md); sem arte,
## desenha uma silhueta provisória de pedra.

const TILE := 32.0
const WIDTH := 10
const HEIGHT := 12
## Degraus do molde: [coluna inicial, coluna final, linha do topo] (o bloco vai do topo até o chão).
const STEPS: Array[Vector3i] = [
	Vector3i(0, 3, 0),    # capuz e costas (a colisão real segue BACK_OUTLINE)
	Vector3i(4, 5, 3),    # ombro
	Vector3i(6, 7, 6),    # mão apoiada no chão
	Vector3i(8, 9, 9),    # entulho
]
## Contorno do capuz + costas (em tiles, de baixo à esquerda subindo até o topo do capuz): o manto cai em
## curva (capuz bojudo, nuca, ombro do manto) e abre na base, como pano pesado de pedra (nada de corte reto "de quadrado"). Todo trecho
## é mais inclinado que 45°, então o player escorrega e não sobe por aqui. O topo plano vai de x 2,1 a 4.
const BACK_OUTLINE: Array[Vector2] = [
	Vector2(0.0, 12.0), Vector2(0.12, 11.0), Vector2(0.32, 10.0), Vector2(0.6, 9.0), Vector2(0.88, 8.0),
	Vector2(1.08, 7.0), Vector2(1.2, 6.0), Vector2(1.24, 5.0), Vector2(1.18, 4.0), Vector2(1.04, 3.3),
	Vector2(0.94, 2.6), Vector2(0.93, 1.8), Vector2(1.06, 1.0), Vector2(1.35, 0.4), Vector2(1.72, 0.08),
	Vector2(2.1, 0.0),
]
const STONE := Color(0.46, 0.48, 0.5)
const STONE_DARK := Color(0.27, 0.28, 0.31)
const OUTLINE := Color(0.14, 0.14, 0.16)

## Arte final (64 px por tile: 640 x 768, feita por tools/art/process_art.py build_colossus). Vazio = provisório.
@export var art: Texture2D:
	set(value):
		art = value
		queue_redraw()
@export var flip_h: bool = false:
	set(value):
		flip_h = value
		queue_redraw()
## Tonalidade da área (ex.: cinza-azulado frio nas Ruínas, arenito suave no Santuário).
@export var tint: Color = Color.WHITE:
	set(value):
		tint = value
		queue_redraw()
## Névoa sutil na base para integrar a estátua gigante ao ar da sala.
@export var mist_color: Color = Color(0.76, 0.79, 0.84, 0.22):
	set(value):
		mist_color = value
		queue_redraw()
@export var shadow_color: Color = Color(0.05, 0.06, 0.08, 0.50):
	set(value):
		shadow_color = value
		queue_redraw()

func _ready() -> void:
	if Engine.is_editor_hint() or has_node("Body"):
		return
	var body := StaticBody2D.new()
	body.name = "Body"
	body.collision_layer = 16 # Mundo
	body.collision_mask = 0
	if art != null: # com arte: a colisão inteira segue o contorno de cima da imagem
		var outline := CollisionPolygon2D.new()
		outline.polygon = _art_polygon()
		body.add_child(outline)
		add_child(body)
		return
	var back := CollisionPolygon2D.new() # provisório: capuz + costas em curva, degraus retos
	back.polygon = _back_polygon()
	body.add_child(back)
	for step: Vector3i in STEPS.slice(1):
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2((step.y - step.x + 1) * TILE, (HEIGHT - step.z) * TILE)
		shape.shape = rect
		shape.position = Vector2(step.x * TILE, step.z * TILE) + rect.size / 2.0
		body.add_child(shape)
	add_child(body)

## Com arte: o polígono é o contorno de cima da imagem (o primeiro pixel opaco de cada coluna, de 4 em
## 4 px). O player pisa exatamente no que está desenhado: capuz arredondado, ombro, pilar, entulho, e
## escorrega nas costas e no declive do entulho (inclinação > 45°).
func _art_polygon() -> PackedVector2Array:
	var image := art.get_image()
	if image.is_compressed():
		image.decompress()
	var to_image := image.get_width() / (WIDTH * TILE)
	var outline := PackedVector2Array([Vector2(0, HEIGHT * TILE)])
	var x := 0.0
	while x <= WIDTH * TILE:
		var ix := mini(int(x * to_image), image.get_width() - 1)
		var top := HEIGHT * TILE
		for iy in image.get_height():
			if image.get_pixel(ix, iy).a > 0.5:
				top = iy / to_image
				break
		outline.append(Vector2(x, top))
		x += 4.0
	outline.append(Vector2(WIDTH * TILE, HEIGHT * TILE))
	outline.reverse()
	return outline

## Sem arte: capuz + costas em curva (BACK_OUTLINE); os degraus são retângulos.
func _back_polygon() -> PackedVector2Array:
	var right := (STEPS[0].y + 1) * TILE
	var outline := PackedVector2Array()
	for point in BACK_OUTLINE:
		outline.append(point * TILE)
	outline.append(Vector2(right, 0))
	outline.append(Vector2(right, HEIGHT * TILE))
	outline.reverse()
	return outline

## Topo do degrau de cada coluna (em tiles, a partir do topo do molde).
static func top_row(col: int) -> int:
	for step in STEPS:
		if col >= step.x and col <= step.y:
			return step.z
	return HEIGHT

func _draw() -> void:
	var size := Vector2(WIDTH * TILE, HEIGHT * TILE)
	if art != null:
		# Sombra de contato larga no piso (ancora o peso da estátua gigante no chão)
		for i in 3:
			var pad := 16.0 - float(i) * 5.0
			var h := 14.0 - float(i) * 3.5
			var a := shadow_color.a * (0.28 + float(i) * 0.24)
			draw_rect(Rect2(Vector2(-pad, size.y - h * 0.55), Vector2(size.x + pad * 2.0, h)),
				Color(shadow_color.r, shadow_color.g, shadow_color.b, a))
		# Afunda a base 6 px para dentro do piso de tijolos (sem cara de recorte pousado por cima)
		var rect := Rect2(Vector2(0.0, 6.0), size)
		if flip_h:
			rect = Rect2(Vector2(size.x, 6.0), Vector2(-size.x, size.y))
		draw_texture_rect(art, rect, false, tint)
		# Vinheta sutil de névoa/poeira na base (integra a pedra ao ar da sala)
		if mist_color.a > 0.01:
			var bands := 6
			var band_h := 14.0
			for b in bands:
				var frac := 1.0 - float(b) / float(bands)
				var y := size.y + 4.0 - float(b + 1) * band_h
				draw_rect(Rect2(Vector2(-8.0, y), Vector2(size.x + 16.0, band_h)),
					Color(mist_color.r, mist_color.g, mist_color.b, mist_color.a * frac * frac))
		return
	_draw_placeholder()

## Silhueta provisória: manto curvo nas costas, degraus com cantos chanfrados, sombra embaixo e rachaduras.
func _draw_placeholder() -> void:
	var points := PackedVector2Array()
	var cut := 10.0
	for point in BACK_OUTLINE:
		points.append(point * TILE)
	points.append(Vector2(STEPS[0].y + 1, 0) * TILE - Vector2(cut, 0))
	points.append(Vector2(STEPS[0].y + 1, 0) * TILE + Vector2(0, cut))
	for step: Vector3i in STEPS.slice(1):
		var x0 := step.x * TILE
		var x1 := (step.y + 1) * TILE
		var y := step.z * TILE
		points.append(Vector2(x0, y + cut))
		points.append(Vector2(x0 + cut, y))
		points.append(Vector2(x1 - cut, y))
		points.append(Vector2(x1, y + cut))
	points.append(Vector2(WIDTH * TILE, HEIGHT * TILE))
	draw_colored_polygon(points, STONE)
	# sombra na parte de baixo (afundado no entulho)
	var low := PackedVector2Array()
	for point in points:
		low.append(Vector2(point.x, maxf(point.y, (HEIGHT - 3) * TILE)))
	draw_colored_polygon(low, Color(STONE_DARK, 0.55))
	# rosto escuro sob o capuz (olhando para a direita)
	draw_circle(Vector2(3.0 * TILE, 1.7 * TILE), 24.0, STONE_DARK)
	# rachaduras
	for crack: PackedVector2Array in [
		PackedVector2Array([Vector2(40, 90), Vector2(60, 150), Vector2(45, 230), Vector2(70, 300)]),
		PackedVector2Array([Vector2(170, 130), Vector2(155, 175), Vector2(175, 230)]),
		PackedVector2Array([Vector2(215, 220), Vector2(235, 255)]),
	]:
		draw_polyline(crack, OUTLINE, 2.0)
	points.append(points[0])
	draw_polyline(points, OUTLINE, 3.0)
