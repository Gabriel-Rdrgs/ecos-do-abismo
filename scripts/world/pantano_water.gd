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
	draw_rect(Rect2(0.0, -depth, w, depth + 3.0), WATER)
	var x := 6.0
	while x < w - 6.0:
		var a := 0.5 + 0.5 * sin(_time * 1.5 + x * 0.09)
		draw_line(Vector2(x, -depth + 2.0), Vector2(x + 10.0, -depth + 2.0), Color(SHINE, SHINE.a * a), 1.0)
		x += 26.0
