extends Node2D
class_name PantanoRings

## Os dois anéis do Pulo Duplo (`2` no mapa; layout_pantano.md): dois círculos de cogumelos claros na pedra, um em
## cima do outro, com um brilho calmo. É o sinal de "aqui se sobe com o Pulo Duplo"; nunca laranja.
## A origem é o meio da célula de baixo. Arte provisória (o desenho do dev está em pantano_especiais_01.png).

const CAP := Color(0.86, 0.95, 0.9)
const GLOW := Color(0.55, 0.95, 0.85, 0.18)
const STEM := Color(0.6, 0.66, 0.6)

@export var radius: float = 11.0
## Distância entre os dois anéis (px): uma célula.
@export var spacing: float = 32.0

var _time: float = 0.0

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	for k in 2:
		var center := Vector2(0.0, -k * spacing)
		draw_circle(center, radius + 6.0, Color(GLOW, GLOW.a * (0.7 + 0.3 * sin(_time * 1.2 + k))))
		for i in 9:
			var a := TAU * i / 9.0
			var p := center + Vector2(cos(a), sin(a)) * radius
			draw_line(p, p + Vector2(0.0, 2.5), STEM, 1.0)
			draw_circle(p, 2.6, CAP)
