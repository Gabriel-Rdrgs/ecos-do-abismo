extends Node2D
class_name CristalFarewell

## Cavernas, K7: a morte do Cristal Vivo (cena de sala, `proposta_cutscenes.md`, parte 3), em dois tempos.
## 1. Ele cai: o núcleo se solta do corpo e rola para o chão. Os cristais da sala se apagam um a um, dos mais longe
##    para os mais perto, e por fim o corpo dele, das pontas para o meio. Só o núcleo fica aceso; `finished_dying` faz
##    a Garra aparecer (CavernasReward). O player continua solto.
## 2. Depois da Garra (VisionTrigger, `prelude_path`): o núcleo bate mais devagar e se apaga. Escuro. Dele nasce o
##    clarão da visão. Esc/Start pula.
## Os cristais ficam apagados para sempre. Entre 1 e 2 a sala continua escura (também ao voltar para ela).
## Origem = o chão, no meio do corpo.

## A sala se apagou (a recompensa aparece).
signal finished_dying
## O núcleo virou clarão (a visão começa).
signal finished

const A := preload("res://scripts/enemy/cavernas_cristal_vivo_art.gd")
const OFF_SHADER: Shader = preload("res://assets/shaders/cristal_apaga.gdshader")
const TEAL := Color(0.45, 1.0, 0.95)
const DARK := Color(0.008, 0.014, 0.022)
## O escuro com só o núcleo aceso, e o da visão nascendo.
const DARK_ALPHA := 0.78
const DARK_VISION := 0.95
const FRONT_DARK := Color(0.2, 0.24, 0.28, 0.5)
## Quanto se vê dos cristais apagados: no escuro e, depois, com a sala clara.
const OFF_IN_DARK := 0.13
const OFF_IN_LIGHT := 0.55
const CORE_HOLE := Vector2(0, -120)
const CORE_FLOOR := Vector2(78, -21)
const CORE_SCALE := 0.19
const FALL_AT := 1.0
const FIRST_AT := 2.0
const STEP_TIME := 0.56
const BODY_TIME := 1.6
const STILL_TIME := 0.8
## A borda apagada do corpo (px da arte, a partir do buraco do núcleo).
const BODY_EDGE := 640.0

@export var boss_path: NodePath
@export var vision_path: NodePath
@export var crystal_paths: Array[NodePath] = []

var _crystals: Array[CanvasItem] = []
var _materials: Array[ShaderMaterial] = []
var _body: Sprite2D
var _body_material: ShaderMaterial
var _core: Sprite2D
var _glow: Sprite2D
var _birth: Sprite2D
var _dark: ColorRect
var _pulse: Tween
var _scene: Tween
var _tweens: Array[Tween] = []
var _playing: bool = false
var _quiet_id: StringName = &""

func _ready() -> void:
	set_process_input(false)
	for path: NodePath in crystal_paths:
		var crystal := get_node_or_null(path) as Node2D
		if crystal != null:
			_crystals.append(crystal)
	_crystals.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		return absf(a.global_position.x - global_position.x) > absf(b.global_position.x - global_position.x))
	for crystal: CanvasItem in _crystals:
		var m := _off_material()
		crystal.material = m
		_materials.append(m)
	if GameManager.has_flag(CavernasCristalVivo.DEFEATED_FLAG):
		_show_after.call_deferred()
		return
	var boss := get_node_or_null(boss_path) as CavernasCristalVivo
	if boss != null:
		boss.died.connect(_on_boss_died.bind(boss))

# ---------------------------------------------------------------- 1. a sala se apaga
func _on_boss_died(boss: CavernasCristalVivo) -> void:
	_build_remains()
	boss.visual.visible = false # o corpo quebrado daqui toma o lugar
	boss.hand.create_tween().tween_property(boss.hand, "modulate:a", 0.0, 0.7)
	_core.position = CORE_HOLE
	_core.scale = Vector2.ONE * 0.5
	_quiet_id = AudioManager.ambience_id()
	AudioManager.play_ambience(&"", 0.5)
	_build_dark()
	var steps := _crystals.size()
	var body_at := FIRST_AT + STEP_TIME * steps
	var t := create_tween().set_parallel()
	t.tween_callback(_drop_core).set_delay(FALL_AT)
	for i: int in steps:
		t.tween_callback(_put_out.bind(i, float(i + 1) / float(steps + 1))).set_delay(FIRST_AT + STEP_TIME * i)
	t.tween_callback(_put_out_body).set_delay(body_at)
	t.tween_callback(_end_dying).set_delay(body_at + BODY_TIME + STILL_TIME)

## O núcleo cai do buraco, quica uma vez e rola até parar.
func _drop_core() -> void:
	var t := _core.create_tween()
	t.tween_property(_core, "position:y", CORE_FLOOR.y, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(AudioManager.play.bind(&"queda_cristal_warn", _core.global_position, 4.0))
	t.tween_callback(GameFeel.shake.bind(2.0, 0.15))
	t.tween_property(_core, "position:y", CORE_FLOOR.y - 18.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(_core, "position:y", CORE_FLOOR.y, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_core.create_tween().tween_property(_core, "scale", Vector2.ONE * CORE_SCALE, 0.34)
	var roll := _core.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	roll.tween_property(_core, "position:x", CORE_FLOOR.x, 1.3).set_delay(0.2)
	roll.tween_property(_core, "rotation", 3.4, 1.3).set_delay(0.2)

## Um cristal brilha pela última vez e se apaga; a sala escurece um passo.
func _put_out(i: int, amount: float) -> void:
	var m := _materials[i]
	AudioManager.play(&"queda_cristal_warn", (_crystals[i] as Node2D).global_position, 1.0)
	var t := create_tween()
	t.tween_property(m, "shader_parameter/flash", 0.9, 0.12)
	t.tween_property(m, "shader_parameter/flash", 0.0, 0.1)
	t.parallel().tween_property(m, "shader_parameter/lit", 0.0, 0.34).set_ease(Tween.EASE_IN)
	_darken(amount, STEP_TIME)

func _put_out_body() -> void:
	AudioManager.play(&"cristal_vivo_core", global_position, -3.0)
	create_tween().tween_property(_body_material, "shader_parameter/edge", 0.0, BODY_TIME)
	_darken(1.0, BODY_TIME)

func _darken(amount: float, time: float) -> void:
	create_tween().tween_method(_set_dark, _dark.color.a, DARK_ALPHA * amount, time)
	var front := _front()
	if front != null:
		front.create_tween().tween_property(front, "modulate", Color.WHITE.lerp(FRONT_DARK, amount), time)

func _end_dying() -> void:
	_restore_ambience(3.0)
	finished_dying.emit()

## Saiu da sala no meio da cena: o ambiente volta com a próxima.
func _exit_tree() -> void:
	_restore_ambience(1.0)

func _restore_ambience(fade: float) -> void:
	if _quiet_id != &"" and AudioManager.ambience_id() == &"":
		AudioManager.play_ambience(_quiet_id, fade)
	_quiet_id = &""

# ---------------------------------------------------------------- 2. a visão nasce do último
## Chamado pela VisionTrigger, com o player já ajoelhado.
func play(_player: Player) -> void:
	_playing = true
	set_process_input(true)
	AudioManager.play_music(&"", 1.2)
	var hud := _hud()
	if hud != null:
		_track(hud, "modulate:a", 0.0, 0.8)
	_tweens.append(create_tween())
	_tweens.back().tween_method(_set_dark, _dark.color.a, DARK_VISION, 1.6)
	_pulse.kill()
	_scene = create_tween()
	var weaker := 1.0
	for rest: float in [0.55, 0.8]: # bate duas vezes, cada vez mais fraco
		_scene.tween_callback(AudioManager.play.bind(&"cine_heartbeat"))
		_scene.tween_method(_set_core_light, weaker, weaker * 1.35, 0.14)
		weaker *= 0.55
		_scene.tween_method(_set_core_light, weaker * 2.4, weaker, rest)
	_scene.tween_method(_set_core_light, weaker, 0.0, 0.7)
	_scene.tween_interval(0.9) # escuro
	_scene.tween_callback(func() -> void: _birth.visible = true)
	_scene.tween_property(_birth, "scale", Vector2.ONE * 0.35, 0.5).from(Vector2.ONE * 0.02).set_ease(Tween.EASE_OUT)
	_scene.tween_property(_birth, "scale", Vector2.ONE * 9.0, 1.0).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	_scene.parallel().tween_callback(_finish).set_delay(0.45)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		_scene.kill()
		_finish()

func _finish() -> void:
	if not _playing:
		return
	_playing = false
	set_process_input(false)
	finished.emit()

## Com a tela branca do clarão: a luz da sala volta, mas os cristais ficam apagados.
func settle() -> void:
	set_process_input(false)
	if _scene != null:
		_scene.kill()
	for t: Tween in _tweens:
		t.kill()
	_tweens.clear()
	_dark.queue_free()
	_dark = null
	var front := _front()
	if front != null:
		front.modulate = Color.WHITE
	var hud := _hud()
	if hud != null:
		hud.modulate.a = 1.0
	_birth.visible = false
	_all_off(OFF_IN_LIGHT)
	_core_off()

# ---------------------------------------------------------------- voltando à sala
func _show_after() -> void:
	_build_remains()
	_core.position = CORE_FLOOR
	_core.scale = Vector2.ONE * CORE_SCALE
	_core.rotation = 3.4
	var vision := get_node_or_null(vision_path)
	if vision == null or vision.is_queued_for_deletion() or GameManager.is_collected(vision):
		_all_off(OFF_IN_LIGHT)
		_core_off()
		return
	_build_dark() # ainda falta a visão: a sala espera no escuro
	_set_dark(DARK_ALPHA)
	_all_off(OFF_IN_DARK)
	var front := _front()
	if front != null:
		front.modulate = FRONT_DARK

func _all_off(level: float) -> void:
	for m: ShaderMaterial in _materials + [_body_material]:
		m.set_shader_parameter("lit", 0.0)
		m.set_shader_parameter("flash", 0.0)
		m.set_shader_parameter("off_level", level)

func _core_off() -> void:
	_pulse.kill()
	_glow.visible = false
	_core.self_modulate = Color.WHITE
	var m := _off_material()
	m.set_shader_parameter("lit", 0.0)
	m.set_shader_parameter("off_level", OFF_IN_LIGHT)
	_core.material = m

# ---------------------------------------------------------------- peças
func _off_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = OFF_SHADER
	m.set_shader_parameter("lit", 1.0)
	m.set_shader_parameter("flash", 0.0)
	m.set_shader_parameter("gain", 1.0)
	m.set_shader_parameter("edge", 100000.0)
	m.set_shader_parameter("off_level", OFF_IN_DARK)
	return m

func _build_remains() -> void:
	_body = Sprite2D.new()
	_body.name = "Corpo"
	_body.texture = load(A.DIR + "corpo_quebrado.png")
	_body.centered = false
	_body.offset = Vector2(-A.BODY_HOLE_X, -_body.texture.get_height())
	_body.scale = Vector2(0.5, 0.5 * A.BODY_SIZE.y / _body.texture.get_height())
	_body_material = _off_material()
	_body_material.set_shader_parameter("center", CORE_HOLE / _body.scale)
	_body_material.set_shader_parameter("edge", BODY_EDGE)
	_body.material = _body_material
	add_child(_body)
	_glow = _make_glow(Color(TEAL, 0.5), 1.0)
	_glow.name = "Luz"
	_core = Sprite2D.new()
	_core.name = "Nucleo"
	_core.texture = load(A.DIR + "nucleo_aberto.png")
	add_child(_core)
	_core.add_child(_glow)
	_glow.scale = Vector2.ONE * 9.0 # a luz dele no chão e no corpo
	_birth = _make_glow(Color.WHITE, 1.0)
	_birth.name = "Clarao"
	_birth.position = CORE_FLOOR
	_birth.z_index = 5 # por cima do player
	_birth.visible = false
	add_child(_birth)
	_pulse = create_tween().set_loops()
	_pulse.tween_method(_set_core_light, 0.75, 1.1, 1.1).set_trans(Tween.TRANS_SINE)
	_pulse.tween_method(_set_core_light, 1.1, 0.75, 1.1).set_trans(Tween.TRANS_SINE)

func _set_core_light(value: float) -> void:
	var v := 0.1 + 0.9 * value
	_core.self_modulate = Color(v, v, v)
	_glow.modulate.a = value

func _make_glow(color: Color, strength: float) -> Sprite2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
	g.colors = PackedColorArray([Color(color, color.a * strength), Color(color, color.a * 0.45 * strength),
		Color(color, color.a * 0.1 * strength), Color(color, 0.0)])
	var tex := GradientTexture2D.new()
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 256
	tex.height = 256
	tex.gradient = g
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var s := Sprite2D.new()
	s.texture = tex
	s.material = mat
	return s

## Por cima do cenário; por baixo do corpo, da recompensa, dos pilares e do player.
func _build_dark() -> void:
	_dark = ColorRect.new()
	_dark.name = "Escuro"
	_dark.color = Color(DARK, 0.0)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dark.position = global_position - Vector2(1900, 1700)
	_dark.size = Vector2(3800, 2400)
	get_parent().add_child(_dark)
	get_parent().move_child(_dark, get_index())

## O escuro passa por cima dos cristais do fundo: os que ainda estão acesos compensam.
func _set_dark(alpha: float) -> void:
	_dark.color.a = alpha
	for i: int in _crystals.size():
		if not _crystals[i] is StaticBody2D:
			_materials[i].set_shader_parameter("gain", 1.0 / (1.0 - alpha))

func _track(object: Object, property: String, value: Variant, time: float) -> void:
	var t := create_tween()
	t.tween_property(object, property, value, time).set_trans(Tween.TRANS_SINE)
	_tweens.append(t)

func _front() -> CanvasItem:
	return get_node_or_null(^"../Foreground") as CanvasItem

func _hud() -> CanvasItem:
	return get_node_or_null(^"../HUD/Root") as CanvasItem
