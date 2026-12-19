extends Node2D
class_name CavernasTileArt

## Arte das travas das Cavernas, por cima dos tiles sólidos (a parede lisa tem arte; as outras, desenho em código):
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

const T := 32.0

func _ready() -> void:
	z_index = 2
	if kind == "lisa":
		add_to_group(&"parede_lisa")
	queue_redraw()

## A célula sob este ponto (coordenadas do mundo) é uma das paredes deste nó?
func is_smooth(world_pos: Vector2) -> bool:
	var local := to_local(world_pos)
	return cells.has(Vector2i(floori(local.x / T), floori(local.y / T)))

func _draw() -> void:
	var group := {}
	for c in cells:
		group[c] = true
	for c in cells:
		var r := Rect2(c.x * T, c.y * T, T, T)
		match kind:
			"lisa" when smooth_sheet != null:
				var n := maxi(smooth_sheet.get_width() / smooth_sheet.get_height(), 1)
				var side := float(smooth_sheet.get_height())
				var pick := absi(c.x * 7 + c.y * 13) % n
				draw_texture_rect_region(smooth_sheet, r, Rect2(pick * side, 0, side, side))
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
		# contorno só nas bordas que dão para fora do grupo (o bloco parece uma peça só)
		var edge := Color(0.1, 0.12, 0.16, 0.9)
		if not group.has(c + Vector2i.UP): draw_line(r.position, Vector2(r.end.x, r.position.y), edge, 2.0)
		if not group.has(c + Vector2i.DOWN): draw_line(Vector2(r.position.x, r.end.y), r.end, edge, 2.0)
		if not group.has(c + Vector2i.LEFT): draw_line(r.position, Vector2(r.position.x, r.end.y), edge, 2.0)
		if not group.has(c + Vector2i.RIGHT): draw_line(Vector2(r.end.x, r.position.y), r.end, edge, 2.0)
