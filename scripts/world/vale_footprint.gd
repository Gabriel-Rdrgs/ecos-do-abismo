extends Area2D
class_name ValeFootprint

## Pegada do Colosso Veloz: a regra do Vale (a Passada; proposta_vale.md, seção 2). Quem pisa CHAMA a corrida:
##   1. TREMOR (`tremor_time`): o chão treme, poeira onde vai cair pedra. É o aviso.
##   2. PASSADA: um gigante de luz cruza o fundo (ValeGiantRun). Se houver `stone_from`, uma pedra cai dali e rola.
##   3. ESTEIRA (`wake_time`): o vento empurra. O dash para o lado da corrida vai mais longe (PlayerDash.set_wake),
##      até `wake_tiles` à frente da pegada.
##   4. A pegada descansa (`rest_time`) e volta a valer.
## Com o Veloz vencido (BOSS_FLAG) ela fica apagada. A origem do nó fica no topo do chão, no meio da pegada.

signal called
signal wake_started
signal wake_ended

enum Phase { READY, TREMOR, WAKE, REST, SPENT }

const BOSS_FLAG := "colosso_veloz_vencido"
const TILE := 32.0
## Folga atrás da pegada em que a esteira ainda empurra (px).
const WAKE_BACK := 64.0
const LIGHT := Color(0.42, 0.93, 0.87)

@export_enum("Esquerda:-1", "Direita:1") var run_direction: int = 1
@export var width: float = 112.0
@export var tremor_time: float = 1.0
@export var wake_time: float = 3.0
@export var rest_time: float = 1.5
@export var wake_tiles: float = 20.0
## De onde cai a pedra que rola (espaço da sala). ZERO = esta pegada não derruba nada.
@export var stone_from: Vector2 = Vector2.ZERO

var phase: Phase = Phase.READY
var _timer: Timer
var _glow: float = 0.25: # 0 apagada, 0,25 dormindo, 1 acesa
	set(value):
		_glow = value
		queue_redraw()
var _wind: CPUParticles2D

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	z_index = 1 # por cima do chão
	add_to_group(&"vale_pegada") # o capim (ValeGrass) escuta
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width - 24.0, 16.0)
	shape.shape = rect
	shape.position = Vector2(0, -8.0)
	add_child(shape)
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer_timeout)
	add_child(_timer)
	_wind = _make_wind()
	add_child(_wind)
	if GameManager.has_flag(BOSS_FLAG):
		phase = Phase.SPENT
		_glow = 0.0

func _physics_process(_delta: float) -> void:
	match phase:
		Phase.READY:
			for body in get_overlapping_bodies():
				if body is Player and (body as Player).is_on_floor():
					_call_run()
					break
		Phase.WAKE:
			var player := GameManager.current_player()
			if player != null and in_wake(player.global_position):
				player.dash.set_wake(run_direction)
			var cam := get_viewport().get_camera_2d()
			if cam != null:
				_wind.global_position = cam.get_screen_center_position() - Vector2(run_direction * 460.0, 0)

## Este ponto está no trecho empurrado pela esteira?
func in_wake(point: Vector2) -> bool:
	var ahead := (point.x - global_position.x) * run_direction
	return ahead >= -WAKE_BACK and ahead <= wake_tiles * TILE

func _call_run() -> void:
	phase = Phase.TREMOR
	_timer.start(tremor_time)
	create_tween().tween_property(self, "_glow", 1.0, 0.25)
	AudioManager.play(&"vale_pegada", global_position)
	AudioManager.play(&"vale_tremor")
	GameFeel.shake(1.6, tremor_time * 1.6)
	if stone_from != Vector2.ZERO:
		ValeRollingStone.dust(get_parent(), stone_from, 30, tremor_time)
	called.emit()

func _on_timer_timeout() -> void:
	match phase:
		Phase.TREMOR:
			_start_wake()
		Phase.WAKE:
			phase = Phase.REST
			_wind.emitting = false
			create_tween().tween_property(self, "_glow", 0.0, 0.5)
			_timer.start(rest_time)
			wake_ended.emit()
		Phase.REST:
			phase = Phase.READY
			create_tween().tween_property(self, "_glow", 0.25, 0.6)

func _start_wake() -> void:
	phase = Phase.WAKE
	_timer.start(wake_time)
	_wind.emitting = true
	ValeGiantRun.spawn(_room(), run_direction, global_position.y)
	AudioManager.play(&"vale_esteira")
	if stone_from != Vector2.ZERO:
		ValeRollingStone.spawn(get_parent(), stone_from, run_direction)
	wake_started.emit()

func _room() -> Node:
	return owner if owner != null else get_parent()

## Provisório (VP1): a marca rasa no chão, com o calcanhar e os cinco dedos do lado da corrida.
func _draw() -> void:
	var stone := Color(0.16, 0.19, 0.18, 0.85)
	var light := Color(LIGHT, 0.18 + 0.72 * _glow) if _glow > 0.0 else Color(0.3, 0.34, 0.33, 0.6)
	var d := float(run_direction)
	var parts := [[-d * width * 0.36, 17.0], [-d * width * 0.1, 24.0], [d * width * 0.16, 20.0]]
	for i in 5:
		parts.append([d * width * (0.33 + 0.045 * i), 4.6 - 0.5 * i])
	for part: Array in parts:
		_dent(part[0], part[1], 6.0, stone)
	for part: Array in parts:
		_dent(part[0], part[1] * 0.8, 3.2, light)

## Meia-lua virada para baixo, rente ao chão.
func _dent(x: float, half: float, depth: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 9:
		var a := PI * i / 8.0
		points.append(Vector2(x + cos(a) * half, sin(a) * depth))
	draw_colored_polygon(points, color)

## O vento da esteira: riscos claros atravessando a tela.
func _make_wind() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.emitting = false
	p.amount = 46
	p.lifetime = 0.9
	p.local_coords = false
	p.z_index = 6
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(120, 210)
	p.direction = Vector2(run_direction, 0)
	p.spread = 2.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 900.0
	p.initial_velocity_max = 1300.0
	var streak := GradientTexture2D.new()
	streak.width = 64
	streak.height = 2
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0)])
	g.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	streak.gradient = g
	p.texture = streak
	p.color = Color(0.86, 0.96, 0.93, 0.5)
	return p
