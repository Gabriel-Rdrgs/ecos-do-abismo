extends Node2D
class_name ParrySpark

## Faísca do parry: um clarão branco-dourado com raios que se abrem e somem (desenhado em código,
## sem textura). Toca uma vez ao entrar na cena e se apaga sozinha (tween).
## Também é o brilho laranja de "golpe que não dá para aparar" (cores trocadas antes de entrar na cena).

const ORANGE_CORE := Color(1.0, 0.78, 0.45)
const ORANGE_RAY := Color(1.0, 0.45, 0.12)

@export var core_color: Color = Color(1.0, 0.97, 0.86)
@export var ray_color: Color = Color(1.0, 0.84, 0.45)

@export var rays: int = 9
@export var length: float = 26.0
@export var duration: float = 0.28

var _t: float = 0.0 # 0..1 ao longo da animação
var _angles: Array[float] = []
var _lengths: Array[float] = []

func _ready() -> void:
	for i in rays:
		_angles.append(TAU * i / rays + randf_range(-0.25, 0.25))
		_lengths.append(length * randf_range(0.55, 1.0))
	var tween := create_tween()
	tween.tween_method(_set_t, 0.0, 1.0, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(queue_free)

func _set_t(value: float) -> void:
	_t = value
	queue_redraw()

func _draw() -> void:
	var fade := 1.0 - _t
	draw_circle(Vector2.ZERO, 9.0 * (1.0 - _t * 0.6), Color(core_color, fade))
	for i in rays:
		var dir := Vector2.from_angle(_angles[i])
		var inner := dir * _lengths[i] * _t * 0.55
		var outer := dir * _lengths[i] * (0.35 + _t * 0.65)
		draw_line(inner, outer, Color(ray_color, fade), 2.0 * fade + 0.5)
