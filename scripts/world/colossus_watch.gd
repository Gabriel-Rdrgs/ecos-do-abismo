extends Node2D
class_name ColossusWatch

## Ruínas, sala 9: o que acontece entre pegar o Dash e a visão (cena de sala, `proposta_cutscenes.md`, parte 3).
## O vento e a música se calam, a sala escurece e só o altar fica aceso. O colosso de perto surge do escuro e vira a
## cabeça, aos trancos de pedra, para o Vagante ajoelhado; depois os de longe. Os olhos acendem juntos e vem o clarão.
## Quem chama é a VisionTrigger (`prelude_path`). Esc/Start pula. As cabeças ficam viradas para sempre (marca no save).
## O giro é o shader colosso_cabeca.gdshader: a arte da estátua é a mesma.

signal finished

const HEAD_SHADER: Shader = preload("res://assets/shaders/colosso_cabeca.gdshader")
const WATCHED_FLAG := "colossos_olharam"
const DARK_ALPHA := 0.93
const DARK_TIME := 1.7
const FRONT_DARK := Color(0.13, 0.15, 0.18, 0.35)
## Luz do altar batendo na pedra.
const LIT_NEAR := Color(0.40, 0.62, 0.64)
const LIT_FAR := Color(0.32, 0.52, 0.56)
## Quando cada colosso (na ordem de `statue_paths`) começa a se virar (s).
const TURN_AT: Array[float] = [2.3, 4.6, 5.2, 5.6]
## Trancos do giro: [fração do giro, tempo do tranco, parada depois].
const JERKS: Array[Vector3] = [Vector3(0.22, 0.20, 0.38), Vector3(0.55, 0.26, 0.30), Vector3(1.0, 0.42, 0.0)]
const EYES_AT := 7.0
const END_AT := 8.3
## Centro do rosto na arte (px, a partir do meio da base) e quanto ele anda com a cabeça virada.
const FACE := Vector2(0.0, -510.0)
const FACE_SHIFT := Vector2(27.0, 5.0)
const EYE_COLOR := Color(0.45, 1.0, 0.95)

@export var statue_paths: Array[NodePath] = []
@export var altar_path: NodePath

var _statues: Array[Sprite2D] = []
var _heads: Array[ShaderMaterial] = []
var _eyes: Array[Sprite2D] = []
var _sides: Array[float] = []
var _dark: ColorRect
var _scene_tween: Tween
var _tweens: Array[Tween] = []
var _playing: bool = false

func _ready() -> void:
	var altar := get_node_or_null(altar_path) as ColossoAltar
	var look_x := altar.global_position.x + altar.altar_size.x * 0.5 if altar != null else global_position.x
	for path: NodePath in statue_paths:
		var statue := get_node_or_null(path) as Sprite2D
		if statue == null:
			continue
		var head := ShaderMaterial.new()
		head.shader = HEAD_SHADER
		statue.material = head
		_statues.append(statue)
		_heads.append(head)
		_sides.append(signf(look_x - statue.global_position.x))
		_eyes.append(_make_eye(statue, _sides.back()))
	set_process_input(false)
	if GameManager.has_flag(WATCHED_FLAG):
		_stay_turned()

func play(player: Player) -> void:
	_playing = true
	set_process_input(true)
	AudioManager.play_music(&"", 1.2)
	_build_dark(player)
	_track(_dark, "color:a", DARK_ALPHA, DARK_TIME)
	var front := _front()
	if front != null:
		_track(front, "modulate", FRONT_DARK, DARK_TIME)
	var hud := _hud()
	if hud != null:
		_track(hud, "modulate:a", 0.0, 0.8)
	for statue: Sprite2D in _statues: # somem no escuro, por cima dele (para poder surgir depois)
		_track(statue, "self_modulate", Color(0.0, 0.0, 0.0, 0.0), DARK_TIME * 0.8)
	_scene_tween = create_tween().set_parallel()
	for i: int in _statues.size():
		_scene_tween.tween_callback(_turn.bind(i)).set_delay(TURN_AT[mini(i, TURN_AT.size() - 1)])
	_scene_tween.tween_callback(_open_eyes).set_delay(EYES_AT)
	_scene_tween.tween_callback(_finish).set_delay(END_AT)

## Esc/Start: direto para a visão. O menu de pausa não abre por baixo.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		_finish()

func _finish() -> void:
	if not _playing:
		return
	_playing = false
	_scene_tween.kill()
	finished.emit()

## Com a tela branca do clarão: a luz da sala volta, as cabeças ficam como estão.
func settle() -> void:
	set_process_input(false)
	for t: Tween in _tweens:
		t.kill()
	_tweens.clear()
	if _dark != null:
		_dark.queue_free()
	var front := _front()
	if front != null:
		front.modulate = Color.WHITE
	var hud := _hud()
	if hud != null:
		hud.modulate.a = 1.0
	GameManager.set_flag(WATCHED_FLAG)
	for i: int in _statues.size():
		_statues[i].z_index = 0
		_heads[i].set_shader_parameter("light_side", 0.0)
		_statues[i].self_modulate = Color.WHITE
		_eyes[i].modulate.a = 0.0
	_stay_turned()

func _stay_turned() -> void:
	for i: int in _statues.size():
		_set_turn(1.0, i)
	var altar := get_node_or_null(altar_path) as ColossoAltar
	if altar != null and not _statues.is_empty(): # os olhos do colosso de perto são do altar
		altar.move_eye.call_deferred(Vector2(FACE_SHIFT.x * _sides[0], FACE_SHIFT.y) * _statues[0].scale)

# ---------------------------------------------------------------- peças
func _track(object: Object, property: String, value: Variant, time: float) -> Tween:
	var t := create_tween()
	t.tween_property(object, property, value, time).set_trans(Tween.TRANS_SINE)
	_tweens.append(t)
	return t

## O colosso surge do escuro e vira a cabeça em trancos, com poeira caindo do capuz.
func _turn(i: int) -> void:
	var statue := _statues[i]
	statue.z_index = 1
	_heads[i].set_shader_parameter("light_side", _sides[i])
	var lit := LIT_NEAR if i == 0 else LIT_FAR
	# `modulate` da cena (névoa) continua valendo: compensa para chegar na cor certa
	var goal := Color(lit.r / statue.modulate.r, lit.g / statue.modulate.g, lit.b / statue.modulate.b, 1.0)
	_track(statue, "self_modulate", goal, 0.7)
	var t := create_tween()
	_tweens.append(t)
	t.tween_interval(0.45)
	var from := 0.0
	for jerk: Vector3 in JERKS:
		t.tween_callback(_grind.bind(i, jerk.x))
		t.tween_method(_set_turn.bind(i), from, jerk.x, jerk.y).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		if jerk.z > 0.0:
			t.tween_interval(jerk.z)
		from = jerk.x

func _set_turn(value: float, i: int) -> void:
	_heads[i].set_shader_parameter("turn", value * _sides[i])
	_heads[i].set_shader_parameter("nod", value)
	_eyes[i].position = FACE + Vector2(FACE_SHIFT.x * _sides[i], FACE_SHIFT.y) * value

func _grind(i: int, amount: float) -> void:
	var at := _statues[i].global_position + FACE * _statues[i].scale
	var far := 0.0 if i == 0 else -9.0
	if amount < 0.5:
		AudioManager.play(&"slab_creak", at, far)
	AudioManager.play(&"rock_tick", at, far)
	if i == 0:
		GameFeel.shake(1.2, 0.16)
	_dust(i)

func _open_eyes() -> void:
	AudioManager.play(&"cine_heartbeat")
	for eye: Sprite2D in _eyes:
		_track(eye, "modulate:a", 1.0, 0.35)

func _front() -> CanvasItem:
	return get_node_or_null(^"../../Foreground") as CanvasItem

func _hud() -> CanvasItem:
	return get_node_or_null(^"../../HUD/Root") as CanvasItem

## Por cima do cenário e por baixo do player, que se ajoelha à luz do altar.
func _build_dark(player: Player) -> void:
	_dark = ColorRect.new()
	_dark.name = "Escuro"
	_dark.color = Color(0.008, 0.012, 0.018, 0.0)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dark.position = Vector2(-700, -900)
	_dark.size = Vector2(2300, 1900)
	var room := player.get_parent()
	room.add_child(_dark)
	room.move_child(_dark, player.get_index())

func _make_eye(statue: Sprite2D, side: float) -> Sprite2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	g.colors = PackedColorArray([Color.WHITE, Color(EYE_COLOR, 0.6), Color(EYE_COLOR, 0.0)])
	var tex := GradientTexture2D.new()
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 48
	tex.height = 48
	tex.gradient = g
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var eye := Sprite2D.new()
	eye.name = "Olhos"
	eye.texture = tex
	eye.material = mat
	eye.position = FACE
	eye.scale = Vector2(1.0 - 0.15 * absf(side), 0.8)
	eye.modulate = Color(1.6, 1.6, 1.6, 0.0)
	statue.add_child(eye)
	return eye

func _dust(i: int) -> void:
	var d := CPUParticles2D.new()
	d.position = FACE + Vector2(0, 40)
	d.one_shot = true
	d.explosiveness = 0.7
	d.amount = 26
	d.lifetime = 1.1
	d.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	d.emission_rect_extents = Vector2(46, 8)
	d.direction = Vector2(0, 1)
	d.spread = 25.0
	d.gravity = Vector2(0, 420)
	d.initial_velocity_min = 10.0
	d.initial_velocity_max = 60.0
	d.scale_amount_min = 0.8
	d.scale_amount_max = 2.2
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	grad.colors = PackedColorArray([Color(0.62, 0.74, 0.74, 0.6), Color(0.5, 0.6, 0.6, 0.0)])
	d.color_ramp = grad
	_statues[i].add_child(d)
	d.emitting = true
	d.finished.connect(d.queue_free)
