extends Node2D
class_name PantanoWater

## Água rasa do Pântano (`w` no mapa): só desenho, não atrapalha nem machuca. Lâmina de água turva por cima do
## chão, com reflexo que se mexe. A origem é o canto de baixo à esquerda, em cima do chão. Arte provisória.

const TILE := 32.0
const WATER := Color(0.32, 0.4, 0.3, 0.55)
const SHINE := Color(0.75, 0.82, 0.68, 0.35)

@export_range(1, 80) var width_tiles: int = 4
## Altura da lâmina de água (px).
@export var depth: float = 10.0

var _time: float = 0.0

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	var w := width_tiles * TILE
	# lâmina turva: mais clara na superfície, some nas duas pontas (encosta no capim sem quina)
	var top := Color(0.42, 0.5, 0.38, 0.6)
	var bottom := Color(0.2, 0.26, 0.18, 0.75)
	var clear_top := Color(top, 0.0)
	var clear_bottom := Color(bottom, 0.0)
	var fade := minf(10.0, w * 0.25)
	var y0 := -depth
	var y1 := 3.0
	var xs := [0.0, fade, w - fade, w]
	var tops := [clear_top, top, top, clear_top]
	var bottoms := [clear_bottom, bottom, bottom, clear_bottom]
	for i in 3:
		draw_polygon(PackedVector2Array([Vector2(xs[i], y0), Vector2(xs[i + 1], y0), Vector2(xs[i + 1], y1), Vector2(xs[i], y1)]),
			PackedColorArray([tops[i], tops[i + 1], bottoms[i + 1], bottoms[i]]))
	# reflexos que andam devagar
	var x := 8.0
	while x < w - 8.0:
		var a := 0.5 + 0.5 * sin(_time * 1.5 + x * 0.09)
		var len := 6.0 + 6.0 * a
		draw_line(Vector2(x, y0 + 1.5), Vector2(x + len, y0 + 1.5), Color(SHINE, SHINE.a * a), 1.0)
		x += 22.0
