extends Node2D

## Uma camada do fundo provisório das Cavernas: prismas e colunas em silhueta, de cima e de baixo
## (estalactites e estalagmites de cristal), num trecho de `width` px que o Parallax2D repete.

var color := Color(0.1, 0.2, 0.25)
var count := 6
var max_height := 200.0
var seed_value := 1
var width := 1600.0
var fog := 1.0

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in count:
		var x := (i + rng.randf_range(0.1, 0.9)) * width / count
		var w := rng.randf_range(30.0, 90.0)
		var h := rng.randf_range(max_height * 0.4, max_height)
		var from_top := rng.randf() < 0.45
		var base := -300.0 if from_top else 700.0
		var dir := 1.0 if from_top else -1.0
		var poly := PackedVector2Array([Vector2(x - w / 2.0, base), Vector2(x - w * 0.3, base + dir * h * 0.85),
			Vector2(x, base + dir * h), Vector2(x + w * 0.3, base + dir * h * 0.8), Vector2(x + w / 2.0, base)])
		draw_colored_polygon(poly, color)
		# o pé de cada coluna vai até longe (não aparece a ponta solta quando a sala é alta)
		draw_rect(Rect2(x - w / 2.0, base - 2000.0 if from_top else base, w, 2000.0), color)
	if fog > 0.0:
		draw_rect(Rect2(0, 250, width, 300), Color(0.55, 0.7, 0.78, 0.04 * fog))
