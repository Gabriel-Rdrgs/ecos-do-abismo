extends StaticBody2D
class_name CavernasDarkness

## Escuro total das Cavernas (trava da Lamparina). Sem a Lamparina é uma parede de névoa preta: o
## Vagante não entra (sólido, Layer 16, como o cenário). Com a habilidade "lamparina" a parede some e
## fica só uma penumbra. O retângulo (`size`, px) começa em `position` (canto de cima à esquerda).

const LAMP: StringName = &"lamparina"

@export var size: Vector2 = Vector2(64, 64)

var _open := false

func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	z_index = 3
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = size / 2.0
	add_child(shape)
	var player := GameManager.current_player()
	if player != null and player.abilities.has(LAMP):
		open()

## A Lamparina chegou: a névoa abre (a parede some).
func open() -> void:
	_open = true
	for c in get_children():
		if c is CollisionShape2D:
			(c as CollisionShape2D).set_deferred("disabled", true)
	queue_redraw()

func _draw() -> void:
	var alpha := 0.35 if _open else 1.0
	draw_rect(Rect2(Vector2(16, 0), size - Vector2(16, 0)), Color(0, 0, 0, alpha))
	for i in 4: # borda esfumada do lado de fora (a névoa começa devagar)
		draw_rect(Rect2(Vector2(i * 4, 0), Vector2(4, size.y)), Color(0, 0, 0, alpha * (0.25 + i * 0.2)))
