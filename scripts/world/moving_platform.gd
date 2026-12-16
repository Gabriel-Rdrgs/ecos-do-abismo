extends AnimatableBody2D
class_name MovingPlatform

## Plataforma que anda entre duas paradas (elevador). Layer 5 (Mundo), como o chão: o player pisa e é
## levado junto. Parada 0 = onde ela foi posta; parada 1 = `travel` px abaixo (negativo = acima).
## Quem manda andar é o painel (ElevatorConsole): `go_to(parada)`. Acelera e freia (`accel`).
## Visual provisório desenhado em código (ferro escuro com pedra e duas correntes subindo), até a arte A1.

signal departed(stop: int)
signal arrived(stop: int)

## Distância vertical até a parada 1 (px; positivo = para baixo).
@export var travel: float = 0.0
@export var width_tiles: int = 5
@export var max_speed: float = 240.0
@export var accel: float = 320.0
## Altura das correntes desenhadas acima da plataforma (px).
@export var chain_height: float = 320.0

const THICKNESS := 24.0
const IRON := Color(0.2, 0.2, 0.22)
const STONE := Color(0.5, 0.5, 0.5)
const GOLD := Color(0.62, 0.52, 0.3)
const CHAIN := Color(0.32, 0.32, 0.34)

## Parada onde ela está (ou para onde vai, se andando).
var stop: int = 0
var is_moving: bool = false
var _origin: Vector2
var _speed: float = 0.0

func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	sync_to_physics = true
	_origin = position
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width_tiles * 32.0, THICKNESS)
	shape.shape = rect
	shape.position = Vector2(0, THICKNESS / 2.0)
	add_child(shape)

## Posição (local à sala) da parada `index`.
func stop_position(index: int) -> Vector2:
	return _origin + Vector2(0, travel * index)

func go_to(index: int) -> void:
	if is_moving or index == stop or is_zero_approx(travel):
		return
	stop = index
	is_moving = true
	_speed = 0.0
	departed.emit(stop)
	AudioManager.play(&"chain", global_position)

func _physics_process(delta: float) -> void:
	if not is_moving:
		return
	var target := stop_position(stop)
	var left := absf(target.y - position.y)
	# acelera até max_speed e freia a tempo de parar na parada
	var brake_speed := sqrt(2.0 * accel * left)
	_speed = minf(minf(_speed + accel * delta, max_speed), maxf(brake_speed, 30.0))
	var step := _speed * delta
	if step >= left:
		position = target
		is_moving = false
		_speed = 0.0
		arrived.emit(stop)
		AudioManager.play(&"door_open", global_position)
		return
	position.y += step * signf(target.y - position.y)

func _draw() -> void:
	var w := width_tiles * 32.0
	for x: float in [-w / 2.0 + 14.0, w / 2.0 - 14.0]: # correntes
		var y := -chain_height
		while y < 0.0:
			draw_rect(Rect2(x - 3.0, y, 6.0, 9.0), CHAIN, false, 2.0)
			y += 10.0
	draw_rect(Rect2(-w / 2.0, 0, w, THICKNESS), IRON)
	draw_rect(Rect2(-w / 2.0 + 4.0, 4.0, w - 8.0, 8.0), STONE)
	draw_rect(Rect2(-12.0, 13.0, 24.0, 8.0), GOLD) # emblema
	draw_rect(Rect2(-w / 2.0, 0, w, THICKNESS), Color(0.08, 0.08, 0.09), false, 2.0)
