extends Node2D
class_name ArenaFloorMarks

## Marcas de arena entalhadas na face do chão (vista de lado: o chão é a parede de pedra logo abaixo da linha
## de cima). Um medalhão de runas gasto no centro (meio arco com traços de runa) e grupos de riscos de lâmina
## espalhados, onde a glaive bateu ao longo dos anos. Só desenho, fixo (sem sorteio). A origem é o centro da
## arena, na linha de cima do chão. Fica por cima do Terrain (z_index), bem sutil.

## Metade da largura dos riscos (px): eles se espalham por essa faixa.
@export var half_width: float = 520.0
## Raio do medalhão (px).
@export var radius: float = 54.0

const CARVE := Color(0.08, 0.08, 0.1, 0.3)
const CARVE_LIGHT := Color(0.85, 0.85, 0.82, 0.12)
## Riscos: [x relativo (-1..1 da half_width), ângulo (rad), comprimento (px), quantos paralelos].
const SCRATCHES := [
	[-0.82, 0.5, 22.0, 3], [-0.55, -0.4, 18.0, 2], [-0.31, 0.62, 26.0, 3],
	[0.27, -0.55, 24.0, 3], [0.48, 0.35, 16.0, 2], [0.76, -0.48, 22.0, 3],
]

func _draw() -> void:
	# medalhão: dois meios arcos e as runas entre eles (só a metade de baixo aparece: é o desenho do piso visto de lado)
	draw_arc(Vector2(0, 2), radius, 0.0, PI, 40, CARVE, 2.0)
	draw_arc(Vector2(0, 2), radius - 14.0, 0.0, PI, 32, CARVE, 1.5)
	draw_arc(Vector2(0, 3), radius, 0.0, PI, 40, CARVE_LIGHT, 1.0)
	for i: int in 9:
		var a := PI * (i + 0.5) / 9.0
		var dir := Vector2(cos(a), sin(a))
		var p := Vector2(0, 2) + dir * (radius - 7.0)
		var t := Vector2(-dir.y, dir.x)
		match i % 3:
			0:
				draw_line(p - dir * 4.0, p + dir * 4.0, CARVE, 1.5)
			1:
				draw_line(p - dir * 4.0 - t * 2.0, p + dir * 4.0, CARVE, 1.5)
				draw_line(p + dir * 4.0, p - dir * 4.0 + t * 2.0, CARVE, 1.5)
			_:
				draw_line(p - t * 3.0, p + t * 3.0, CARVE, 1.5)
				draw_line(p, p + dir * 4.0, CARVE, 1.5)
	draw_circle(Vector2(0, 8), 4.0, CARVE)
	# riscos de lâmina: grupos de linhas paralelas na face do chão
	for s: Array in SCRATCHES:
		var base := Vector2(float(s[0]) * half_width, 10.0)
		var dir := Vector2.from_angle(float(s[1]))
		var length: float = s[2]
		for k: int in int(s[3]):
			var off := Vector2(5.0 * k, 1.5 * k)
			draw_line(base + off - dir * length * 0.5, base + off + dir * length * 0.5, CARVE, 1.2)
			draw_line(base + off - dir * length * 0.5 + Vector2(0, 1), base + off + dir * length * 0.5 + Vector2(0, 1), CARVE_LIGHT, 1.0)
