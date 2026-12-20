extends Area2D
class_name CavernasNara

## Nara nas Cavernas de Cristal (K4 — Laboratório, roteiro_subtexto.md §3.6).
## Arco curto:
##   1. Encontro: "Falar" → nara_encontro (marca "nara_encontro")
##   2. Com o Cristal de Voz (K3, marca "nara_cristal_pego"): "Entregar cristal" → nara_desfecho (marca "nara_desfecho")
##   3. Depois do desfecho: "Falar" → nara_depois.

const NARA_TEX: Texture2D = preload("res://assets/sprites/npc/nara.png")

const ENCOUNTER_FLAG := "nara_encontro"
const CRYSTAL_FLAG := "nara_cristal_pego"
const ENDING_FLAG := "nara_desfecho"

var _player: Player = null
var _box: DialogBox = null
var _prompt: WorldPrompt = null
var _sprite: Sprite2D = null
var _glow: PointLight2D = null
var _time: float = 0.0
var _last_dialog_id: String = ""

static func _make_glow_tex() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 128
	tex.height = 128
	return tex

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(72, 68)
	shape.shape = rect
	shape.position = Vector2(0, -34)
	add_child(shape)

	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.texture = NARA_TEX
	_sprite.scale = Vector2(0.5, 0.5)
	_sprite.position = Vector2(0, -29)
	_sprite.z_index = 2
	add_child(_sprite)

	_glow = PointLight2D.new()
	_glow.name = "CrystalGlow"
	_glow.texture = _make_glow_tex()
	_glow.texture_scale = 1.6
	_glow.color = Color(0.45, 0.90, 0.96, 1.0)
	_glow.energy = 0.55
	_glow.position = Vector2(0, -24)
	add_child(_glow)

	_prompt = (preload("res://scenes/world/world_prompt.tscn") as PackedScene).instantiate() as WorldPrompt
	_prompt.name = "Prompt"
	_prompt.position = Vector2(0, -70)
	add_child(_prompt)

func _process(delta: float) -> void:
	_time += delta
	if _sprite != null:
		_sprite.position.y = -29.0 + sin(_time * 1.9) * 0.7
	if _glow != null:
		var base_e: float = 0.72 if GameManager.has_flag(ENDING_FLAG) else 0.50
		_glow.energy = base_e + sin(_time * 2.4) * 0.08

func can_deliver_crystal() -> bool:
	return GameManager.has_flag(CRYSTAL_FLAG) and not GameManager.has_flag(ENDING_FLAG)

func prompt_verb() -> String:
	return "Entregar cristal" if can_deliver_crystal() else "Falar"

func current_dialog_id() -> String:
	if GameManager.has_flag(ENDING_FLAG):
		return "nara_depois"
	if can_deliver_crystal():
		return "nara_desfecho"
	return "nara_encontro"

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _box != null or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		talk()

func talk() -> void:
	if _box != null:
		return
	var id := current_dialog_id()
	var data := DialogData.find(id)
	if data == null:
		return
	_last_dialog_id = id
	_prompt.hide()
	_box = DialogBox.open(get_tree(), data)
	if _box != null:
		_box.closed.connect(_on_box_closed)

func _on_box_closed() -> void:
	_box = null
	if _last_dialog_id == "nara_encontro":
		GameManager.set_flag(ENCOUNTER_FLAG)
		GameManager.save_progress()
	elif _last_dialog_id == "nara_desfecho":
		GameManager.set_flag(ENDING_FLAG)
		GameManager.save_progress()
	_last_dialog_id = ""
	if _player != null:
		_prompt.show_text(prompt_verb(), true)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		if _box == null:
			_prompt.show_text(prompt_verb(), true)

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		_prompt.hide()
