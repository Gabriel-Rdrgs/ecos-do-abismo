@tool
extends Node2D
class_name SupportPillar

## Coluna de sustentação (só visual, sem colisão): fica atrás do cenário, em pé no chão de baixo e
## encostando no piso de cima, para os andares largos não parecerem soltos no ar.
## Origem = pé da coluna (topo do chão de baixo). `height` = até a face de baixo do piso de cima.
## Desenho: base e capitel recortados da arte da coluna quebrada; o fuste (caneluras) se repete.

const ART: Texture2D = preload("res://assets/sprites/world/ruinas/deco_coluna_quebrada.png")
## Faixas da arte (px da textura): fuste com caneluras e base.
const SHAFT := Rect2(0, 92, 113, 52)
const BASE := Rect2(0, 146, 113, 50)
const SCALE: float = 0.5

@export var height: float = 192.0:
	set(value):
		height = maxf(value, 40.0)
		queue_redraw()

func _draw() -> void:
	var w := ART.get_width() * SCALE
	var base_h := BASE.size.y * SCALE
	var left := -w / 2.0
	# base embaixo
	draw_texture_rect_region(ART, Rect2(left, -base_h, w, base_h), BASE)
	# capitel em cima: a base de cabeça para baixo
	draw_set_transform(Vector2(0, -height), 0.0, Vector2(1, -1))
	draw_texture_rect_region(ART, Rect2(left, -base_h, w, base_h), BASE)
	draw_set_transform(Vector2.ZERO)
	# fuste repetido entre os dois
	var y := -base_h
	var piece_h := SHAFT.size.y * SCALE
	while y > -height + base_h + 0.5:
		var h := minf(piece_h, y - (-height + base_h))
		draw_texture_rect_region(ART, Rect2(left, y - h, w, h),
			Rect2(SHAFT.position, Vector2(SHAFT.size.x, h / SCALE)))
		y -= h
