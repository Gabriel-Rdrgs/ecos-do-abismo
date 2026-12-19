@tool
extends Node2D
class_name CavernasCrystalCluster

## Cristais de decoração: um tufo de prismas teal. Origem no chão (ou no teto, com `hanging`). Não colide.
## Com arte (tools/levels/cavernas/processar_cenario.py): no chão, `seed_value` sorteia pequeno, médio ou grande
## (sempre o mesmo para o mesmo seed) e o lado (espelhado ou não); pendurado, o cristal do teto.
## `color` diferente do teal padrão tinge a arte (o K8 usa um azul mais frio).
## `talk_texture`: segunda arte com o mesmo enquadramento, mostrada por cima com `talk` (0..1) — o cristal que fala
## (CavernasEchoCrystal) usa calado + falando.
## Sem arte (texturas vazias), o desenho antigo em código, dimensionado por `width` e `height`.

const DEFAULT_COLOR := Color(0.3, 0.8, 0.8)
const FLOOR_ART: Array[Texture2D] = [
	preload("res://assets/sprites/world/cavernas/cristal_pequeno.png"),
	preload("res://assets/sprites/world/cavernas/cristal_medio.png"),
	preload("res://assets/sprites/world/cavernas/cristal_grande.png"),
]
const HANG_ART: Texture2D = preload("res://assets/sprites/world/cavernas/cristal_pendurado.png")
const HANG_SINK := 14.0 # a rocha em cima do cristal pendurado entra no teto
const FLOOR_SINK := 3.0

@export var width: float = 48.0
@export var height: float = 56.0
@export var hanging: bool = false
@export var seed_value: int = 1
@export var color: Color = DEFAULT_COLOR
@export var use_art: bool = true
## Arte fixa (vazio = sorteada por `seed_value`). Desenhada com metade do tamanho, base no chão.
@export var texture: Texture2D
@export var talk_texture: Texture2D
@export_range(0.0, 1.0) var talk: float = 0.0:
	set(value):
		talk = value
		queue_redraw()

func _ready() -> void:
	queue_redraw()

func _art() -> Texture2D:
	if texture != null:
		return texture
	if not use_art:
		return null
	if hanging:
		return HANG_ART
	return FLOOR_ART[absi(seed_value) % FLOOR_ART.size()]

func _tint() -> Color:
	if color.is_equal_approx(DEFAULT_COLOR):
		return Color.WHITE
	# leva o teal da arte para a cor pedida, sem escurecer
	return Color(clampf(color.r / DEFAULT_COLOR.r * 0.6, 0.6, 1.3), clampf(color.g / DEFAULT_COLOR.g, 0.8, 1.2),
		clampf(color.b / DEFAULT_COLOR.b, 0.8, 1.3))

func _draw() -> void:
	var tex := _art()
	if tex == null:
		_draw_code()
		return
	var size := tex.get_size() * 0.5
	var flip := texture == null and absi(seed_value / 3) % 2 == 1
	var y := -HANG_SINK if hanging else -size.y + FLOOR_SINK
	var rect := Rect2(Vector2(-size.x / 2.0, y), size)
	if flip:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1, 1))
	draw_texture_rect(tex, rect, false, _tint())
	if talk_texture != null and talk > 0.0:
		draw_texture_rect(talk_texture, rect, false, Color(_tint(), talk))
	draw_set_transform(Vector2.ZERO)

func _draw_code() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var dir := 1.0 if hanging else -1.0
	draw_circle(Vector2(0, dir * height * 0.4), width * 0.7, Color(color, 0.08))
	var n := 3 + rng.randi() % 3
	for i in n:
		var x := rng.randf_range(-width / 2.0, width / 2.0)
		var hh := rng.randf_range(height * 0.4, height)
		var lean := rng.randf_range(-0.35, 0.35)
		var bw := rng.randf_range(6.0, 11.0)
		var tip := Vector2(x + lean * hh, dir * hh)
		var poly := PackedVector2Array([Vector2(x - bw, 0), Vector2(x - bw * 0.7, dir * hh * 0.8) + Vector2(lean * hh * 0.8, 0), tip,
			Vector2(x + bw * 0.7, dir * hh * 0.8) + Vector2(lean * hh * 0.8, 0), Vector2(x + bw, 0)])
		draw_colored_polygon(poly, Color(color.darkened(0.35), 0.95))
		draw_line(Vector2(x, 0), tip, Color(color.lightened(0.5), 0.7), 1.5)
