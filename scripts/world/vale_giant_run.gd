extends Node2D
class_name ValeGiantRun

## O eco do Colosso Veloz atravessando o fundo (a Passada do Vale): só visual e som. Cruza a tela em `cross_time`
## segundos, atrás do terreno, com três passos que tremem a câmera, e some.
## PROVISÓRIO: a silhueta é desenhada em código (coxa, canela, tronco, manto). Quando chegarem as tiras VZ2 e VZ3,
## elas entram no lugar do _draw; o resto fica.

const LIGHT := Color(0.62, 0.95, 0.91)
const HEIGHT := 380.0
const BODY_SCALE := 0.86 # cabe na tela com a cabeça
const STRIDE := 2.0 * PI / 0.62 # uma volta do ciclo (dois passos) a cada 0,62 s
const GHOST_ALPHA: Array[float] = [0.42, 0.16, 0.08]

@export var run_direction: int = 1
@export var cross_time: float = 1.7

var _time: float = 0.0
var _steps: int = 0
var _groups: Array[CanvasGroup] = []
var _canvas: Node2D # onde as peças do corpo são desenhadas

static func spawn(room: Node, direction: int, floor_y: float) -> ValeGiantRun:
	var giant := ValeGiantRun.new()
	giant.run_direction = direction
	giant.position.y = floor_y + 26.0 # os pés pisam atrás do chão
	room.add_child(giant)
	var backdrop := room.get_node_or_null("Backdrop")
	if backdrop != null:
		room.move_child(giant, backdrop.get_index() + 1) # na frente do fundo, atrás de todo o resto
	return giant

## Cada rastro é um CanvasGroup: o corpo é desenhado opaco e só o grupo é transparente (as juntas não aparecem).
func _ready() -> void:
	scale = Vector2(run_direction, 1.0) * BODY_SCALE
	for ghost: int in [2, 1, 0]:
		var group := CanvasGroup.new()
		group.self_modulate.a = 0.0
		var body := Node2D.new()
		body.position.x = -52.0 * ghost
		body.draw.connect(_draw_runner.bind(body, ghost))
		group.add_child(body)
		add_child(group)
		_groups.append(group)
	_place()

func _process(delta: float) -> void:
	_time += delta
	if _time >= cross_time:
		queue_free()
		return
	_place()
	if _steps < 3 and _time >= cross_time * (0.22 + 0.26 * _steps):
		_steps += 1
		GameFeel.shake(4.5, 0.3)
		AudioManager.play(&"vale_passo")
	var fade := clampf(sin(PI * _time / cross_time) * 2.2, 0.0, 1.0)
	for i in _groups.size():
		_groups[i].self_modulate.a = fade * GHOST_ALPHA[2 - i]
		(_groups[i].get_child(0) as CanvasItem).queue_redraw()

func _place() -> void:
	var cam := get_viewport().get_camera_2d()
	var half := 384.0 + 190.0 # meia tela (zoom 1,5) + o corpo dele
	var center := cam.get_screen_center_position().x if cam != null else 0.0
	global_position.x = center + run_direction * lerpf(-half, half, _time / cross_time)

func _draw_runner(body: Node2D, ghost: int) -> void:
	_canvas = body
	_runner(Vector2.ZERO, (_time - ghost * 0.05) * STRIDE, LIGHT)

## Um corredor com o corpo inclinado; o chão é y = 0.
func _runner(at: Vector2, phase: float, color: Color) -> void:
	var bob := absf(sin(phase)) * 14.0
	var hip := at + Vector2(0, -HEIGHT * 0.46 - bob)
	var neck := hip + Vector2(62, -128)
	_leg(hip, phase + PI, color.darkened(0.15))
	_arm(neck + Vector2(-8, 22), phase, color.darkened(0.15))
	# manto puxado para trás e tronco
	var flap := sin(phase * 2.0) * 10.0
	_canvas.draw_colored_polygon(PackedVector2Array([neck + Vector2(18, 4), hip + Vector2(34, 18), hip + Vector2(-34, 66 + flap),
		hip + Vector2(-128, 34 - flap), hip + Vector2(-58, -28), neck + Vector2(-34, 4)]), color)
	# cabeça e trança
	_canvas.draw_circle(neck + Vector2(26, -26), 25.0, color)
	_canvas.draw_colored_polygon(PackedVector2Array([neck + Vector2(16, -44), neck + Vector2(-44, -30 + flap), neck + Vector2(-86, -8 - flap),
		neck + Vector2(-40, -18), neck + Vector2(6, -14)]), color)
	_leg(hip, phase, color)
	_arm(neck + Vector2(4, 24), phase + PI, color)

func _leg(hip: Vector2, phase: float, color: Color) -> void:
	var thigh := 0.25 + sin(phase) * 0.85
	var bend := 0.35 + maxf(0.0, -cos(phase)) * 1.25
	var knee := hip + Vector2(sin(thigh), cos(thigh)) * 92.0
	var shin := thigh - bend
	var foot := knee + Vector2(sin(shin), cos(shin)) * 88.0
	_limb(hip, knee, 25.0, 17.0, color)
	_limb(knee, foot, 17.0, 9.0, color)
	_limb(foot, foot + Vector2(cos(shin), -sin(shin)) * 30.0, 9.0, 5.0, color)

func _arm(shoulder: Vector2, phase: float, color: Color) -> void:
	var a := sin(phase) * 0.9
	var elbow := shoulder + Vector2(sin(a), cos(a)) * 62.0
	var hand := elbow + Vector2(sin(a + 1.5), cos(a + 1.5)) * 54.0
	_limb(shoulder, elbow, 15.0, 11.0, color)
	_limb(elbow, hand, 11.0, 7.0, color)

## Membro: um trapézio com as pontas redondas.
func _limb(a: Vector2, b: Vector2, ra: float, rb: float, color: Color) -> void:
	var points := PackedVector2Array()
	var angle := (b - a).angle()
	for i in 9:
		points.append(a + Vector2.from_angle(angle + PI / 2.0 + PI * i / 8.0) * ra)
	for i in 9:
		points.append(b + Vector2.from_angle(angle - PI / 2.0 + PI * i / 8.0) * rb)
	_canvas.draw_colored_polygon(points, color)
