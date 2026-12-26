extends Node2D
class_name PantanoRings

## Os dois anéis do Pulo Duplo (`2` no mapa; layout_pantano.md): dois círculos de cogumelos claros na pedra, um em
## cima do outro, com um brilho calmo. É o sinal de "aqui se sobe com o Pulo Duplo"; nunca laranja.
## A origem é o meio da célula de baixo. 

## Arte: os cogumelos dos dois anéis da T4 (`pantano_aneis.png`, sem a pedra); o centro do anel de baixo fica em
## ART_ORIGIN px do canto da imagem. Um brilho calmo pulsa atrás deles.
const ART: Texture2D = preload("res://assets/sprites/world/pantano/pantano_aneis.png")
const ART_ORIGIN := Vector2(19.4, 48.5)
const GLOW := Color(0.55, 0.95, 0.85, 0.16)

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
		draw_circle(center, radius + 7.0, Color(GLOW, GLOW.a * (0.7 + 0.3 * sin(_time * 1.2 + k))))
	draw_texture_rect(ART, Rect2(-ART_ORIGIN, ART.get_size() / 2.0), false,
		Color(1, 1, 1, 0.9 + 0.1 * sin(_time * 1.2)))
