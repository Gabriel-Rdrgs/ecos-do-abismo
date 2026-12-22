@tool
extends Node2D
class_name CalamoPaper

## Folhas de papel do Cálamo caídas no chão: o rastro que leva até ele (mapa_no_jogo.md, seção 3.2) e o bilhete que ele
## deixa quando vai embora (`pinned`: uma folha só, presa por uma pedra). Desenho em código. Origem no chão.
## Com `area`, só aparece enquanto ele está naquela área (CalamoRoute); o bilhete quem controla é o Calamo.

@export var area: String = ""
@export var pinned: bool = false
@export var seed_value: int = 1

const PAPER := Color(0.8, 0.75, 0.62)
const EDGE := Color(0.42, 0.36, 0.27)
const INK := Color(0.2, 0.18, 0.17)
const STONE := Color(0.34, 0.34, 0.36)

func _ready() -> void:
	if area != "" and not Engine.is_editor_hint():
		add_to_group(CalamoRoute.GROUP)
		refresh_route()

func refresh_route() -> void:
	visible = CalamoRoute.current_area() == area

func _draw() -> void:
	if pinned:
		_sheet(Vector2(0, -9), -0.12, 1.25)
		draw_colored_polygon(PackedVector2Array([Vector2(-9, 0), Vector2(-7, -6), Vector2(0, -8), Vector2(7, -5), Vector2(9, 0)]), STONE)
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in 3:
		_sheet(Vector2((i - 1) * 30.0 + rng.randf_range(-6, 6), -3.0), rng.randf_range(-0.25, 0.25), 1.0, 0.42)

## Uma folha: `squash` achata a que está deitada no chão. Os riscos são um pedaço de mapa.
func _sheet(center: Vector2, angle: float, size: float, squash := 1.0) -> void:
	draw_set_transform(center, angle, Vector2(size, size * squash))
	draw_rect(Rect2(-10, -7, 20, 14), PAPER)
	draw_rect(Rect2(-10, -7, 20, 14), EDGE, false, 1.0)
	draw_polyline(PackedVector2Array([Vector2(-7, 3), Vector2(-7, -3), Vector2(-1, -3), Vector2(-1, 1), Vector2(6, 1), Vector2(6, -4)]), INK, 1.2)
	draw_circle(Vector2(6, 4), 1.2, INK)
	draw_set_transform(Vector2.ZERO)
