extends Node2D

## Risco na pedra da chaminé: a parede lisa começa aqui, e só a Garra sobe.

func _draw() -> void:
	draw_line(Vector2(-10, 8), Vector2(8, -10), Color(0.72, 0.78, 0.62, 0.9), 2.0)
	draw_line(Vector2(-4, 10), Vector2(12, -6), Color(0.55, 0.62, 0.48, 0.8), 2.0)
	draw_line(Vector2(2, 12), Vector2(14, 0), Color(0.4, 0.48, 0.36, 0.75), 1.5)
