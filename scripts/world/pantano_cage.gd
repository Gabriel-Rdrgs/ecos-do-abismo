extends BellChallenge
class_name PantanoCage

## Gaiola de desafio do Pântano: o jogador aperta E no selo, as raízes fecham o chão largo
## e vêm ondas com os bichos da escola. Andar por cima não começa a prova.
## Morreu ou saiu: a gaiola volta. Vencida, não fecha de novo.

const SAPO := "res://scenes/enemy/pantano_sapo.tscn"
const FUNGO := "res://scenes/enemy/pantano_fungo.tscn"
const ALUNO := "res://scenes/enemy/pantano_aluno.tscn"
const LIBELULA := "res://scenes/enemy/pantano_libelula.tscn"
const FOLHAS := "res://scenes/enemy/pantano_folhas.tscn"
const WAVES_PANTANO := [
	[[SAPO, "g", 0], [FUNGO, "g", 2]],
	[[FOLHAS, "g", 1], [LIBELULA, "a", 0]],
	[[ALUNO, "g", 3], [SAPO, "g", 0], [LIBELULA, "a", 2]],
	[[ALUNO, "g", 1], [FUNGO, "g", 2], [FOLHAS, "g", 3], [LIBELULA, "a", 1]],
]
const SEAL := "res://assets/sprites/world/pantano/pantano_gaiola_selo.png"
const ROOT := "res://assets/sprites/world/pantano/pantano_gaiola_raiz.png"

@export var left_x: float = 0.0
@export var right_x: float = 320.0
@export var floor_y: float = 0.0
@export var bar_height: float = 600.0

var _bars: Array[StaticBody2D] = []
var _near: bool = false
var _prompt: WorldPrompt

func _init() -> void:
	flag = "pantano_gaiola_vencida"
	reward = 400
	first_delay = 1.2
	wave_gap = 1.5

func _ready() -> void:
	super._ready()
	var seal := Sprite2D.new()
	seal.name = "Selo"
	seal.texture = load(SEAL)
	seal.centered = true
	seal.offset = Vector2(0, -seal.texture.get_height() / 2.0)
	seal.scale = Vector2(0.55, 0.55)
	if is_done():
		seal.modulate = Color(0.55, 0.5, 0.42)
	add_child(seal)
	if is_done():
		return
	var touch := Area2D.new()
	touch.name = "Toque"
	touch.collision_layer = 0
	touch.collision_mask = 1
	touch.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(88, 56)
	shape.shape = rect
	shape.position = Vector2(0, -28)
	touch.add_child(shape)
	add_child(touch)
	touch.body_entered.connect(func(b: Node2D) -> void:
		if b is Player:
			_near = true
			_show_prompt(true))
	touch.body_exited.connect(func(b: Node2D) -> void:
		if b is Player:
			_near = false
			_show_prompt(false))
	_prompt = (load("res://scenes/world/world_prompt.tscn") as PackedScene).instantiate()
	_prompt.position = Vector2(0, -78)
	add_child(_prompt)

func _unhandled_input(event: InputEvent) -> void:
	if not _near or running or is_done():
		return
	var player := GameManager.current_player()
	if player == null or not player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_show_prompt(false)
		_on_bell_rang()

func _waves() -> Array:
	return WAVES_PANTANO

func _wave_sound(_volume: float) -> void:
	AudioManager.play(&"pantano_fungo_aviso", global_position, -4.0)

func _announce() -> void:
	GameFeel.shake(5.0, 0.4)
	AreaTitle.show_title(self, "A sala fecha", "os alunos voltam para a prova")
	_set_bars(true)

func _spawn(scene_path: String, pos: Vector2, values: Dictionary = {}) -> Node:
	var enemy := super._spawn(scene_path, pos, values)
	if enemy is PantanoFolhas:
		for child in enemy.get_children():
			if child is PantanoFolha:
				child.set("eco_reward", 0)
				child.died.connect(_on_leaf_died.bind(enemy))
	return enemy

func _on_leaf_died(group: Node) -> void:
	if not is_instance_valid(group):
		return
	for child in group.get_children():
		if child is PantanoFolha and not (child as PantanoFolha).is_dead:
			return
	_on_enemy_died(group)

func _finish() -> void:
	_set_bars(false)
	super._finish()
	var seal := get_node_or_null("Selo") as Sprite2D
	if seal != null:
		seal.modulate = Color(0.55, 0.5, 0.42)

func _exit_tree() -> void:
	if running:
		_set_bars(false)

func _show_prompt(on: bool) -> void:
	if _prompt == null:
		return
	if on and not running and not is_done():
		_prompt.show_text("Começar a prova", true)
	else:
		_prompt.hide()

func _set_bars(on: bool) -> void:
	if on and _bars.is_empty():
		_bars.append(_bar(left_x))
		_bars.append(_bar(right_x))
	for bar in _bars:
		bar.visible = on
		bar.set_collision_layer_value(5, on)

func _bar(x: float) -> StaticBody2D:
	var bar := StaticBody2D.new()
	bar.collision_layer = 0
	bar.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, bar_height)
	shape.shape = rect
	shape.position = Vector2(0, -bar_height * 0.5)
	bar.add_child(shape)
	var vis := Sprite2D.new()
	vis.texture = load(ROOT)
	vis.centered = true
	vis.offset = Vector2(0, -vis.texture.get_height() / 2.0)
	var tall := bar_height / (vis.texture.get_height() * 0.5)
	vis.scale = Vector2(0.42, tall * 0.5)
	bar.add_child(vis)
	get_parent().add_child(bar)
	bar.global_position = Vector2(x, floor_y)
	return bar
