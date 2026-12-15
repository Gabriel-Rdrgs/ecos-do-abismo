@tool
extends Node2D
class_name LightShaft

## Facho de luz descendo de uma rachadura do teto (só visual). Desenha um trapézio que vai do
## brilho no alto ao transparente embaixo, somado como luz, e "respira" devagar.
## A origem do nó é o meio do topo do facho.

@export var top_width: float = 90.0
@export var bottom_width: float = 220.0
@export var length: float = 340.0
@export var color: Color = Color(0.85, 0.9, 0.86, 0.22)
## Quanto o brilho oscila (0 = parado) e a velocidade (ciclos por segundo).
@export var breathe: float = 0.25
@export var breathe_speed: float = 0.15

var _time: float = 0.0

func _ready() -> void:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat

func _process(delta: float) -> void:
	_time += delta
	modulate.a = 1.0 + breathe * sin(_time * breathe_speed * TAU)
	queue_redraw()

func _draw() -> void:
	# seis faixas lado a lado: o meio mais forte, as bordas somem (sem quina dura)
	var bands := 6
	for i in bands:
		var a0 := float(i) / bands
		var a1 := float(i + 1) / bands
		var edge := 1.0 - absf((a0 + a1) - 1.0) # 0 nas bordas, 1 no meio
		var top_l := lerpf(-top_width / 2.0, top_width / 2.0, a0)
		var top_r := lerpf(-top_width / 2.0, top_width / 2.0, a1)
		var bot_l := lerpf(-bottom_width / 2.0, bottom_width / 2.0, a0) + sin(_time * 0.3) * 6.0
		var bot_r := lerpf(-bottom_width / 2.0, bottom_width / 2.0, a1) + sin(_time * 0.3) * 6.0
		var c_top := Color(color, color.a * edge)
		var c_bot := Color(color, 0.0)
		draw_polygon(PackedVector2Array([Vector2(top_l, 0), Vector2(top_r, 0), Vector2(bot_r, length), Vector2(bot_l, length)]),
			PackedColorArray([c_top, c_top, c_bot, c_bot]))
