extends Node2D
class_name SantuarioFireflies

## Vagalumes de eco: pontinhos teal e dourados que vagam devagar numa área e piscam, nos cantos
## sombreados do Santuário (colunata da Passagem, fundo da Fenda, sob os arcos da Praça).
## Leves de propósito: poucos pontos desenhados em _draw (sem um nó por vagalume), aditivos.

@export var area := Vector2(300, 120)
@export var count := 10
@export var speed := 14.0

const COLORS: Array[Color] = [Color(0.5, 0.95, 0.85), Color(0.95, 0.82, 0.5)]

var _pos: PackedVector2Array = []
var _vel: PackedVector2Array = []
var _phase: PackedFloat32Array = []
var _rate: PackedFloat32Array = []
var _t := 0.0

func _ready() -> void:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = m
	for i in count:
		_pos.append(Vector2(randf_range(-area.x, area.x), randf_range(-area.y, area.y)) * 0.5)
		_vel.append(Vector2.from_angle(randf() * TAU) * speed)
		_phase.append(randf() * TAU)
		_rate.append(randf_range(0.6, 1.4))
	visibility_changed.connect(func() -> void: set_process(is_visible_in_tree()))

func _process(delta: float) -> void:
	_t += delta
	var half := area * 0.5
	for i in count:
		# vira devagar (passeio aleatório) e volta para dentro da área perto da borda
		var v := _vel[i].rotated(randf_range(-1.6, 1.6) * delta)
		if absf(_pos[i].x) > half.x:
			v.x = -signf(_pos[i].x) * absf(v.x)
		if absf(_pos[i].y) > half.y:
			v.y = -signf(_pos[i].y) * absf(v.y)
		_vel[i] = v
		_pos[i] += v * delta + Vector2(0, sin(_t * 1.7 + _phase[i]) * 4.0 * delta)
	queue_redraw()

func _draw() -> void:
	for i in count:
		var blink := clampf(sin(_t * _rate[i] * 1.6 + _phase[i]) * 0.8 + 0.4, 0.0, 1.0)
		if blink <= 0.0:
			continue
		var c := COLORS[i % COLORS.size()]
		draw_circle(_pos[i], 6.0, Color(c, 0.12 * blink))
		draw_circle(_pos[i], 2.6, Color(c, 0.35 * blink))
		draw_circle(_pos[i], 1.2, Color(1, 1, 0.95, 0.9 * blink))
