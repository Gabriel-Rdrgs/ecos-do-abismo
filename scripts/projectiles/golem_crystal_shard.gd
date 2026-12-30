extends Area2D
class_name GolemCrystalShard

## Estilhaço de cristal disparado para cima em leque pelo Golem de Cristal (anti-pogo real).
## Não aparável; acerta o player acima do Golem e estilhaça ao bater em parede/teto ou expirar.

@export var speed: float = 460.0
@export var damage: int = 55
@export var lifetime: float = 0.75

var direction: Vector2 = Vector2.UP
var _age: float = 0.0
var _hit := false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 4 | 16
	monitorable = false
	z_index = 4
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 9.0
	shape.shape = circle
	add_child(shape)
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	if _hit:
		return
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	position += direction * speed * delta
	queue_redraw()

func _draw() -> void:
	# Estilhaço cristalino afiado laranja/avermelhado (aviso não aparável).
	var pts := PackedVector2Array([
		Vector2(14, 0),
		Vector2(0, -6),
		Vector2(-10, 0),
		Vector2(0, 6),
	])
	draw_colored_polygon(pts, Color(1.0, 0.48, 0.22, 0.95))
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(1.0, 0.88, 0.62, 0.95), 1.6)

func _on_area_entered(area: Area2D) -> void:
	if _hit or not (area is HurtBox):
		return
	if area.collision_layer & 4:
		_hit = true
		(area as HurtBox).take_damage(CombatCalculator.calculate_enemy_damage(damage), global_position)
		queue_free()

func _on_body_entered(_body: Node2D) -> void:
	if _hit:
		return
	_hit = true
	AudioManager.play(&"hit_stone", global_position, -8.0)
	queue_free()
