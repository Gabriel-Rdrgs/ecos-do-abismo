extends Node2D
class_name ValeGiantRun

## O eco do Colosso Veloz atravessando o fundo (a Passada do Vale): só visual e som. Cruza a tela em `cross_time`
## segundos, atrás do terreno, com três passos que tremem a câmera, e some. Arte do dev (VZ2), 3 quadros por passo:
## o pé toca, o corpo assenta, ele voa. Atrás vão dois rastros, atrasados no tempo.

const SHEET: Texture2D = preload("res://assets/sprites/world/vale/veloz_corrida.png")
const ART_SCALE := 0.5
const SOLE_Y := 688.0 # a sola do pé na célula da folha
const CELL_H := 700.0
## Até quando vai cada quadro, em segundos dentro do passo.
const FRAME_ENDS: Array[float] = [0.1, 0.19, 0.31]
const GHOST_ALPHA: Array[float] = [0.8, 0.26, 0.12]
const GHOST_DELAY := 0.07

@export var run_direction: int = 1
@export var cross_time: float = 1.7

var _time: float = 0.0
var _steps: int = 0
var _bodies: Array[Sprite2D] = [] # o corpo e os rastros

static func spawn(room: Node, direction: int, floor_y: float) -> ValeGiantRun:
	var giant := ValeGiantRun.new()
	giant.run_direction = direction
	giant.position.y = floor_y + 26.0 # os pés pisam atrás do chão
	room.add_child(giant)
	var backdrop := room.get_node_or_null("Backdrop")
	if backdrop != null:
		room.move_child(giant, backdrop.get_index() + 1) # na frente do fundo, atrás de todo o resto
	return giant

func _ready() -> void:
	scale.x = run_direction
	for i in GHOST_ALPHA.size():
		var body := Sprite2D.new()
		body.texture = SHEET
		body.hframes = 3
		body.scale = Vector2(ART_SCALE, ART_SCALE)
		body.position = Vector2(-60.0 * i, (CELL_H / 2.0 - SOLE_Y) * ART_SCALE)
		body.modulate.a = 0.0
		_bodies.append(body)
	for i in range(_bodies.size() - 1, -1, -1): # os rastros por trás
		add_child(_bodies[i])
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
	for i in _bodies.size():
		_bodies[i].modulate.a = fade * GHOST_ALPHA[i]
		_bodies[i].frame = _frame_at(_time - GHOST_DELAY * i)

func _frame_at(seconds: float) -> int:
	var t := fposmod(seconds, FRAME_ENDS[2])
	for i in FRAME_ENDS.size():
		if t < FRAME_ENDS[i]:
			return i
	return 0

func _place() -> void:
	var cam := get_viewport().get_camera_2d()
	var half := 384.0 + 190.0 # meia tela (zoom 1,5) + o corpo dele
	var center := cam.get_screen_center_position().x if cam != null else 0.0
	global_position.x = center + run_direction * lerpf(-half, half, _time / cross_time)
