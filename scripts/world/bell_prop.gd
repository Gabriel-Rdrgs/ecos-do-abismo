extends Node2D
class_name BellProp

## Sino grande pendurado (só visual): a origem é a face de baixo do teto. Provisório desenhado em código
## (canga de madeira, sino de bronze com aro dourado e uma rachadura) até a arte A3.

const WOOD := Color(0.34, 0.25, 0.18)
const BRONZE := Color(0.36, 0.33, 0.24)
const RIM := Color(0.62, 0.52, 0.3)

func _draw() -> void:
	draw_rect(Rect2(-6, 0, 12, 40), WOOD)
	draw_rect(Rect2(-56, 36, 112, 16), WOOD)
	draw_colored_polygon(PackedVector2Array([Vector2(-34, 52), Vector2(34, 52), Vector2(48, 150),
		Vector2(62, 166), Vector2(-62, 166), Vector2(-48, 150)]), BRONZE)
	draw_rect(Rect2(-62, 160, 124, 8), RIM)
	draw_polyline(PackedVector2Array([Vector2(20, 160), Vector2(14, 130), Vector2(22, 104)]), Color(0.12, 0.11, 0.09), 2.0)
