extends Area2D
class_name CavernasReflectedShot

## A magia do player devolvida por um cristal (CavernasMirror). Ataque inimigo: Layer 32 / Mask 4 + 16
## (acerta a HurtBox do player, some no cenário). Não é aparável (é a magia dele mesmo voltando).
## Desenho provisório: um losango teal com um contorno laranja (o "eco que voltou errado").

const LIFETIME: float = 1.2

var heading: Vector2 = Vector2.LEFT
var speed: float = 500.0
var damage: int = 20

var _done: bool = false

func _ready() -> void:
	name = "TiroRefletido"
	collision_layer = 32
	collision_mask = 4 | 16
	monitorable = false
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 7.0
	shape.shape = circle
	add_child(shape)
	area_entered.connect(_on_area_entered)
	body_entered.connect(func(_b: Node2D) -> void: _vanish())
	var timer := Timer.new()
	timer.one_shot = true
	timer.autostart = true
	timer.wait_time = LIFETIME
	timer.timeout.connect(_vanish)
	add_child(timer)

func _physics_process(delta: float) -> void:
	if not _done:
		position += heading * speed * delta

func _on_area_entered(area: Area2D) -> void:
	if _done or not area is HurtBox:
		return
	(area as HurtBox).take_damage(CombatCalculator.calculate_enemy_damage(damage), global_position)
	_vanish()

func _vanish() -> void:
	if _done:
		return
	_done = true
	set_deferred("monitoring", false)
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.15)
	tween.tween_callback(queue_free)

func _draw() -> void:
	var a := heading.angle()
	var pts := PackedVector2Array()
	for p: Vector2 in [Vector2(10, 0), Vector2(0, 6), Vector2(-10, 0), Vector2(0, -6)]:
		pts.append(p.rotated(a))
	draw_colored_polygon(pts, Color(0.55, 0.95, 0.9, 0.9))
	pts.append(pts[0])
	draw_polyline(pts, Color(1.0, 0.55, 0.2), 2.0)
