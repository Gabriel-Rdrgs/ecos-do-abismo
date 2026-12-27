extends AnimatableBody2D
class_name MovingPlatform

## Plataforma que anda entre duas paradas (elevador). Layer 5 (Mundo), como o chão: o player pisa e é
## levado junto. Parada 0 = onde ela foi posta; parada 1 = `travel` px abaixo (negativo = acima).
## Elevador de UMA viagem (dev, 16/12): subir nele basta. Ele afunda um pouco com o peso (`_dip`) e, depois de
## `ride_delay`, parte sozinho para a outra parada. Ao chegar, só parte de novo depois que o player sair e
## subir outra vez. Preso pela trava (`lock_path`, ElevatorLock) não anda. Os painéis (ElevatorConsole) só
## chamam a plataforma de longe, destravam e avisam o que falta.
## Elevador de VÁRIOS andares terá a alavanca dentro dele (`auto_ride = false`): ainda não existe nenhum.
## As correntes vão da plataforma até uma roldana fixa (`chain_height` acima da parada mais alta).

signal departed(stop: int)
signal arrived(stop: int)

## Distância vertical até a parada 1 (px; positivo = para baixo).
@export var travel: float = 0.0
@export var width_tiles: int = 5
@export var max_speed: float = 240.0
@export var accel: float = 320.0
## Altura da roldana acima da parada mais alta (px).
@export var chain_height: float = 320.0
## Quanto o suporte da roldana sobe até o teto (px).
@export var bracket_height: float = 40.0
## Partir sozinho quando o player sobe (elevador de uma viagem).
@export var auto_ride: bool = true
## Segundos com o player em cima até partir.
@export var ride_delay: float = 0.45
## Trava (ElevatorLock): enquanto existir, não anda.
@export var lock_path: NodePath

const THICKNESS := 24.0
## Arte (A1): laje de ferro e pedra com o emblema da Lótus, esticada na largura da plataforma.
const ART: Texture2D = preload("res://assets/sprites/world/santuario/elevador_plataforma.png")
const IRON_DARK := Color(0.11, 0.11, 0.12)
const IRON := Color(0.3, 0.3, 0.32)
const IRON_LIGHT := Color(0.5, 0.49, 0.48)
const LINK := 10.0 # px por elo
## Quanto a plataforma afunda (só o desenho) quando o player sobe.
const DIP := 4.0

## Parada onde ela está (ou para onde vai, se andando).
var stop: int = 0
var is_moving: bool = false
var lock: ElevatorLock
var _origin: Vector2
var _speed: float = 0.0
var _dip := 0.0:
	set(value):
		_dip = value
		queue_redraw()
var _rider: Player = null
var _must_step_off := false # chegou com o player em cima: só parte de novo depois que ele sair
var _ride_timer: Timer

func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	sync_to_physics = true
	_origin = position
	lock = get_node_or_null(lock_path) as ElevatorLock
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width_tiles * 32.0, THICKNESS)
	shape.shape = rect
	shape.position = Vector2(0, THICKNESS / 2.0)
	add_child(shape)
	# faixa logo acima do piso: quem está em pé nela está "em cima" do elevador
	var zone := Area2D.new()
	zone.name = "RideZone"
	zone.collision_layer = 0
	zone.collision_mask = 1
	zone.monitorable = false
	var zone_shape := CollisionShape2D.new()
	var zone_rect := RectangleShape2D.new()
	zone_rect.size = Vector2(width_tiles * 32.0 - 8.0, 14.0)
	zone_shape.shape = zone_rect
	zone_shape.position = Vector2(0, -7.0)
	zone.add_child(zone_shape)
	add_child(zone)
	zone.body_entered.connect(_on_ride_zone_entered)
	zone.body_exited.connect(_on_ride_zone_exited)
	_ride_timer = Timer.new()
	_ride_timer.one_shot = true
	_ride_timer.wait_time = ride_delay
	_ride_timer.timeout.connect(_on_ride_timer_timeout)
	add_child(_ride_timer)

## Posição (local à sala) da parada `index`.
func stop_position(index: int) -> Vector2:
	return _origin + Vector2(0, travel * index)

func is_locked() -> bool:
	return is_instance_valid(lock) and not lock.is_releasing()

func go_to(index: int) -> void:
	if is_moving or index == stop or is_zero_approx(travel) or is_locked():
		return
	stop = index
	is_moving = true
	_speed = 0.0
	_ride_timer.stop()
	departed.emit(stop)
	AudioManager.play(&"chain", global_position)

func _on_ride_zone_entered(body: Node2D) -> void:
	if not body is Player:
		return
	_rider = body as Player
	_bounce()
	if auto_ride and not is_moving and not _must_step_off:
		_ride_timer.start()

func _on_ride_zone_exited(body: Node2D) -> void:
	if body != _rider:
		return
	_rider = null
	_must_step_off = false
	_ride_timer.stop() # pulou fora antes de partir: fica

func _on_ride_timer_timeout() -> void:
	# ainda em cima e em pé (não no meio de um pulo)
	if _rider != null and _rider.is_on_floor():
		go_to(1 - stop)
	elif _rider != null:
		_ride_timer.start()

## O peso do player: a laje afunda e volta (só o desenho).
func _bounce() -> void:
	var tween := create_tween()
	tween.tween_property(self, "_dip", DIP, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "_dip", 0.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _physics_process(delta: float) -> void:
	if not is_moving:
		return
	var target := stop_position(stop)
	var left := absf(target.y - position.y)
	# acelera até max_speed e freia a tempo de parar na parada
	var brake_speed := sqrt(2.0 * accel * left)
	_speed = minf(minf(_speed + accel * delta, max_speed), maxf(brake_speed, 30.0))
	var step := _speed * delta
	queue_redraw() # a corrente encolhe / cresce
	if step >= left:
		position = target
		is_moving = false
		_speed = 0.0
		_must_step_off = _rider != null
		_bounce()
		arrived.emit(stop)
		AudioManager.play(&"door_open", global_position)
		return
	position.y += step * signf(target.y - position.y)

func _draw() -> void:
	var w := width_tiles * 32.0
	var dip := Vector2(0, _dip)
	# roldana fixa no mundo: acima da parada mais alta
	var top := minf(stop_position(0).y, stop_position(1).y) - chain_height - position.y
	for x: float in [-w / 2.0 + 14.0, w / 2.0 - 14.0]:
		_draw_chain(Vector2(x, dip.y - 2.0), top)
		_draw_pulley(Vector2(x, top))
	var h := w * ART.get_height() / ART.get_width()
	draw_texture_rect(ART, Rect2(Vector2(-w / 2.0, -1.0) + dip, Vector2(w, h)), false)

## Elos alternados (um de frente, um de lado), presos à plataforma: andam junto com ela.
func _draw_chain(bottom: Vector2, top_y: float) -> void:
	var y := bottom.y
	var i := 0
	while y - LINK > top_y:
		var r := Rect2(bottom.x - 3.5, y - LINK - 2.0, 7.0, LINK + 3.0)
		if i % 2 == 0:
			draw_rect(r, IRON_DARK, false, 3.0)
			draw_rect(r.grow(-1.0), IRON, false, 1.0)
		else:
			draw_rect(Rect2(bottom.x - 1.5, y - LINK - 2.0, 3.0, LINK + 3.0), IRON_DARK)
			draw_line(Vector2(bottom.x - 0.5, y - LINK), Vector2(bottom.x - 0.5, y), IRON_LIGHT, 1.0)
		y -= LINK
		i += 1
	draw_line(Vector2(bottom.x, y), Vector2(bottom.x, top_y), IRON_DARK, 3.0) # o pedaço que entra na roldana

## Roldana de ferro com o suporte subindo para o teto.
func _draw_pulley(center: Vector2) -> void:
	draw_rect(Rect2(center.x - 3.0, center.y - bracket_height, 6.0, bracket_height), IRON_DARK)
	draw_circle(center, 8.0, IRON_DARK)
	draw_circle(center, 6.0, IRON)
	draw_circle(center, 2.0, IRON_LIGHT)
