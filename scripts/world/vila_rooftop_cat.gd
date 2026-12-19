extends Node2D
class_name VilaRooftopCat

## Gato de telhado na Vila Cerrada (V2): sentado observando a rua com olhos âmbar.
## Acompanha o jogador com o olhar; se o jogador subir até perto dele, dá um pulo gracioso e some atrás do telhado.

@export var flee_distance: float = 92.0

const TEX_PATH := "res://assets/sprites/world/vila/gato_telhado.png"

var _tex: Texture2D = null
var _time: float = 0.0
var _facing: float = -1.0
var _fleeing: bool = false
var _flee_t: float = 0.0
var _cat_offset: Vector2 = Vector2.ZERO
var _alpha: float = 1.0

func _ready() -> void:
	if ResourceLoader.exists(TEX_PATH):
		_tex = load(TEX_PATH)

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
				AudioManager.play(&"jump", global_position, -6.0, &"SFXSeco")
		queue_redraw()
	else:
		_flee_t += delta
		var p := clampf(_flee_t / 0.55, 0.0, 1.0)
		_cat_offset = Vector2(-_facing * 42.0 * p, -sin(p * PI) * 28.0 + p * 14.0)
		_alpha = clampf(1.0 - maxf(0.0, (p - 0.55) / 0.45), 0.0, 1.0)
		queue_redraw()
		if p >= 1.0:
			set_process(false)

func _draw() -> void:
	if _alpha <= 0.01 or _tex == null:
		return
	var sz := _tex.get_size() * 0.52
	var breath := 1.0 + 0.025 * sin(_time * 2.1)
	var draw_w := sz.x * _facing
	var draw_h := sz.y * breath
	var pos := _cat_offset + Vector2(-draw_w * 0.5, -draw_h + 2.0)
	draw_texture_rect(_tex, Rect2(pos, Vector2(draw_w, draw_h)), false, Color(1.0, 1.0, 1.0, _alpha))
