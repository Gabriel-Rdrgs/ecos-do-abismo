extends Node2D
class_name ValePrintTrail

## Pegadas do Veloz umas sobre as outras, só desenho (não chamam a Passada): a antessala e a pista da C4.
## Todas apontam para o mesmo lado. Adormecidas (um fio teal) até alguém segurar a mão dele; então se apagam uma a uma.
## A origem fica na linha do chão; `marks` = o x de cada pegada.

const ART: Texture2D = ValeFootprint.ART
const CELL := ValeFootprint.ART_CELL

@export var marks: PackedFloat32Array = []
@export var direction: int = -1
## Quantas ainda têm luz, contando da última para a primeira.
@export var lit: float = 1000.0:
	set(value):
		lit = value
		queue_redraw()

func _ready() -> void:
	z_index = 1
	if GameManager.has_flag(ValeFootprint.CALM_FLAG):
		lit = 0.0

func fade_out(seconds: float) -> void:
	lit = marks.size()
	create_tween().tween_property(self, "lit", 0.0, seconds)

func _draw() -> void:
	for i in marks.size():
		draw_set_transform(Vector2(marks[i], 0), 0.0, Vector2(direction, 1.0))
		_state(2, 0.9)
		_state(0, clampf(lit - i, 0.0, 1.0))
	draw_set_transform(Vector2.ZERO)

func _state(index: int, alpha: float) -> void:
	if alpha > 0.0:
		draw_texture_rect_region(ART, Rect2(-CELL.x / 4.0, -ValeFootprint.ART_FLOOR / 2.0, CELL.x / 2.0, CELL.y / 2.0),
			Rect2(CELL.x * index, 0, CELL.x, CELL.y), Color(1, 1, 1, alpha))
