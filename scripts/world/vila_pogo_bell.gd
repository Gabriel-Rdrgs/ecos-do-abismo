extends Node2D
class_name VilaPogoBell

## Sino/braseiro de ferro suspenso por corrente sobre os vãos da Ponte Partida (V5).
## Alvo de pogo (HurtBox na Layer 8, grupo "pogo_obstacle"): ao golpear para baixo, o jogador quica,
## recupera o dash no ar e o sino balança tocando com um brilho quente.

@export var chain_height: float = 240.0
@export var hit_size: Vector2 = Vector2(54.0, 48.0)

const TEX_PATH := "res://assets/sprites/world/vila/sino_pogo_ponte.png"
const IRON_DARK := Color(0.14, 0.13, 0.15)
const IRON_RIM := Color(0.44, 0.40, 0.36)
const EMBER := Color(1.0, 0.66, 0.26)

var _tex: Texture2D = null
var _hurt_box: HurtBox
var _swing_angle: float = 0.0
var _swing_vel: float = 0.0
var _flash: float = 0.0
var _time: float = 0.0

func _ready() -> void:
	if ResourceLoader.exists(TEX_PATH):
		_tex = load(TEX_PATH)
	_time = fmod(absf(global_position.x) * 0.023, TAU)
	_hurt_box = HurtBox.new()
	_hurt_box.name = "HurtBox"
	_hurt_box.collision_layer = 8
	_hurt_box.collision_mask = 0
	_hurt_box.monitoring = false
	_hurt_box.add_to_group(&"pogo_obstacle")
	_hurt_box.add_to_group(&"bell")
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = hit_size
	shape.shape = box
	_hurt_box.add_child(shape)
	add_child(_hurt_box)
	_hurt_box.hurt.connect(_on_hurt)

func _on_hurt(_amount: int, source_position: Vector2) -> void:
	var dir := 1.0 if source_position.x < global_position.x else -1.0
	_swing_vel = clampf(_swing_vel + dir * 4.2, -5.5, 5.5)
	_flash = 1.0
	AudioManager.play(&"sineta", global_position, -2.0)

func _process(delta: float) -> void:
	_time += delta
	# Pêndulo amortecido + leve balanço do vento
	var wind_target := sin(_time * 1.4) * 0.035
	var accel := (_swing_angle - wind_target) * -18.0 - _swing_vel * 3.2
	_swing_vel += accel * delta
	_swing_angle += _swing_vel * delta
	_flash = maxf(0.0, _flash - delta * 2.8)
	queue_redraw()

func _draw() -> void:
	var pivot := Vector2(0.0, -chain_height)
	var bell_pos := pivot + Vector2(sin(_swing_angle), cos(_swing_angle)) * chain_height
	var links := int(chain_height / 14.0)
	for i in range(links):
		var t0 := float(i) / float(maxi(links, 1))
		var t1 := float(i + 1) / float(maxi(links, 1))
		var p0 := pivot.lerp(bell_pos + Vector2(0.0, -20.0), t0)
		var p1 := pivot.lerp(bell_pos + Vector2(0.0, -20.0), t1)
		draw_line(p0, p1, IRON_DARK, 3.6, true)
		if i % 2 == 0:
			draw_line(p0, p1, IRON_RIM, 1.4, true)

	# Halo quente suave indicando alvo de pogo interativo
	var glow_a := 0.18 + 0.05 * sin(_time * 3.2) + 0.30 * _flash
	draw_circle(bell_pos + Vector2(0.0, 4.0), 28.0 + 8.0 * _flash, Color(EMBER, glow_a))

	if _tex != null:
		var sz := _tex.get_size() * 0.52
		var tint := Color.WHITE.lerp(Color(1.35, 1.15, 0.85), _flash)
		draw_set_transform(bell_pos, -_swing_angle * 1.6, Vector2.ONE)
		draw_texture_rect(_tex, Rect2(-sz * 0.5, sz), false, tint)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
