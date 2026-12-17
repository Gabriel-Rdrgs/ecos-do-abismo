extends Node2D
class_name MothSwarm

## Mariposas em volta de uma luz (só visual). Cada uma dá voltas tortas em volta da origem, batendo as asas.
## Quando o player chega perto (Area2D, Mask 1), elas se espalham um pouco e depois voltam.
## Desenhadas em código: duas asinhas claras e o corpo escuro.

@export var count: int = 3
## Raio das voltas em volta da luz (px).
@export var radius: float = 16.0
## Raio em que o player espanta as mariposas.
@export var scare_radius: float = 56.0

const WING := Color(0.86, 0.82, 0.72, 0.9)
const BODY := Color(0.25, 0.22, 0.2, 0.95)
const SCATTER := 3.2 # o raio multiplica por isto quando espantadas
const CALM_TIME := 2.5 # segundos até voltarem

var _time: float = 0.0
var _spread: float = 1.0
var _moths: Array[Dictionary] = []
var _tween: Tween

func _ready() -> void:
	for i in count:
		_moths.append({
			"speed": randf_range(1.3, 2.4) * (1.0 if randf() > 0.5 else -1.0),
			"phase": randf() * TAU,
			"wobble": randf_range(2.5, 4.5),
			"flap": randf_range(16.0, 24.0),
		})
	var area := Area2D.new()
	area.name = "ScareArea"
	area.collision_layer = 0
	area.collision_mask = 1
	area.monitorable = false
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = scare_radius
	shape.shape = circle
	area.add_child(shape)
	add_child(area)
	area.body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

## Onde está a mariposa `i` agora (local).
func moth_position(i: int) -> Vector2:
	var m: Dictionary = _moths[i]
	var a: float = _time * float(m["speed"]) + float(m["phase"])
	var r: float = radius * _spread * (0.75 + 0.25 * sin(_time * float(m["wobble"]) + float(m["phase"])))
	return Vector2(cos(a) * r, sin(a * 1.3) * r * 0.6)

func is_scattered() -> bool:
	return _spread > 1.5

func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "_spread", SCATTER, 0.35).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "_spread", 1.0, CALM_TIME).set_trans(Tween.TRANS_SINE)

func _draw() -> void:
	for i in _moths.size():
		var p := moth_position(i)
		var open := absf(sin(_time * float(_moths[i]["flap"]))) # 0 = asas fechadas, 1 = abertas
		var w := 1.4 + 2.2 * open
		draw_colored_polygon(PackedVector2Array([p, p + Vector2(-w, -2.2), p + Vector2(-w * 0.8, 1.6)]), WING)
		draw_colored_polygon(PackedVector2Array([p, p + Vector2(w, -2.2), p + Vector2(w * 0.8, 1.6)]), WING)
		draw_rect(Rect2(p - Vector2(0.6, 1.6), Vector2(1.2, 3.2)), BODY)
