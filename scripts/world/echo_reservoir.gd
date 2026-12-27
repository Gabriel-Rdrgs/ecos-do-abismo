extends Area2D
class_name EchoReservoir

## Reservatório de Eco: no toque, dá `amount` de Eco uma vez. Fica no lugar do prêmio alto,
## quando o desvio não deve pagar um item valioso (Veio de Âmbar).

@export var amount: int = 320
@export var flag_id: String = "eco_reservatorio"

const COLOR := Color(0.45, 0.92, 0.86)

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	if GameManager.has_flag(flag_id):
		queue_free()
		return
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 16.0
	shape.shape = circle
	shape.position = Vector2(0, -16)
	add_child(shape)
	body_entered.connect(_on_body_entered)
	queue_redraw()
	set_process(true)

var _hummed: bool = false

func _process(_delta: float) -> void:
	if _hummed:
		return
	var player := GameManager.current_player()
	if player == null:
		return
	if player.global_position.distance_to(global_position) <= 200.0:
		_hummed = true
		AudioManager.play(&"pantano_inspira", global_position, -10.0)

func _draw() -> void:
	draw_circle(Vector2(0, -16), 14.0, Color(COLOR, 0.35))
	draw_arc(Vector2(0, -16), 14.0, 0.0, TAU, 24, COLOR, 2.0)
	draw_circle(Vector2(0, -16), 5.0, Color(0.85, 1.0, 0.96, 0.9))

func _on_body_entered(body: Node2D) -> void:
	if not body is Player or GameManager.has_flag(flag_id):
		return
	var player := body as Player
	GameManager.set_flag(flag_id)
	GameManager.register_collected(self, player)
	player.add_eco(amount)
	AudioManager.play(&"pickup", global_position)
	get_tree().call_group("rest_menu", "show_banner", "Reservatório de Eco", "+%d" % amount)
	queue_free()
