extends Node2D
class_name CavernasNaraEcho

## Cristal Dissonante da quest da Nara (Cavernas de Cristal: K1, K5 e K6).
## Repete uma frase cruel da própria Nara com ondas sonoras pulsantes.
## Golpear com qualquer arma/magia (2 golpes) estilhaça o cristal, grava `flag_name`
## no GameManager (`nara_eco_1`, `nara_eco_2`, `nara_eco_3`) e silencia o eco para sempre.

signal silenced(flag_name: String)

const ECHO_FLAGS: Array[String] = ["nara_eco_1", "nara_eco_2", "nara_eco_3"]
const ART_PATH := "res://assets/sprites/world/cavernas/cristal_voz_nara.png"

@export var flag_name: String = "nara_eco_1"
@export var whisper_text: String = "\"Eu só atrapalhava...\""
@export var hits_to_break: int = 2

var _sprite: Sprite2D = null
var _glow: PointLight2D = null
var _hurt_box: HurtBox = null
var _whisper: Label = null
var _hits: int = 0
var _broken: bool = false
var _time: float = 0.0
var _player_near: bool = false
var _rest_pos := Vector2.ZERO

static func count_silenced() -> int:
	var n := 0
	for f: String in ECHO_FLAGS:
		if GameManager.has_flag(f):
			n += 1
	return n

static func all_silenced() -> bool:
	return count_silenced() >= ECHO_FLAGS.size()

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
	_rest_pos = position
	if GameManager.has_flag(flag_name):
		_broken = true
		visible = false
		return

	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	if ResourceLoader.exists(ART_PATH):
		_sprite.texture = load(ART_PATH) as Texture2D
		_sprite.scale = Vector2(0.48, 0.48)
		_sprite.position = Vector2(0, -17)
	# Tom mineral azul-violeta discreto: mistura-se aos cristais das Cavernas sem parecer neon.
	_sprite.modulate = Color(0.62, 0.72, 0.96, 0.96)
	_sprite.z_index = 1
	add_child(_sprite)

	_glow = PointLight2D.new()
	_glow.name = "Glow"
	_glow.texture = _make_glow_tex()
	_glow.texture_scale = 1.25
	_glow.color = Color(0.56, 0.64, 0.94, 1.0)
	_glow.energy = 0.24
	_glow.position = Vector2(0, -16)
	add_child(_glow)

	_hurt_box = HurtBox.new()
	_hurt_box.name = "HurtBox"
	_hurt_box.collision_layer = 8
	_hurt_box.collision_mask = 0
	_hurt_box.add_to_group(&"pogo_obstacle")
	var h_shape := CollisionShape2D.new()
	var h_rect := RectangleShape2D.new()
	h_rect.size = Vector2(40, 48)
	h_shape.shape = h_rect
	h_shape.position = Vector2(0, -22)
	_hurt_box.add_child(h_shape)
	_hurt_box.hurt.connect(_on_hit)
	add_child(_hurt_box)

	var sense := Area2D.new()
	sense.name = "WhisperZone"
	sense.collision_layer = 0
	sense.collision_mask = 1
	sense.monitorable = false
	var s_shape := CollisionShape2D.new()
	var s_circle := CircleShape2D.new()
	s_circle.radius = 135.0
	s_shape.shape = s_circle
	s_shape.position = Vector2(0, -18)
	sense.add_child(s_shape)
	sense.body_entered.connect(func(b: Node2D) -> void:
		if b is Player:
			_player_near = true)
	sense.body_exited.connect(func(b: Node2D) -> void:
		if b is Player:
			_player_near = false)
	add_child(sense)

	_whisper = Label.new()
	_whisper.name = "Whisper"
	_whisper.text = whisper_text
	_whisper.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_whisper.add_theme_font_size_override("font_size", 11)
	_whisper.add_theme_color_override("font_color", Color(0.84, 0.86, 0.98, 0.88))
	_whisper.add_theme_color_override("font_outline_color", Color(0.06, 0.08, 0.14, 0.9))
	_whisper.add_theme_constant_override("outline_size", 3)
	_whisper.position = Vector2(-110, -64)
	_whisper.size = Vector2(220, 24)
	_whisper.modulate.a = 0.0
	_whisper.z_index = 6
	add_child(_whisper)

func _process(delta: float) -> void:
	if _broken:
		return
	_time += delta
	if _glow != null:
		_glow.energy = (0.30 if _player_near else 0.18) + 0.08 * sin(_time * 3.0)
	if _whisper != null:
		var target_a := 0.88 if _player_near else 0.0
		_whisper.modulate.a = move_toward(_whisper.modulate.a, target_a, delta * 2.2)
		_whisper.position.y = -64.0 + sin(_time * 2.2) * 2.0
	queue_redraw()

func _draw() -> void:
	if _broken or not _player_near:
		return
	# Ondas sutis aparecem apenas quando o jogador chega perto e escuta o sussurro do cristal.
	for i in 2:
		var phase := fmod(_time * 0.65 + i * 0.5, 1.0)
		var radius := lerpf(12.0, 46.0, phase)
		var alpha := (1.0 - phase) * 0.28
		draw_arc(Vector2(0, -18), radius, 0.0, TAU, 24, Color(0.68, 0.74, 0.98, alpha), 1.2)

func _on_hit(_amount: int, _source_position: Vector2) -> void:
	if _broken:
		return
	_hits += 1
	if _hits < hits_to_break:
		AudioManager.play(&"hit_stone", global_position)
		GameFeel.shake(2.5, 0.14)
		var tw := create_tween()
		tw.tween_property(self, "position:x", _rest_pos.x + 4.0, 0.04)
		tw.tween_property(self, "position:x", _rest_pos.x - 4.0, 0.04)
		tw.tween_property(self, "position:x", _rest_pos.x, 0.04)
		if _sprite != null:
			_sprite.modulate = Color(1.0, 0.75, 1.0, 1.0)
			tw.parallel().tween_property(_sprite, "modulate", Color(0.95, 0.52, 0.98, 1.0), 0.18)
		return
	break_echo()

## Quebra o cristal dissonante e grava a flag no save (também chamado pelos testes).
func break_echo() -> void:
	if _broken:
		return
	_broken = true
	if _hurt_box != null:
		_hurt_box.set_deferred("monitorable", false)
		_hurt_box.set_deferred("monitoring", false)
	if _sprite != null:
		_sprite.visible = false
	if _glow != null:
		_glow.visible = false
	if _whisper != null:
		_whisper.visible = false
	queue_redraw()
	GameManager.set_flag(flag_name)
	GameManager.save_progress()
	AudioManager.play(&"crystal_break", global_position)
	GameFeel.shake(5.0, 0.28)
	_spawn_shatter()
	var total := count_silenced()
	var sub := "Os três ecos cruéis calaram" if total >= ECHO_FLAGS.size() else "%d de %d silenciados" % [total, ECHO_FLAGS.size()]
	get_tree().call_group("rest_menu", "show_banner", "Eco Dissonante Silenciado", sub)
	silenced.emit(flag_name)

func _spawn_shatter() -> void:
	var p := CPUParticles2D.new()
	p.position = Vector2(0, -24)
	p.z_index = 5
	p.one_shot = true
	p.explosiveness = 0.92
	p.amount = 28
	p.lifetime = 0.85
	p.direction = Vector2(0, -1)
	p.spread = 160.0
	p.initial_velocity_min = 65.0
	p.initial_velocity_max = 175.0
	p.gravity = Vector2(0, 340.0)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.5
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.92, 0.56, 1.0, 1.0), Color(0.55, 0.86, 0.96, 0.0)])
	p.color_ramp = grad
	add_child(p)
	p.emitting = true
	get_tree().create_timer(1.1).timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free())
