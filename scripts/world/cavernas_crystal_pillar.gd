extends StaticBody2D
class_name CavernasCrystalPillar

## Pilar de cristal baixo da arena do Cristal Vivo (Layer 16: cobertura contra o feixe, dá para subir).
## O chefe quebra (shatter) com a mão ou na troca de fase. Origem: o meio da base, no chão.

signal shattered

const GROUP := &"cavernas_pillars"

@export var size: Vector2 = Vector2(64, 96)

var is_broken := false

func _ready() -> void:
	add_to_group(GROUP)
	collision_layer = 16
	collision_mask = 0
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = Vector2(0, -size.y / 2.0)
	add_child(shape)

func shatter() -> void:
	if is_broken:
		return
	is_broken = true
	(get_node("CollisionShape2D") as CollisionShape2D).set_deferred("disabled", true)
	AudioManager.play(&"hit_stone", global_position)
	GameFeel.shake(4.0, 0.2)
	shattered.emit()
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	if is_broken:
		draw_colored_polygon(PackedVector2Array([Vector2(-w / 2, 0), Vector2(-w / 4, -14), Vector2(0, -6), Vector2(w / 3, -16), Vector2(w / 2, 0)]), Color(0.2, 0.55, 0.6))
		return
	var pts := PackedVector2Array([Vector2(-w / 2, 0), Vector2(-w / 2, -h * 0.7), Vector2(-w / 6, -h), Vector2(w / 4, -h * 0.85), Vector2(w / 2, -h * 0.6), Vector2(w / 2, 0)])
	draw_colored_polygon(pts, Color(0.22, 0.66, 0.7, 0.9))
	draw_line(Vector2(-w / 6, -h), Vector2(-w / 8, 0), Color(0.75, 1, 0.98, 0.6), 2.0)
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.08, 0.22, 0.25), 2.0)
