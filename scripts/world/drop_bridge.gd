extends Node2D
class_name DropBridge

## Atalho de ponte (diretrizes HK, seção 7): lajes penduradas lá no alto, à vista desde a 1ª passagem. Do outro lado
## do desafio há uma corrente presa ao chão: [E] "Soltar a ponte" e as lajes descem até o lugar, para sempre.
## - As lajes são HangingSlab de duas correntes, postas na cena JÁ NO LUGAR FINAL (`slabs`); este nó as ergue
##   `raise_height` px ao abrir a sala e as desce ao soltar.
## - `replaced`: laje que gira e que a ponte substitui (some quando a ponte assenta).
## - Solta, marca `flag_id` na história e salva: na volta as lajes já começam embaixo.
## Origem: o chão, onde a corrente se prende. Filhos (criados aqui): Zone (Area2D, Mask 1) e Prompt (WorldPrompt).

signal released

const PROMPT: PackedScene = preload("res://scenes/world/world_prompt.tscn")
const CHAIN_TEX: Texture2D = preload("res://assets/sprites/world/ruinas/deco_corrente.png")
const CHAIN_SCALE := 0.5
const IRON := Color(0.22, 0.2, 0.19)
const IRON_LIGHT := Color(0.5, 0.45, 0.38)

@export var flag_id: String = ""
@export var slabs: Array[NodePath] = []
@export var replaced: NodePath
@export var raise_height: float = 224.0
@export var drop_time: float = 0.75
@export var max_chain_length: float = 700.0

var is_down: bool = false
var _player: Player = null
var _prompt: WorldPrompt
var _ceiling_y: float = 0.0 ## local; 0 = ainda não achou o teto (não desenha a corrente)
## Quanto a corrente já subiu (px), depois de solta.
var _slack: float = 0.0:
	set(value):
		_slack = value
		queue_redraw()
var _lowered: float = 0.0

func _ready() -> void:
	is_down = GameManager.has_flag(flag_id)
	if is_down:
		_remove_replaced()
		return
	for slab: HangingSlab in _slabs():
		slab.shift(-raise_height)
	_build_zone()
	_find_ceiling()

func _slabs() -> Array[HangingSlab]:
	var list: Array[HangingSlab] = []
	for path: NodePath in slabs:
		list.append(get_node(path) as HangingSlab)
	return list

func _build_zone() -> void:
	var zone := Area2D.new()
	zone.name = "Zone"
	zone.collision_layer = 0
	zone.collision_mask = 1
	zone.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(72.0, 96.0)
	shape.shape = rect
	shape.position = Vector2(0, -48.0)
	zone.add_child(shape)
	add_child(zone)
	zone.body_entered.connect(_on_body_entered)
	zone.body_exited.connect(_on_body_exited)
	_prompt = PROMPT.instantiate() as WorldPrompt
	_prompt.name = "Prompt"
	_prompt.position = Vector2(0, -96.0)
	add_child(_prompt)

## O TileMap só responde a raios depois do primeiro passo de física.
func _find_ceiling() -> void:
	for i in 2:
		await get_tree().physics_frame
		if not is_inside_tree():
			return
	var from := global_position + Vector2(0, -8.0)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, -max_chain_length), 16)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	_ceiling_y = to_local(hit["position"]).y if not hit.is_empty() else -max_chain_length
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or is_down or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		release()

## Solta a corrente (também usado pelos testes).
func release() -> void:
	if is_down:
		return
	is_down = true
	_prompt.visible = false
	GameManager.set_flag(flag_id)
	GameManager.save_progress()
	AudioManager.play(&"chain", global_position)
	AudioManager.play(&"door_open", global_position)
	var tween := create_tween()
	tween.tween_method(_lower_to, 0.0, raise_height, drop_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(self, "_slack", max_chain_length, drop_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_settle)

func _lower_to(amount: float) -> void:
	for slab: HangingSlab in _slabs():
		slab.shift(amount - _lowered)
	_lowered = amount

func _settle() -> void:
	_remove_replaced()
	for slab: HangingSlab in _slabs():
		slab.settle()
		AudioManager.play(&"slab_return", slab.global_position)
	released.emit()

func _remove_replaced() -> void:
	var old := get_node_or_null(replaced)
	if old != null:
		old.queue_free()

## A corrente esticada do teto até a argola no chão; solta, ela sobe e some no teto.
func _draw() -> void:
	draw_arc(Vector2(0, -5), 6.0, PI, TAU, 12, IRON, 4.0)
	draw_arc(Vector2(0, -5), 6.0, PI, TAU, 12, IRON_LIGHT, 1.5)
	if is_down and _slack <= 0.0:
		return
	var w := CHAIN_TEX.get_width() * CHAIN_SCALE
	var piece := CHAIN_TEX.get_height() * CHAIN_SCALE
	var y := _ceiling_y
	var bottom := -9.0 - _slack
	while y < bottom - 1.0:
		var h := minf(piece, bottom - y)
		draw_texture_rect_region(CHAIN_TEX, Rect2(-w / 2.0, y, w, h), Rect2(0, 0, CHAIN_TEX.get_width(), h / CHAIN_SCALE))
		y += piece

func _on_body_entered(body: Node2D) -> void:
	if body is Player and not is_down:
		_player = body as Player
		_prompt.show_text("Soltar a ponte", true)

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		_prompt.visible = false
