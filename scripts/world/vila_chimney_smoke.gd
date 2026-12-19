extends Node2D
class_name VilaChimneySmoke

## Fumaça suave saindo das chaminés das casas habitadas da Vila Cerrada.
## Reage ao VilaWindGust (Ventania) inclinando mais forte para a esquerda nas rajadas. Só visual.

@export var smoke_color: Color = Color(0.46, 0.44, 0.43, 0.48)
@export var puff_amount: int = 16
@export var lifetime: float = 3.8
@export var wind_drift: float = -20.0
@export var gust_drift: float = -76.0

var _particles: CPUParticles2D
var _wind: Node = null

func _ready() -> void:
	_particles = CPUParticles2D.new()
	_particles.name = "Fumaca"
	_particles.amount = puff_amount
	_particles.lifetime = lifetime
	_particles.preprocess = lifetime * 0.8
	_particles.local_coords = false
	_particles.texture = _soft_puff_texture()
	_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_particles.emission_sphere_radius = 4.5
	_particles.direction = Vector2(-0.35, -1.0).normalized()
	_particles.spread = 18.0
	_particles.initial_velocity_min = 14.0
	_particles.initial_velocity_max = 24.0
	_particles.gravity = Vector2(wind_drift, -10.0)
	_particles.scale_amount_min = 0.45
	_particles.scale_amount_max = 1.05
	_particles.scale_amount_curve = _growth_curve()
	_particles.color = smoke_color
	_particles.color_ramp = _fade_ramp()
	add_child(_particles)

	var root_room := get_tree().current_scene
	if root_room != null:
		_wind = root_room.find_child("Ventania", true, false)

func _process(delta: float) -> void:
	var gusting := _wind != null and bool(_wind.call("is_gusting"))
	var target_x := gust_drift if gusting else wind_drift
	_particles.gravity.x = lerpf(_particles.gravity.x, target_x, clampf(delta * 3.0, 0.0, 1.0))

func _soft_puff_texture() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.42), Color(1, 1, 1, 0.0)])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 24
	tex.height = 24
	return tex

func _fade_ramp() -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.18, 0.72, 1.0])
	g.colors = PackedColorArray([
		Color(1, 1, 1, 0.0),
		Color(1, 1, 1, 0.92),
		Color(1, 1, 1, 0.55),
		Color(1, 1, 1, 0.0),
	])
	return g

func _growth_curve() -> Curve:
	var c := Curve.new()
	c.add_point(Vector2(0.0, 0.45))
	c.add_point(Vector2(0.45, 0.85))
	c.add_point(Vector2(1.0, 1.35))
	return c
