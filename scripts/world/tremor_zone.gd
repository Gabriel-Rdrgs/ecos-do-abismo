extends Area2D
class_name TremorZone

## Zona que treme a câmera de leve quando o player entra: o chão "respira" perto do chefe.
## Uma vez por visita: o tremor só volta quando a sala é carregada de novo.

@export var size: Vector2 = Vector2(64.0, 96.0)
@export var strength: float = 2.0
@export var duration: float = 0.4

var _done := false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = Vector2(0, -size.y / 2.0) # a origem fica no chão
	add_child(shape)
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if _done or not body is Player:
		return
	_done = true
	GameFeel.shake(strength, duration)
	AudioManager.play(&"rubble", global_position, -8.0)
