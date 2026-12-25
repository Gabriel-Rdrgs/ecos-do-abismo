extends Node2D
class_name ValeDropSlab

## Laje-atalho do Vale dos Colossos (C6 Ombro -> C1 Pé do Colosso):
## - mode == 0 (SLAB, na C6): tampa sólida no chão (células `Y`). Em cima dela, [E] empurra a laje:
##   ela cai (marca `flag_name` e salva), apaga os tiles e abre o poço de queda para a C1.
## - mode == 1 (STAIRS, na C1): começa vazia (o teto do ombro se vê ao longe); com `flag_name`,
##   preenche as células `S` com pedra sólida formando a escada até o poço de subida para a C6.

const PROMPT_SCENE: PackedScene = preload("res://scenes/world/world_prompt.tscn")
const TILE := 32.0

@export var flag_name: String = "vale_laje_ombro"
@export_enum("Laje (C6):0", "Escada (C1):1") var mode: int = 0
@export var cells: Array[Vector2i] = []
@export var prompt_text: String = "Empurrar laje"

var _player: Player = null
var _opened: bool = false
var _prompt: WorldPrompt = null

func _ready() -> void:
	if cells.is_empty():
		return
	if mode == 1:
		if GameManager.has_flag(flag_name):
			_fill_stairs()
		return
	if GameManager.has_flag(flag_name):
		_open_slab(false)
		return
	var rect := _bounds()
	var zone := Area2D.new()
	zone.name = "Zone"
	zone.collision_layer = 0
	zone.collision_mask = 1
	zone.monitorable = false
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(rect.size.x, 48.0)
	shape.shape = box
	zone.position = Vector2(rect.get_center().x, rect.position.y - 24.0)
	zone.add_child(shape)
	add_child(zone)
	zone.body_entered.connect(_on_body_entered)
	zone.body_exited.connect(_on_body_exited)
	_prompt = PROMPT_SCENE.instantiate()
	_prompt.position = Vector2(rect.get_center().x, rect.position.y - 74.0)
	_prompt.visible = false
	add_child(_prompt)

func _unhandled_input(event: InputEvent) -> void:
	if mode != 0 or _opened or _player == null or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		push(_player)

## Empurra a laje (também chamado direto pelos testes).
func push(player: Player = null) -> void:
	if mode != 0 or _opened:
		return
	GameManager.set_flag(flag_name)
	var p := player if player != null else GameManager.current_player()
	if p != null:
		GameManager.register_collected(self, p)
	_open_slab(true)

func is_opened() -> bool:
	return _opened

func apply_collected() -> void:
	if mode == 0:
		_open_slab(false)

func _open_slab(with_feedback: bool) -> void:
	if _opened:
		return
	_opened = true
	if _prompt != null:
		_prompt.visible = false
	var terrain := get_parent().get_node_or_null("Terrain") as TileMapLayer
	if terrain != null:
		for c: Vector2i in cells:
			terrain.erase_cell(c)
		RuinTerrainArt.refresh_for(terrain)
	if with_feedback:
		var center := to_global(_bounds().get_center())
		AudioManager.play(&"vale_pedra_cai", center)
		GameFeel.shake(6.0, 0.35)

func _fill_stairs() -> void:
	_opened = true
	var terrain := get_parent().get_node_or_null("Terrain") as TileMapLayer
	if terrain == null:
		return
	for c: Vector2i in cells:
		terrain.set_cell(c, 0, RuinTerrainArt.SOLID)
	RuinTerrainArt.refresh_for(terrain)

func _bounds() -> Rect2:
	var lo := cells[0]
	var hi := cells[0]
	for c: Vector2i in cells:
		lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
		hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
	return Rect2(Vector2(lo) * TILE, Vector2(hi - lo + Vector2i.ONE) * TILE)

func _on_body_entered(body: Node2D) -> void:
	if body is Player and not _opened:
		_player = body as Player
		if _prompt != null:
			_prompt.show_action(&"interact", prompt_text)

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		if _prompt != null:
			_prompt.visible = false
