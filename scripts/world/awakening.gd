extends Node2D
class_name Awakening

## O despertar da sala 0 (Leito de Cinzas), logo depois da intro. Fica no chão, onde o player nasce.
## O Eco-Vagante se forma de um monte de cinza (animação "wake" do player):
##   tudo preto; uma brasa acende a cada batida e mostra só a cinza → ecos teal vêm do escuro e entram
##   nela → clarão, o corpo se forma, e é a luz dele que vai abrindo o escuro e revelando o cenário →
##   caído, se apoia, fica de joelhos e respira → levanta → o controle volta, a HUD entra suavemente
##   e aparece o letreiro "Ruínas Cinzentas".
## Enquanto isso o player não anda nem leva dano (PlayerTransition.hold) e a HUD fica escondida.
## Atacar, pular ou interagir (depois de SKIP_AFTER s) apressa: vai direto ao fim.
## Só acontece uma vez: marca-se como "coletado" (sem salvar), e o GameManager o apaga ao voltar à sala.

signal finished

## Tempos da sequência (s). Durante PRELUDE a animação "wake" do player espera no 1º quadro (a cinza);
## FORM_AT - PRELUDE tem de bater com o clarão dela (3,2 s, scenes/player/player.tscn) e
## WAKE_LENGTH - PRELUDE com o tamanho dela (8 s).
const PRELUDE := 2.4
const HEARTBEATS: Array[float] = [0.5, 1.8, 3.1, 4.4]
const GATHER_AT := PRELUDE + 0.9
const FORM_AT := PRELUDE + 3.2
const WAKE_LENGTH := PRELUDE + 8.0
## Alcance da luz do Eco no escuro (px da tela) em cada momento; no clarão ela cresce em BODY_LIGHT_TIME s.
## O resto do cenário (o fundo) volta por último, em AMBIENT_TIME s, começando AMBIENT_DELAY s depois do clarão.
const EMBER_LIGHT := 38.0
const GATHER_LIGHT := 70.0
const BODY_LIGHT := 430.0
const BODY_LIGHT_TIME := 3.4
const AMBIENT_DELAY := 0.8
const AMBIENT_TIME := 3.9
const DARK_SHADER: Shader = preload("res://assets/shaders/awakening_dark.gdshader")
const SKIP_AFTER := 1.0
const HUD_FADE_TIME := 0.65
const ZOOM_FACTOR := 1.14
const TEAL := Color(0.45, 0.95, 0.9)
const GLOW: Texture2D = preload("res://assets/cutscenes/brilho_eco.tres")
const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")

@export var area_name: String = "Ruínas Cinzentas"
@export var place_name: String = "Leito de Cinzas"

var _player: Player
var _visuals: PlayerVisuals
var _hud: CanvasLayer
var _camera: Camera2D
var _base_zoom: Vector2 = Vector2(1.5, 1.5)
var _black: ColorRect
var _dark: ShaderMaterial
## Camada da brasa e dos ecos: acompanha o mundo, mas fica por cima do escuro.
var _light_layer: CanvasLayer
var _dark_tween: Tween
## Névoas da frente: esperam o clarão, senão cobrem o monte de cinza.
var _fogs: Array[CanvasItem] = []
var _skip_label: Label
var _overlay: CanvasLayer
var _gather: CPUParticles2D
var _glow: Sprite2D
var _tween: Tween
var _zoom_tween: Tween
var _time: float = 0.0
var _running: bool = false

func _ready() -> void:
	_start.call_deferred() # depois do begin_level da sala (que apaga este nó se já aconteceu)

func _start() -> void:
	if is_queued_for_deletion():
		return
	_player = get_parent().get_node_or_null("Player") as Player
	if _player == null or GameManager.is_collected(self):
		queue_free()
		return
	GameManager.mark_collected(self)
	_running = true
	_player.transition.hold()
	_visuals = _player.get_node("Visuals") as PlayerVisuals
	_visuals.play_scripted(&"wake")
	_visuals.animation_player.speed_scale = 0.0 # espera no monte de cinza até o fim do PRELUDE
	_hud = get_parent().get_node_or_null("HUD") as CanvasLayer
	if _hud != null:
		_hud.visible = false
	_camera = get_viewport().get_camera_2d()
	if _camera != null:
		_base_zoom = _camera.zoom
		_camera.zoom = _base_zoom * ZOOM_FACTOR
	for path: String in ["Foreground/FogMid", "Foreground/FogFront"]:
		var fog := get_parent().get_node_or_null(path) as CanvasItem
		if fog != null:
			fog.modulate.a = 0.0
			_fogs.append(fog)
	_build_effects()

	_tween = create_tween()
	_tween.tween_callback(_open_dark.bind(EMBER_LIGHT, 1.6)).set_delay(HEARTBEATS[0])
	_tween.parallel().tween_callback(_wake_body).set_delay(PRELUDE)
	for beat: float in HEARTBEATS:
		_tween.parallel().tween_callback(AudioManager.play.bind(&"cine_heartbeat")).set_delay(beat)
	_tween.parallel().tween_callback(_begin_gather).set_delay(GATHER_AT)
	_tween.parallel().tween_callback(_show_skip_hint).set_delay(SKIP_AFTER + 0.6)
	_tween.parallel().tween_callback(_form).set_delay(FORM_AT)
	_tween.parallel().tween_callback(_finish).set_delay(WAKE_LENGTH)

func _build_effects() -> void:
	_overlay = CanvasLayer.new()
	_overlay.layer = 80
	add_child(_overlay)
	_black = ColorRect.new()
	_dark = ShaderMaterial.new()
	_dark.shader = DARK_SHADER
	_dark.set_shader_parameter("reach", 1.0)
	_dark.set_shader_parameter("ambient", 0.0)
	_black.material = _dark
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(_black)

	_skip_label = Label.new()
	_skip_label.theme = THEME
	_skip_label.text = "Pular"
	_skip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_skip_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_skip_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_skip_label.offset_left = -180.0
	_skip_label.offset_top = -46.0
	_skip_label.offset_right = -24.0
	_skip_label.offset_bottom = -18.0
	_skip_label.add_theme_font_size_override("font_size", 14)
	_skip_label.add_theme_color_override("font_color", Color(0.82, 0.80, 0.72, 0.55))
	_skip_label.modulate.a = 0.0
	_skip_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(_skip_label)

	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow = Sprite2D.new()
	_glow.texture = GLOW
	_glow.material = add
	_glow.position = global_position + Vector2(0, 18) # o nó fica no centro do player; a cinza está no chão (+28)
	_glow.scale = Vector2.ONE * 0.12
	_glow.modulate = Color(TEAL, 0.0)
	_light_layer = CanvasLayer.new()
	_light_layer.layer = 81
	_light_layer.follow_viewport_enabled = true
	add_child(_light_layer)
	_light_layer.add_child(_glow)

	_gather = CPUParticles2D.new()
	_gather.material = add
	_gather.texture = GLOW
	_gather.emitting = false
	_gather.amount = 60
	_gather.lifetime = 1.6
	_gather.local_coords = false
	_gather.position = global_position + Vector2(0, 14)
	_gather.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE_SURFACE
	_gather.emission_sphere_radius = 150.0
	_gather.gravity = Vector2.ZERO
	_gather.radial_accel_min = -150.0
	_gather.radial_accel_max = -110.0
	_gather.orbit_velocity_min = 0.05
	_gather.orbit_velocity_max = 0.15
	_gather.scale_amount_min = 0.008
	_gather.scale_amount_max = 0.02
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.3, 0.85, 1.0])
	ramp.colors = PackedColorArray([Color(TEAL, 0.0), TEAL, TEAL, Color(TEAL, 0.0)])
	_gather.color_ramp = ramp
	_light_layer.add_child(_gather)
	_follow_glow()

## A cinza começa a se mexer.
func _wake_body() -> void:
	_visuals.animation_player.speed_scale = 1.0

## A luz do Eco passa a alcançar `reach` px em `time` s.
func _open_dark(reach: float, time: float) -> void:
	if _dark_tween != null:
		_dark_tween.kill()
	_dark_tween = create_tween()
	_dark_tween.tween_property(_dark, "shader_parameter/reach", reach, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

## O centro do escuro segue a brasa na tela (a câmera se move e muda o zoom).
func _follow_glow() -> void:
	_dark.set_shader_parameter("center", get_viewport().get_canvas_transform() * _glow.position)
	_dark.set_shader_parameter("size", get_viewport().get_visible_rect().size)

func _show_skip_hint() -> void:
	if _skip_label == null or not _running:
		return
	var t := create_tween()
	t.tween_property(_skip_label, "modulate:a", 1.0, 0.8)

func _process(delta: float) -> void:
	if not _running:
		return
	_time += delta
	_follow_glow()
	if _time < FORM_AT:
		# a brasa acende a cada batida do coração e fica um pouco mais forte a cada uma
		var beat := 0.0
		for at: float in HEARTBEATS:
			if _time >= at:
				beat = exp(-(_time - at) * 2.2)
		var k := _time / FORM_AT
		_glow.modulate.a = clampf((_time - HEARTBEATS[0]) / 0.15, 0.0, 1.0) * (0.2 + 0.35 * k + 0.45 * beat)

func _unhandled_input(event: InputEvent) -> void:
	if not _running or _time < SKIP_AFTER:
		return
	for action: StringName in [&"attack", &"jump", &"interact"]:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			skip()
			return

func _begin_gather() -> void:
	_gather.emitting = true
	_open_dark(GATHER_LIGHT, 2.0)
	AudioManager.play(&"wake_gather", global_position)

## Clarão: o corpo se forma de uma vez e a câmera abre suavemente para o quadro normal.
func _form() -> void:
	_gather.emitting = false
	AudioManager.play(&"wake_form", global_position)
	GameFeel.shake(3.0, 0.35)
	_open_dark(BODY_LIGHT, BODY_LIGHT_TIME)
	_dark_tween.parallel().tween_property(_dark, "shader_parameter/ambient", 1.0, AMBIENT_TIME) \
		.set_delay(AMBIENT_DELAY).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	for fog: CanvasItem in _fogs:
		_dark_tween.parallel().tween_property(fog, "modulate:a", 1.0, AMBIENT_TIME).set_delay(AMBIENT_DELAY)
	var t := create_tween()
	_glow.modulate = Color(TEAL, 1.0)
	t.tween_property(_glow, "scale", Vector2.ONE * 0.5, 0.5).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(_glow, "modulate:a", 0.0, 0.9)
	if is_instance_valid(_camera):
		_zoom_tween = create_tween()
		_zoom_tween.tween_property(_camera, "zoom", _base_zoom, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

## Pula para o fim (o jogador apertou um botão).
func skip() -> void:
	if not _running:
		return
	if _tween != null:
		_tween.kill()
	if _zoom_tween != null:
		_zoom_tween.kill()
	if is_instance_valid(_camera):
		_camera.zoom = _base_zoom
	if _dark_tween != null:
		_dark_tween.kill()
	_black.visible = false
	for fog: CanvasItem in _fogs:
		fog.modulate.a = 1.0
	_wake_body()
	_gather.emitting = false
	_glow.visible = false
	_visuals.finish_scripted_animation()
	_finish()

func _finish() -> void:
	if not _running:
		return
	_running = false
	if is_instance_valid(_camera) and (_zoom_tween == null or not _zoom_tween.is_running()):
		_camera.zoom = _base_zoom
	_visuals.end_scripted()
	_player.transition.release()
	if _hud != null:
		_hud.visible = true
		var hud_root := _hud.get_node_or_null("Root") as Control
		if hud_root != null:
			hud_root.modulate.a = 0.0
			var ht := _hud.create_tween()
			ht.tween_property(hud_root, "modulate:a", 1.0, HUD_FADE_TIME).set_trans(Tween.TRANS_SINE)
	AreaTitle.show_title(get_parent(), area_name, place_name)
	finished.emit()
	_overlay.queue_free()

func is_running() -> bool:
	return _running
