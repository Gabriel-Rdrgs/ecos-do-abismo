extends Node2D
class_name ValeRibBridge

## A costela que vira ponte (Vale, C3): pendurada por raízes lá no alto do vão, à vista desde a 1ª passagem. De um lado só
## há a raiz que a segura: [E] "Soltar a costela" e ela cai no lugar, para sempre (marca `flag_id`, salva).
## Origem: o chão onde a raiz se prende. Filhos (criados aqui): Rib (StaticBody2D, Layer 16), Zone (Mask 1), Prompt.

signal released

const PROMPT: PackedScene = preload("res://scenes/world/world_prompt.tscn")
const ART: Texture2D = preload("res://assets/sprites/world/vale/vale_costela_ponte.png")
## A linha em que se anda, a partir do topo da pintura (px do jogo): acima dela só o capim e a cabeça da junta.
const ART_WALK_Y := 15.0
const ROOT := Color(0.2, 0.17, 0.14)

@export var flag_id: String = "vale_costela_ponte"
## Ponta esquerda da costela em relação à origem, e o comprimento (px).
@export var rib_offset: float = 80.0
@export var rib_length: float = 468.0
@export var raise_height: float = 256.0
@export var fall_time: float = 0.62

var is_down: bool = false
var _rib: StaticBody2D
var _shape: CollisionShape2D
var _player: Player = null
var _prompt: WorldPrompt

func _ready() -> void:
	is_down = GameManager.has_flag(flag_id)
	_build_rib()
	if not is_down:
		_build_zone()

func _build_rib() -> void:
	_rib = StaticBody2D.new()
	_rib.name = "Rib"
	_rib.collision_layer = 16
	_rib.collision_mask = 0
	_rib.position = Vector2(rib_offset, 0.0 if is_down else -raise_height)
	_shape = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(rib_length, 20.0)
	_shape.shape = rect
	_shape.position = Vector2(rib_length / 2.0, 10.0)
	_shape.disabled = not is_down
	_rib.add_child(_shape)
	var art := Sprite2D.new()
	art.name = "Art"
	art.texture = ART
	art.centered = false
	art.scale = Vector2(0.5, 0.5)
	art.position = Vector2((rib_length - ART.get_width() * 0.5) / 2.0, -ART_WALK_Y)
	_rib.add_child(art)
	add_child(_rib)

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

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or is_down or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		release()

## Solta a raiz (também usado pelos testes).
func release() -> void:
	if is_down:
		return
	is_down = true
	_prompt.visible = false
	GameManager.set_flag(flag_id)
	GameManager.save_progress()
	AudioManager.play(&"chain", global_position)
	queue_redraw()
	var tween := create_tween()
	tween.tween_property(_rib, "position:y", 0.0, fall_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_land)
	tween.tween_property(_rib, "position:y", 5.0, 0.05)
	tween.tween_property(_rib, "position:y", 0.0, 0.12)

func _land() -> void:
	_shape.disabled = false
	AudioManager.play(&"vale_costela", _rib.global_position + Vector2(rib_length / 2.0, 0))
	GameFeel.shake(7.0, 0.35)
	released.emit()

## As raízes: da costela erguida para cima e uma, esticada, até o chão.
func _draw() -> void:
	draw_arc(Vector2(0, -4), 7.0, PI, TAU, 12, ROOT, 5.0)
	if is_down:
		return
	var left := Vector2(rib_offset + 14.0, -raise_height + 8.0)
	draw_line(Vector2(0, -8), left, ROOT, 4.0, true)
	draw_line(Vector2(2, -8), left + Vector2(10, 0), ROOT.lightened(0.12), 2.0, true)
	for t: float in [0.06, 0.35, 0.62, 0.94]:
		var x := rib_offset + rib_length * t
		draw_line(Vector2(x, -raise_height + 6.0), Vector2(x + sin(t * 9.0) * 10.0, -raise_height - 460.0), ROOT, 4.0, true)

func _on_body_entered(body: Node2D) -> void:
	if body is Player and not is_down:
		_player = body as Player
		_prompt.show_text("Soltar a costela", true)

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		_prompt.visible = false
