extends Node2D
class_name ValeRib

## Uma costela de Colosso desenhada com a pedra do Vale (PROVISÓRIO até a PA1 e a PA2, prompts_arte_vale.md).
## Deitada ao longo do x, com a origem na ponta esquerda. `flat_top`: em cima é reta, para se andar; sem ele, ela é curva
## e afina na ponta (as costelas do Cerco, giradas 90 graus).

const STONE: Texture2D = preload("res://assets/tilesets/vale/vale_tira.png")
const STEPS := 28
const OUTLINE := Color(0.13, 0.14, 0.14)
## Parte da textura com pedra lisa e rachada (linhas 1 e 2 da tira), em fração da altura.
const V_FROM := 0.18
const V_TO := 0.48

@export var length: float = 460.0
@export var thickness: float = 46.0
@export var bend: float = 14.0
@export var flat_top: bool = true
@export var tint: Color = Color(0.93, 0.93, 0.9)

func _ready() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED

func _draw() -> void:
	var top := PackedVector2Array()
	var bottom := PackedVector2Array()
	for i in STEPS + 1:
		var t := float(i) / STEPS
		var chip := 1.5 * sin(t * 37.0) + 1.0 * sin(t * 83.0)
		if flat_top:
			top.append(Vector2(t * length, 0.0))
			bottom.append(Vector2(t * length, thickness * (0.45 + 0.55 * sin(PI * t)) + chip))
		else:
			var middle := bend * sin(PI * t)
			var half := thickness * 0.5 * (1.0 if t < 0.55 else lerpf(1.0, 0.22, (t - 0.55) / 0.45))
			top.append(Vector2(t * length, middle - half + chip))
			bottom.append(Vector2(t * length, middle + half - chip))
	for i in STEPS: # em fatias: um polígono só, com as rachaduras, às vezes não triangula
		var quad := PackedVector2Array([top[i], top[i + 1], bottom[i + 1], bottom[i]])
		var uv := PackedVector2Array()
		for p: Vector2 in quad:
			uv.append(Vector2(p.x * 2.0 / STONE.get_width(), lerpf(V_FROM, V_TO, clampf(p.y / thickness + (0.0 if flat_top else 0.5), 0.0, 1.0))))
		draw_polygon(quad, PackedColorArray([tint, tint, tint.darkened(0.42), tint.darkened(0.42)]), uv, STONE)
	bottom.reverse()
	var edge := top.duplicate()
	edge.append_array(bottom)
	edge.append(top[0])
	draw_polyline(edge, OUTLINE, 2.0, true)
	if flat_top:
		draw_line(top[0] + Vector2(3, 2), top[STEPS] + Vector2(-3, 2), Color(1, 1, 0.94, 0.35), 1.5)
