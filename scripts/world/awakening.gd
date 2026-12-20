extends Node2D
class_name Awakening

## O despertar da sala 0 (Leito de Cinzas), logo depois da intro. Fica no chão, onde o player nasce.
## O Eco-Vagante se forma de um monte de cinza (animação "wake" do player):
##   tela preta e batidas de coração → a tela clareia sobre a cinza → ecos teal vêm de longe e entram
##   nela → clarão, o corpo se forma → caído, se apoia, fica de joelhos e respira → levanta →
##   o controle volta, a HUD entra suavemente e aparece o letreiro "Ruínas Cinzentas".
## Enquanto isso o player não anda nem leva dano (PlayerTransition.hold) e a HUD fica escondida.
## Atacar, pular ou interagir (depois de SKIP_AFTER s) apressa: vai direto ao fim.
## Só acontece uma vez: marca-se como "coletado" (sem salvar), e o GameManager o apaga ao voltar à sala.

signal finished

## Tempos da sequência (s). FORM_AT tem de bater com o quadro de clarão da animação "wake" do player
## (scenes/player/player.tscn) e WAKE_LENGTH com o tamanho dela.
const REVEAL_TIME := 3.0
const HEARTBEATS: Array[float] = [0.5, 1.9]
const GATHER_AT := 0.9
const FORM_AT := 3.2
const WAKE_LENGTH := 8.0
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
	_hud = get_parent().get_node_or_null("HUD") as CanvasLayer
	if _hud != null:
		_hud.visible = false
	_camera = get_viewport().get_camera_2d()
	if _camera != null:
		_base_zoom = _camera.zoom
		_camera.zoom = _base_zoom * ZOOM_FACTOR
	_build_effects()

	_tween = create_tween()
	_tween.tween_property(_black, "color:a", 0.0, REVEAL_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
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
	_black.color = Color.BLACK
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
	_glow.position = Vector2(0, 18) # o nó fica no centro do player; a cinza está no chão (+28)
	_glow.scale = Vector2.ONE * 0.12
	_glow.modulate = Color(TEAL, 0.35)
	add_child(_glow)

	_gather = CPUParticles2D.new()
	_gather.material = add
	_gather.texture = GLOW
	_gather.emitting = false
	_gather.amount = 60
	_gather.lifetime = 1.6
	_gather.local_coords = false
	_gather.position = Vector2(0, 14)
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
	add_child(_gather)

func _show_skip_hint() -> void:
	if _skip_label == null or not _running:
		return
	var t := create_tween()
	t.tween_property(_skip_label, "modulate:a", 1.0, 0.8)

func _process(delta: float) -> void:
	if not _running:
		return
	_time += delta
	if _time < FORM_AT:
		# a cinza "respira" cada vez mais forte enquanto os ecos chegam
		var k := _time / FORM_AT
		_glow.modulate.a = 0.25 + 0.3 * k + 0.12 * sin(_time * (3.0 + 6.0 * k))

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
	AudioManager.play(&"wake_gather", global_position)

## Clarão: o corpo se forma de uma vez e a câmera abre suavemente para o quadro normal.
func _form() -> void:
	_gather.emitting = false
	AudioManager.play(&"wake_form", global_position)
	GameFeel.shake(3.0, 0.35)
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
	_black.color.a = 0.0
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
