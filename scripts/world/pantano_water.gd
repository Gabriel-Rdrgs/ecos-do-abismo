extends Node2D
class_name PantanoWater

## Água rasa do Pântano (`w` no mapa): só desenho, não atrapalha nem machuca. Lâmina de água turva por cima do
## chão, com reflexo que se mexe. A origem é o canto de baixo à esquerda, em cima do chão. Arte provisória.

const TILE := 32.0
const WATER := Color(0.32, 0.4, 0.3, 0.55)
const SHINE := Color(0.75, 0.82, 0.68, 0.35)

@export_range(1, 80) var width_tiles: int = 4
## Altura da lâmina de água (px).
@export var depth: float = 10.0

var _time: float = 0.0
var _splash_cd: float = 0.0
var _was_in_water: bool = false

func _process(delta: float) -> void:
	_time += delta
	_splash_cd = maxf(_splash_cd - delta, 0.0)
	_check_player_splash()
	queue_redraw()

func _check_player_splash() -> void:
	var player := GameManager.current_player()
	if player == null or player.is_dead:
		_was_in_water = false
		return
	var local := to_local(player.global_position + Vector2(0.0, 26.0))
	var w := width_tiles * TILE
	var inside := local.x >= 4.0 and local.x <= w - 4.0 and local.y >= -depth - 14.0 and local.y <= 14.0
	if inside:
		var moving := absf(player.velocity.x) > 45.0
		if (not _was_in_water and absf(player.velocity.y) > 40.0) or (moving and _splash_cd <= 0.0):
			_spawn_splash(Vector2(local.x, -depth * 0.5), 10 if not _was_in_water else 5)
			_splash_cd = 0.22
	_was_in_water = inside

func _spawn_splash(at: Vector2, count: int) -> void:
	AudioManager.play(&"pantano_agua_passo", global_position + at)
	var p := CPUParticles2D.new()
	p.texture = preload("res://assets/vfx/vfx_nevoa_rastro.png")
	p.position = at
	p.z_index = 3
	p.one_shot = true
	p.explosiveness = 0.85
	p.amount = count
	p.lifetime = 0.35
	p.direction = Vector2.UP
	p.spread = 58.0
	p.initial_velocity_min = 38.0
	p.initial_velocity_max = 92.0
	p.gravity = Vector2(0.0, 260.0)
	p.angle_max = 360.0
	p.scale_amount_min = 0.03
	p.scale_amount_max = 0.065
	p.color = Color(0.72, 0.84, 0.68, 0.78)
	add_child(p)
	p.emitting = true
	get_tree().create_timer(0.45, false).timeout.connect(func() -> void: if is_instance_valid(p): p.queue_free())

func _draw() -> void:
	var w := width_tiles * TILE
	# lâmina turva: mais clara na superfície, some nas duas pontas (encosta no capim sem quina)
	var top := Color(0.42, 0.5, 0.38, 0.6)
	var bottom := Color(0.2, 0.26, 0.18, 0.75)
	var clear_top := Color(top, 0.0)
	var clear_bottom := Color(bottom, 0.0)
	var fade := minf(10.0, w * 0.25)
	var y0 := -depth
	var y1 := 3.0
	var xs := [0.0, fade, w - fade, w]
	var tops := [clear_top, top, top, clear_top]
	var bottoms := [clear_bottom, bottom, bottom, clear_bottom]
	for i in 3:
		draw_polygon(PackedVector2Array([Vector2(xs[i], y0), Vector2(xs[i + 1], y0), Vector2(xs[i + 1], y1), Vector2(xs[i], y1)]),
			PackedColorArray([tops[i], tops[i + 1], bottoms[i + 1], bottoms[i]]))
	# reflexos que andam devagar
	var x := 8.0
	while x < w - 8.0:
		var a := 0.5 + 0.5 * sin(_time * 1.5 + x * 0.09)
		var len := 6.0 + 6.0 * a
		draw_line(Vector2(x, y0 + 1.5), Vector2(x + len, y0 + 1.5), Color(SHINE, SHINE.a * a), 1.0)
		x += 22.0
