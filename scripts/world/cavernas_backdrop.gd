extends Node2D
class_name CavernasBackdrop

## Fundo provisório das Cavernas de Cristal (desenhado em código, até as 6 camadas de arte chegarem):
## uma tela escura azulada e três camadas de parallax (cristais muito longe, colunas de rocha, cristais
## perto), com névoa fria. Mesmo papel do ruin_backdrop: o gerador põe na sala como "Backdrop".

## Névoa (o level_builder ajusta, como no RuinParallax).
@export_range(0.0, 1.5, 0.05) var fog_amount: float = 1.0

const REPEAT := 1600.0

func _ready() -> void:
	z_index = -100
	var sky := CanvasLayer.new()
	sky.layer = -10
	add_child(sky)
	var grad := Gradient.new()
	grad.set_color(0, Color(0.05, 0.07, 0.1))
	grad.set_color(1, Color(0.08, 0.12, 0.16))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	var rect := TextureRect.new()
	rect.texture = tex
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.add_child(rect)
	_layer(0.15, Color(0.14, 0.3, 0.34, 0.55), 7, 220.0, 11)
	_layer(0.35, Color(0.07, 0.09, 0.13), 5, 320.0, 23)
	_layer(0.6, Color(0.1, 0.22, 0.26, 0.8), 9, 140.0, 37)

## Uma camada que se repete na horizontal: `n` silhuetas de até `h` px, em `color`.
func _layer(scroll: float, color: Color, n: int, h: float, seed_value: int) -> void:
	var p := Parallax2D.new()
	p.scroll_scale = Vector2(scroll, scroll)
	p.repeat_size = Vector2(REPEAT, 0)
	p.repeat_times = 3
	add_child(p)
	var shapes := Node2D.new()
	shapes.set_script(load("res://scripts/world/cavernas_backdrop_layer.gd"))
	shapes.set("color", color)
	shapes.set("count", n)
	shapes.set("max_height", h)
	shapes.set("seed_value", seed_value)
	shapes.set("width", REPEAT)
	shapes.set("fog", fog_amount)
	p.add_child(shapes)
