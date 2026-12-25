extends Area2D
class_name CavernasNaraCrystal

## Cristal de Voz escondido no alto do Poço (K3, LugarCristalNara).
## Guarda a voz de quem chamou por Nara — item-chave do arco curto dela.

const CRYSTAL_FLAG := "nara_cristal_pego"
const DIALOG_ID := "nara_cristal"
const ART_PATH := "res://assets/sprites/world/cavernas/cristal_voz_nara.png"

var _player: Player = null
var _box: DialogBox = null
var _prompt: WorldPrompt = null
var _glow: PointLight2D = null
var _sprite: Sprite2D = null
var _time: float = 0.0

static func _make_glow_tex() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 96
	tex.height = 96
	return tex

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(56, 52)
	shape.shape = rect
	shape.position = Vector2(0, -26)
	add_child(shape)

	if ResourceLoader.exists(ART_PATH):
		var tex := load(ART_PATH) as Texture2D
		if tex != null:
			_sprite = Sprite2D.new()
			_sprite.name = "Sprite"
			_sprite.texture = tex
			var s := 28.0 / maxf(float(tex.get_height()), 1.0)
			_sprite.scale = Vector2(s, s)
			_sprite.position = Vector2(0, -14)
			_sprite.z_index = 2
			add_child(_sprite)

	_glow = PointLight2D.new()
	_glow.name = "Glow"
	_glow.texture = _make_glow_tex()
	_glow.texture_scale = 1.1
	_glow.color = Color(0.55, 0.96, 1.0, 1.0)
	_glow.energy = 0.65
	_glow.position = Vector2(0, -14)
	add_child(_glow)

	_prompt = (preload("res://scenes/world/world_prompt.tscn") as PackedScene).instantiate() as WorldPrompt
	_prompt.name = "Prompt"
	_prompt.position = Vector2(0, -48)
	add_child(_prompt)

	_refresh_visibility()

func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	if _sprite != null:
		_sprite.position.y = -14.0 + sin(_time * 2.5) * 1.8
	if _glow != null:
		_glow.energy = 0.58 + sin(_time * 3.1) * 0.14
	if _sprite == null:
		queue_redraw()

func _draw() -> void:
	if _sprite != null or GameManager.has_flag(CRYSTAL_FLAG):
		return
	var bob: float = sin(_time * 2.5) * 1.8
	# Base de pedra com pequeno cristal ciano brilhante (2 pontas).
	var main_pts := PackedVector2Array([
		Vector2(-5, -2 + bob), Vector2(-3, -18 + bob), Vector2(0, -24 + bob),
		Vector2(4, -17 + bob), Vector2(5, -2 + bob),
	])
	var side_pts := PackedVector2Array([
		Vector2(2, -3 + bob), Vector2(6, -13 + bob), Vector2(9, -15 + bob),
		Vector2(8, -5 + bob), Vector2(4, -2 + bob),
	])
	draw_colored_polygon(main_pts, Color(0.42, 0.88, 0.96, 0.92))
	draw_colored_polygon(side_pts, Color(0.32, 0.74, 0.86, 0.85))
	draw_line(Vector2(0, -23 + bob), Vector2(-1, -5 + bob), Color(0.88, 0.99, 1.0, 0.8), 1.4, true)

func _refresh_visibility() -> void:
	var taken := GameManager.has_flag(CRYSTAL_FLAG)
	visible = not taken
	monitoring = not taken
	if _glow != null:
		_glow.visible = not taken
	if _sprite != null:
		_sprite.visible = not taken
	if taken and _prompt != null:
		_prompt.hide()

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _box != null or GameManager.has_flag(CRYSTAL_FLAG) or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		collect()

func collect() -> void:
	if GameManager.has_flag(CRYSTAL_FLAG) or _box != null:
		return
	GameManager.set_flag(CRYSTAL_FLAG)
	GameManager.save_progress()
	AudioManager.play(&"pickup", global_position)
	_spawn_pickup_burst()
	_refresh_visibility()
	var data := DialogData.find(DIALOG_ID)
	if data != null:
		_box = DialogBox.open(get_tree(), data)
		if _box != null:
			_box.closed.connect(_on_dialog_closed)
	else:
		_show_item_banner()

func _on_dialog_closed() -> void:
	_box = null
	_show_item_banner()

func _show_item_banner() -> void:
	get_tree().call_group("rest_menu", "show_banner", "Cristal de Voz",
		"Uma voz chamando por Nara — entregue a ela no Laboratório")

func _spawn_pickup_burst() -> void:
	var host := get_parent()
	if host == null:
		return
	var p := CPUParticles2D.new()
	p.position = position + Vector2(0, -14)
	p.z_index = 5
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 22
	p.lifetime = 0.9
	p.direction = Vector2.UP
	p.spread = 180.0
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 75.0
	p.gravity = Vector2(0, -24)
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.2
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.6, 0.98, 1.0, 1.0))
	ramp.set_color(1, Color(0.3, 0.7, 0.9, 0.0))
	p.color_ramp = ramp
	host.add_child(p)
	p.emitting = true
	get_tree().create_timer(1.4, false).timeout.connect(p.queue_free)

func _on_body_entered(body: Node2D) -> void:
	if body is Player and not GameManager.has_flag(CRYSTAL_FLAG):
		_player = body as Player
		_prompt.show_text("Pegar", true)

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		_prompt.hide()
