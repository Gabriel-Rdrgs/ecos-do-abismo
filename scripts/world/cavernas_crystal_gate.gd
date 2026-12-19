extends StaticBody2D
class_name CavernasCrystalGate

## Portão de cristal (Layer 16, como o cenário). Dois jeitos:
##   - `open_flag` (ex.: "lapidario_vencido"): fechado até a marca da história existir (o chefe caiu).
##   - `lock_during_fight`: aberto; fecha quando o chefe acorda (close) e abre quando ele cai (open).
## `size` em px, a partir do canto de cima à esquerda (position).
## Arte (processar_cenario.py): a coluna de cristal fechada, esticada na altura e repetida na largura (um portão
## largo vira várias colunas lado a lado); ao abrir, o quadro "desfazendo" aparece e some em OPEN_FADE s.

signal opened

@export var size: Vector2 = Vector2(32, 128)
@export var open_flag: String = ""
@export var lock_during_fight: bool = false

@export var closed_art: Texture2D = preload("res://assets/sprites/world/cavernas/portao_fechado.png")
@export var opening_art: Texture2D = preload("res://assets/sprites/world/cavernas/portao_desfazendo.png")

const OPEN_FADE := 0.6
const COLUMN_RATIO := 0.32 # largura / altura de uma coluna da arte
const ART_OVERHANG := 6.0  # px que a arte passa de cada lado do bloco (as pontas dos cristais)

var is_closed: bool = true
var _shape: CollisionShape2D
var _fade: float = 0.0: # 1 → 0 enquanto se desfaz
	set(value):
		_fade = value
		queue_redraw()

func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	z_index = 2
	_shape = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	_shape.shape = rect
	_shape.position = size / 2.0
	add_child(_shape)
	if lock_during_fight or (not open_flag.is_empty() and GameManager.has_flag(open_flag)):
		_set_closed(false)

func close() -> void:
	if is_closed:
		return
	_set_closed(true)
	AudioManager.play(&"hit_stone", global_position + size / 2.0)

func open() -> void:
	if not is_closed:
		return
	_set_closed(false)
	AudioManager.play(&"door_open", global_position + size / 2.0)
	if opening_art != null and is_inside_tree():
		_fade = 1.0
		create_tween().tween_property(self, "_fade", 0.0, OPEN_FADE)
	opened.emit()

func _set_closed(value: bool) -> void:
	is_closed = value
	_shape.set_deferred("disabled", not value)
	queue_redraw()

func _draw() -> void:
	if closed_art != null:
		if is_closed:
			_draw_art(closed_art, 1.0)
		elif _fade > 0.0:
			_draw_art(opening_art, _fade)
		return
	if not is_closed:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.2, 0.7, 0.68, 0.8))
	var n := int(size.y / 24.0)
	for i in n:
		var y := i * 24.0
		draw_line(Vector2(0, y), Vector2(size.x, y + 24), Color(0.75, 1.0, 0.95, 0.55), 1.5)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.2, 0.22), false, 2.0)

func _draw_art(art: Texture2D, alpha: float) -> void:
	var n := maxi(roundi(size.x / (size.y * COLUMN_RATIO)), 1)
	var w := size.x / n
	for i in n:
		draw_texture_rect(art, Rect2(i * w - ART_OVERHANG, 0, w + 2.0 * ART_OVERHANG, size.y), false, Color(1, 1, 1, alpha))
