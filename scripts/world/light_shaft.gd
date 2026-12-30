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
## Grãos de poeira flutuando dentro do facho (0 = nenhum). O Santuário liga; as Ruínas, não.
@export var dust: int = 0

var _time: float = 0.0

func _ready() -> void:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	if dust > 0:
		_add_dust()

## Poeira: grãos claros descendo devagar e balançando, só dentro do facho (somados como luz, como ele).
func _add_dust() -> void:
	var p := CPUParticles2D.new()
	p.name = "Poeira"
	p.texture = preload("res://assets/vfx/vfx_nevoa_rastro.png")
	p.use_parent_material = true
	p.amount = dust
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.position = Vector2(0, length * 0.45)
	p.emission_rect_extents = Vector2((top_width + bottom_width) * 0.18, length * 0.42)
	p.direction = Vector2(0, 1)
	p.spread = 180.0
	p.gravity = Vector2(0, 2.5)
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 5.0
	p.angle_max = 360.0
	p.angular_velocity_min = -20.0
	p.angular_velocity_max = 20.0
	p.scale_amount_min = 0.025
	p.scale_amount_max = 0.055
	p.color = Color(1.0, 0.95, 0.82, 0.75)
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 0))
	ramp.add_point(0.25, Color(1, 1, 1, 1))
	ramp.add_point(0.75, Color(1, 1, 1, 1))
	ramp.set_color(ramp.get_point_count() - 1, Color(1, 1, 1, 0))
	p.color_ramp = ramp
	add_child(p)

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
