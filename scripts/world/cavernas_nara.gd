extends Area2D
class_name CavernasNara

## Nara nas Cavernas de Cristal (K4 — Laboratório, roteiro_subtexto.md §3.6).
## Arco curto:
##   1. Encontro: "Falar" → nara_encontro (marca "nara_encontro")
##   2. Aprofundamento (antes do cristal): "Falar" → nara_espera (dica sutil para o alto do Poço, K3)
##   3. Com o Cristal de Voz (K3, marca "nara_cristal_pego"): "Entregar cristal" → nara_desfecho
##      (marca "nara_desfecho", +250 Eco uma única vez, VFX e letreiro)
##   4. Depois do desfecho: "Falar" → nara_depois.

const NARA_TEX: Texture2D = preload("res://assets/sprites/npc/nara.png")
const SHEET_SCRIPT_PATH := "res://scripts/npc/nara_sheet.gd"

const ENCOUNTER_FLAG := "nara_encontro"
const CRYSTAL_FLAG := "nara_cristal_pego"
const ENDING_FLAG := "nara_desfecho"
const ECO_REWARD := 250

var _player: Player = null
var _box: DialogBox = null
var _prompt: WorldPrompt = null
var _sprite: Sprite2D = null
var _glow: PointLight2D = null
var _time: float = 0.0
var _last_dialog_id: String = ""
var _sheet: GDScript = null
var _anim_state: String = ""
var _anim_frame: int = 0
var _anim_timer: float = 0.0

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
	collision_mask = 1
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(88, 72)
	shape.shape = rect
	shape.position = Vector2(0, -36)
	add_child(shape)

	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.texture = NARA_TEX
	_sprite.scale = Vector2(0.5, 0.5)
	_sprite.z_index = 2
	if ResourceLoader.exists(SHEET_SCRIPT_PATH):
		_sheet = load(SHEET_SCRIPT_PATH) as GDScript
		var cell: Vector2 = _sheet.get("CELL")
		var anchor: Vector2 = _sheet.get("ANCHOR")
		_sprite.region_enabled = true
		_sprite.centered = false
		_sprite.offset = -anchor
		_sprite.position = Vector2.ZERO
		_set_anim(String(_sheet.get("IDLE")))
		_apply_sheet_frame(cell)
	else:
		_sprite.position = Vector2(0, -29)
	add_child(_sprite)

	_glow = PointLight2D.new()
	_glow.name = "CrystalGlow"
	_glow.texture = _make_glow_tex()
	_glow.texture_scale = 1.6
	_glow.color = _glow_color()
	_glow.energy = 0.55
	_glow.position = Vector2(0, -24)
	add_child(_glow)

	_prompt = (preload("res://scenes/world/world_prompt.tscn") as PackedScene).instantiate() as WorldPrompt
	_prompt.name = "Prompt"
	_prompt.position = Vector2(0, -72)
	add_child(_prompt)

func _glow_color() -> Color:
	if GameManager.has_flag(ENDING_FLAG):
		return Color(0.62, 0.94, 0.88, 1.0)
	return Color(0.45, 0.90, 0.96, 1.0)

func _set_anim(anim_name: String) -> void:
	if _sheet == null or _anim_state == anim_name:
		return
	_anim_state = anim_name
	_anim_frame = 0
	_anim_timer = 0.0

func _apply_sheet_frame(cell: Vector2) -> void:
	if _sheet == null or _sprite == null:
		return
	var rows: Dictionary = _sheet.get("ROWS")
	if not rows.has(_anim_state):
		return
	var spec: Array = rows[_anim_state]
	var row_i: int = int(spec[0])
	_sprite.region_rect = Rect2(_anim_frame * cell.x, row_i * cell.y, cell.x, cell.y)

func _process(delta: float) -> void:
	_time += delta
	if _sheet != null:
		_step_sheet_anim(delta)
	elif _sprite != null:
		_sprite.position.y = -29.0 + sin(_time * 1.9) * 0.7
	if _sprite != null and _player != null:
		_sprite.flip_h = _player.global_position.x < global_position.x
	if _glow != null:
		var base_e: float = 0.78 if GameManager.has_flag(ENDING_FLAG) else 0.50
		_glow.energy = base_e + sin(_time * 2.4) * 0.08
		_glow.color = _glow_color()

func _step_sheet_anim(delta: float) -> void:
	var rows: Dictionary = _sheet.get("ROWS")
	if not rows.has(_anim_state):
		return
	var count: int = int(rows[_anim_state][1])
	var frame_dur: float = 0.45 if _anim_state == String(_sheet.get("TALK")) else (0.22 if _anim_state == String(_sheet.get("NOTICE")) else 0.75)
	_anim_timer += delta
	if _anim_timer < frame_dur:
		return
	_anim_timer -= frame_dur
	if _anim_state == String(_sheet.get("NOTICE")):
		if _anim_frame + 1 < count:
			_anim_frame += 1
		elif _box != null:
			_set_anim(String(_sheet.get("TALK")))
	else:
		_anim_frame = (_anim_frame + 1) % maxi(count, 1)
	_apply_sheet_frame(_sheet.get("CELL"))

func can_deliver_crystal() -> bool:
	return GameManager.has_flag(CRYSTAL_FLAG) and CavernasNaraEcho.all_silenced() and not GameManager.has_flag(ENDING_FLAG)

func prompt_verb() -> String:
	return "Entregar cristal" if can_deliver_crystal() else "Falar"

func current_dialog_id() -> String:
	if GameManager.has_flag(ENDING_FLAG):
		return "nara_depois"
	if can_deliver_crystal():
		return "nara_desfecho"
	if GameManager.has_flag(CRYSTAL_FLAG):
		return "nara_falta_ecos"
	if CavernasNaraEcho.all_silenced():
		return "nara_falta_cristal"
	if GameManager.has_flag(ENCOUNTER_FLAG):
		return "nara_espera"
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
	if _sheet != null:
		_set_anim(String(_sheet.get("TALK")))
		_apply_sheet_frame(_sheet.get("CELL"))
	_box = DialogBox.open(get_tree(), data)
	if _box != null:
		_box.closed.connect(_on_box_closed)

func _on_box_closed() -> void:
	_box = null
	if _last_dialog_id == "nara_encontro":
		GameManager.set_flag(ENCOUNTER_FLAG)
		GameManager.save_progress()
	elif _last_dialog_id == "nara_desfecho":
		var first_completion := not GameManager.has_flag(ENDING_FLAG)
		GameManager.set_flag(ENDING_FLAG)
		if first_completion:
			_grant_ending_reward()
		GameManager.save_progress()
	_last_dialog_id = ""
	if _sheet != null:
		_set_anim(String(_sheet.get("IDLE")))
		_apply_sheet_frame(_sheet.get("CELL"))
	if _player != null:
		_prompt.show_text(prompt_verb(), true)

func _grant_ending_reward() -> void:
	var player := GameManager.current_player()
	if player == null:
		player = _player
	if player != null and not player.is_dead:
		player.add_eco(ECO_REWARD)
	AudioManager.play(&"item_get", global_position)
	GameFeel.shake(3.0, 0.3)
	_spawn_ending_burst()
	get_tree().call_group("rest_menu", "show_banner", "Voz Encontrada", "+%d Eco" % ECO_REWARD)

func _spawn_ending_burst() -> void:
	var p := CPUParticles2D.new()
	p.position = Vector2(0, -28)
	p.z_index = 5
	p.one_shot = true
	p.explosiveness = 0.88
	p.amount = 36
	p.lifetime = 1.3
	p.direction = Vector2.UP
	p.spread = 180.0
	p.initial_velocity_min = 24.0
	p.initial_velocity_max = 90.0
	p.gravity = Vector2(0, -18)
	p.scale_amount_min = 1.8
	p.scale_amount_max = 3.8
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.65, 0.98, 1.0, 1.0))
	ramp.set_color(1, Color(1.0, 0.88, 0.55, 0.0))
	p.color_ramp = ramp
	add_child(p)
	p.emitting = true
	get_tree().create_timer(1.8, false).timeout.connect(p.queue_free)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		if _sheet != null and _box == null:
			_set_anim(String(_sheet.get("NOTICE")))
			_apply_sheet_frame(_sheet.get("CELL"))
		if _box == null:
			_prompt.show_text(prompt_verb(), true)

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		_prompt.hide()
		if _sheet != null and _box == null:
			_set_anim(String(_sheet.get("IDLE")))
			_apply_sheet_frame(_sheet.get("CELL"))
