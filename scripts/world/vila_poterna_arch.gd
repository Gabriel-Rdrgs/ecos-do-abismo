extends Node2D
class_name VilaPoternaArch

## Arco escuro da poterna sob o adarve da V1 (provisório em código até chegar a arte nova do adarve com arco).
## Fica no DecorBack (atrás do player), com a origem no meio da base (chão da linha 12).
## Largura = 5 tiles (160 px, col. 58–62); altura = 4 tiles (128 px, linhas 8–11).

const VOID_COLOR := Color(0.06, 0.055, 0.065, 0.94)
const STONE_DARK := Color(0.22, 0.20, 0.19)
const STONE_MID := Color(0.32, 0.29, 0.27)
const OUTLINE := Color(0.11, 0.10, 0.11)

@export var width: float = 160.0
@export var height: float = 128.0

func _draw() -> void:
	var half := width / 2.0
	var pillar_w := 22.0
	var inner_half := half - pillar_w
	var spring_y := -height + 44.0

	# Interior escuro do arco (a passagem sob o adarve)
	var arch_pts := PackedVector2Array()
	arch_pts.append(Vector2(-inner_half, 4.0))
	arch_pts.append(Vector2(-inner_half, spring_y))
	var steps := 14
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var ang := PI * (1.0 - t)
		var rx := inner_half
		var ry := 34.0
		arch_pts.append(Vector2(cos(ang) * rx, spring_y - sin(ang) * ry))
	arch_pts.append(Vector2(inner_half, spring_y))
	arch_pts.append(Vector2(inner_half, 4.0))
	draw_colored_polygon(arch_pts, VOID_COLOR)

	# Pilares laterais de pedra que sustentam o adarve
	draw_rect(Rect2(-half, -height, pillar_w, height + 4.0), STONE_DARK)
	draw_rect(Rect2(inner_half, -height, pillar_w, height + 4.0), STONE_DARK)
	draw_rect(Rect2(-half, -height, 6.0, height + 4.0), STONE_MID)
	draw_rect(Rect2(half - 6.0, -height, 6.0, height + 4.0), STONE_MID)

	# Aduelas do arco no topo da passagem
	var rim_outer := PackedVector2Array()
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var ang := PI * (1.0 - t)
		rim_outer.append(Vector2(cos(ang) * (inner_half + 10.0), spring_y - sin(ang) * 44.0))
	for i in range(steps, -1, -1):
		var t := float(i) / float(steps)
		var ang := PI * (1.0 - t)
		rim_outer.append(Vector2(cos(ang) * inner_half, spring_y - sin(ang) * 34.0))
	draw_colored_polygon(rim_outer, STONE_MID)
	draw_polyline(rim_outer, OUTLINE, 1.5)
	draw_rect(Rect2(-half, -height, width, 10.0), STONE_DARK)
	draw_line(Vector2(-half, -height), Vector2(half, -height), OUTLINE, 2.0)
