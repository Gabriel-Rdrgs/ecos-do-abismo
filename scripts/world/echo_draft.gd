extends Node2D
class_name EchoDraft

## Sopro do Eco (só visual): a marca de uma passagem que dá para SUBIR. Uma coluna de fagulhas teal sobe
## pelo poço — o eco dos Vagantes que subiram antes — com um brilho fraco somado como luz. Quedas sem volta
## não têm sopro (só cinza caindo): dá para saber de olhar.
## Quando o player entra na coluna, solta uma rajada de fagulhas em volta dele (a "estela" da subida).
## A origem é o meio do pé da coluna; ela sobe `height` px. Area2D filha (Mask 1) criada em código.

@export var width: float = 112.0
@export var height: float = 320.0

const TEAL := Color(0.45, 0.95, 0.88)

var _burst: CPUParticles2D

func _ready() -> void:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat # o brilho do _draw também soma como luz
	var motes := _particles(28, 3.0)
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(width / 2.0 - 8.0, 4.0)
	motes.direction = Vector2.UP
	motes.spread = 6.0
	motes.initial_velocity_min = height / 3.2
	motes.initial_velocity_max = height / 2.6
	motes.emitting = true
	add_child(motes)
	_burst = _particles(24, 0.7)
	_burst.one_shot = true
	_burst.explosiveness = 0.9
	_burst.direction = Vector2.UP
	_burst.spread = 35.0
	_burst.initial_velocity_min = 80.0
	_burst.initial_velocity_max = 160.0
	add_child(_burst)
	var zone := Area2D.new()
	zone.collision_layer = 0
	zone.collision_mask = 1
	zone.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width, height)
	shape.shape = rect
	shape.position = Vector2(0, -height / 2.0)
	zone.add_child(shape)
	add_child(zone)
	zone.body_entered.connect(_on_body_entered)

func _particles(amount: int, lifetime: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = preload("res://assets/vfx/vfx_nevoa_rastro.png")
	p.amount = amount
	p.lifetime = lifetime
	p.gravity = Vector2.ZERO
	p.use_parent_material = true # soma como luz, como a coluna
	p.angle_max = 360.0
	p.scale_amount_min = 0.03
	p.scale_amount_max = 0.075
	var fade := Gradient.new()
	fade.set_color(0, Color(TEAL, 0.0))
	fade.set_color(1, Color(TEAL, 0.0))
	fade.add_point(0.2, Color(TEAL, 0.8))
	p.color_ramp = fade
	return p

func _on_body_entered(body: Node2D) -> void:
	if body is Player and (body as Player).velocity.y < 0.0:
		_burst.global_position = body.global_position
		_burst.restart()

func _draw() -> void:
	# brilho fraco da coluna: mais forte no meio, some nas bordas e no alto
	var bands := 4
	for i in bands:
		var a0 := float(i) / bands
		var a1 := float(i + 1) / bands
		var edge := 1.0 - absf((a0 + a1) - 1.0)
		var x0 := lerpf(-width / 2.0, width / 2.0, a0)
		var x1 := lerpf(-width / 2.0, width / 2.0, a1)
		var low := Color(TEAL, 0.10 * edge)
		var high := Color(TEAL, 0.0)
		draw_polygon(PackedVector2Array([Vector2(x0, 0), Vector2(x1, 0), Vector2(x1, -height), Vector2(x0, -height)]),
			PackedColorArray([low, low, high, high]))
