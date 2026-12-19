extends Node2D
class_name VilaRooftopCat

## Gato de telhado na Vila Cerrada (V2): sentado observando a rua com olhos âmbar.
## Acompanha o jogador com o olhar; se o jogador subir até perto dele, dá um pulo gracioso e some atrás do telhado.

@export var flee_distance: float = 92.0

const FUR_DARK := Color(0.14, 0.13, 0.16)
const FUR_MID := Color(0.22, 0.21, 0.25)
const EYE_COLOR := Color(0.96, 0.74, 0.30)

var _time: float = 0.0
var _facing: float = -1.0
var _blink: float = 0.0
var _fleeing: bool = false
var _flee_t: float = 0.0
var _cat_offset: Vector2 = Vector2.ZERO
var _alpha: float = 1.0

func _process(delta: float) -> void:
	_time += delta
	var player := GameManager.current_player()
	if not _fleeing:
		if player != null:
			var dx := player.global_position.x - global_position.x
			if absf(dx) > 8.0:
				_facing = 1.0 if dx > 0.0 else -1.0
			if global_position.distance_to(player.global_position) <= flee_distance:
				_fleeing = true
				_flee_t = 0.0
		var b_cycle := fmod(_time, 4.6)
		_blink = 1.0 if (b_cycle > 4.35 and b_cycle < 4.52) else 0.0
		queue_redraw()
	else:
		_flee_t += delta
		var p := clampf(_flee_t / 0.55, 0.0, 1.0)
		# Pulo em parábola para trás do telhado
		_cat_offset = Vector2(-_facing * 42.0 * p, -sin(p * PI) * 28.0 + p * 14.0)
		_alpha = clampf(1.0 - maxf(0.0, (p - 0.55) / 0.45), 0.0, 1.0)
		queue_redraw()
		if p >= 1.0:
			set_process(false)

func _draw() -> void:
	if _alpha <= 0.01:
		return
	var o := _cat_offset
	var f := _facing
	var dark := Color(FUR_DARK, _alpha)
	var mid := Color(FUR_MID, _alpha)
	var eye := Color(EYE_COLOR, _alpha)

	# Cauda curvada balançando devagar
	var tail_sway := sin(_time * 2.2) * 3.5
	var tail := PackedVector2Array([
		o + Vector2(-6.5 * f, -3.0),
		o + Vector2(-12.0 * f, -6.5 + tail_sway * 0.4),
		o + Vector2(-14.5 * f, -13.5 + tail_sway),
	])
	draw_polyline(tail, dark, 2.6, true)

	# Corpo sentado
	draw_colored_polygon(PackedVector2Array([
		o + Vector2(-7.0 * f, 0.0),
		o + Vector2(-6.0 * f, -12.0),
		o + Vector2(2.0 * f, -14.0),
		o + Vector2(6.5 * f, -3.0),
		o + Vector2(5.5 * f, 0.0),
	]), dark)
	# Brilho sutil no dorso
	draw_line(o + Vector2(-4.5 * f, -10.5), o + Vector2(1.5 * f, -12.2), mid, 1.6, true)

	# Cabeça + orelhas pontudas
	var head := o + Vector2(3.5 * f, -16.5)
	draw_circle(head, 5.2, dark)
	draw_colored_polygon(PackedVector2Array([
		head + Vector2(-3.2 * f, -3.0),
		head + Vector2(-4.2 * f, -8.5),
		head + Vector2(-0.5 * f, -4.5),
	]), dark)
	draw_colored_polygon(PackedVector2Array([
		head + Vector2(0.8 * f, -4.5),
		head + Vector2(3.6 * f, -8.5),
		head + Vector2(4.2 * f, -2.5),
	]), dark)

	# Olhos âmbar que acompanham o jogador e piscam de leve
	if _blink < 0.5:
		draw_circle(head + Vector2(1.2 * f, -0.6), 1.15, eye)
		draw_circle(head + Vector2(3.6 * f, -0.6), 1.15, eye)
