@tool
extends Node2D
class_name Spikes

## Espinhos (estacas de ferro velho das Ruínas). Não matam: tiram uma parte relevante da vida
## e devolvem o player ao último chão seguro (PlayerHazard). Dá para fazer pogo neles.
## A origem do nó é o canto de BAIXO à ESQUERDA, em cima do chão (alinhe com a grade de 32 px).
## Filhos (criados aqui): DamageArea (Mask 1, pega o corpo do player) e PogoBox (HurtBox na
## Layer 8, grupo "pogo_obstacle": o golpe para baixo quica nela). Visual provisório em _draw.

const TILE := 32.0
const IRON := Color(0.33, 0.31, 0.30)
const IRON_LIGHT := Color(0.55, 0.52, 0.48)
const RUST := Color(0.42, 0.25, 0.16)
const OUTLINE := Color(0.10, 0.09, 0.09)

## Largura em tiles.
@export_range(1, 40) var width_tiles: int = 3:
	set(value):
		width_tiles = value
		_rebuild()
## Fração da vida máxima que tiram (decisão de 14/12: 25%) e o mínimo.
@export var damage_ratio: float = 0.25
@export var min_damage: int = 30
## Altura das estacas (px).
@export var spike_height: float = 18.0

var _damage_area: Area2D
var _pogo_box: Area2D

func _ready() -> void:
	_rebuild()
	if Engine.is_editor_hint():
		return
	add_to_group(&"hazard") # o PlayerHazard não grava chão seguro perto daqui
	_damage_area.body_entered.connect(_on_body_entered)

func _rebuild() -> void:
	if not is_inside_tree():
		return
	var w := width_tiles * TILE
	if _damage_area == null:
		_damage_area = _make_area("DamageArea", 0, 1)
		_pogo_box = _make_area("PogoBox", 8, 0)
		_pogo_box.set_script(load("res://scripts/systems/hurt_box.gd"))
		_pogo_box.monitoring = false
		_pogo_box.add_to_group(&"pogo_obstacle")
	# o corpo precisa afundar um pouco nas pontas para contar (perdoa encostar de leve)
	_set_rect(_damage_area, Rect2(4.0, -spike_height + 6.0, w - 8.0, spike_height - 6.0))
	# a área do pogo é um pouco mais alta: o golpe para baixo alcança antes do corpo encostar
	_set_rect(_pogo_box, Rect2(0.0, -spike_height - 6.0, w, spike_height + 6.0))
	queue_redraw()

func _make_area(area_name: String, layer: int, mask: int) -> Area2D:
	var area := Area2D.new()
	area.name = area_name
	area.collision_layer = layer
	area.collision_mask = mask
	area.monitorable = layer != 0
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	area.add_child(shape)
	add_child(area)
	return area

func _set_rect(area: Area2D, rect: Rect2) -> void:
	var shape := area.get_child(0) as CollisionShape2D
	(shape.shape as RectangleShape2D).size = rect.size
	shape.position = rect.get_center()

## Retângulo perigoso em coordenadas globais (para o PlayerHazard).
func danger_rect() -> Rect2:
	return Rect2(global_position + Vector2(0, -spike_height), Vector2(width_tiles * TILE, spike_height))

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		var player := body as Player
		player.hazard.hit(CombatCalculator.calculate_hazard_damage(player.max_hp, damage_ratio, min_damage))

## Estacas tortas de ferro, algumas enferrujadas (variação fixa por posição).
func _draw() -> void:
	var w := width_tiles * TILE
	var count := width_tiles * 4
	var step := w / count
	draw_rect(Rect2(0, -3, w, 3), OUTLINE)
	for i in count:
		var h := hash(Vector2i(int(global_position.x) + i, int(global_position.y)))
		var tall := spike_height * (0.75 + float(h % 100) / 400.0)
		var lean := float((h >> 8) % 7 - 3)
		var x0 := i * step
		var base_l := Vector2(x0 + 0.5, -1.0)
		var base_r := Vector2(x0 + step - 0.5, -1.0)
		var tip := Vector2(x0 + step * 0.5 + lean, -tall)
		draw_colored_polygon(PackedVector2Array([base_l, tip, base_r]), RUST if h % 3 == 0 else IRON)
		draw_line(tip, base_l.lerp(tip, 0.1), IRON_LIGHT, 1.0)
		draw_polyline(PackedVector2Array([base_l, tip, base_r]), OUTLINE, 1.0)
