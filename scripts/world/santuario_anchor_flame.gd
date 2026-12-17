extends Node2D
class_name SantuarioAnchorFlame

## A chama da Âncora principal do Santuário (Praça), no lugar do sprite pequeno da Âncora comum.
## Filha da `Visual/Flame` da Âncora (o build_santuario.gd a põe lá e apaga o desenho do sprite com
## self_modulate): assim ela aparece e some junto com a chama (só depois do primeiro descanso) e cresce
## junto no clarão do descanso. `scale` desfaz a escala da Flame: aqui, 1 unidade = 1 px do jogo.
## O ponto (0, 0) é a base da chama, dentro da bacia do altar.
## Montada no código: o fogo (shader santuario_chama_ancora), o halo que pulsa, as brasas que sobem,
## a luz que treme no cenário (PointLight2D) e o crepitar baixo (ancora_fogo.ogg, CC0, ver CREDITS.md).

const SHADER: Shader = preload("res://assets/shaders/santuario_chama_ancora.gdshader")
const FIRE_SOUND := "res://assets/audio/ambience/ancora_fogo.ogg"
const TEAL := Color(0.42, 0.93, 0.86)
const GOLD := Color(0.9, 0.7, 0.36)
## Tamanho da textura branca onde o shader desenha (só dá o retângulo e o UV de 0 a 1).
const BLANK := Vector2(16, 32)

## Tamanho do fogo (px).
@export var flame_size := Vector2(56, 84)
## Força da luz no cenário e o quanto ela treme.
@export var light_energy := 0.32
@export var light_flicker := 0.12
## Volume do crepitar (dB) e até onde ele se ouve (px).
@export var sound_db := -12.0
@export var sound_distance := 700.0

var light: PointLight2D
var halo: Sprite2D
var embers: CPUParticles2D
var sound: AudioStreamPlayer2D
var _layers: Array[Sprite2D] = []
var _time := 0.0

func _ready() -> void:
	_build()
	visibility_changed.connect(_on_visibility_changed)
	_on_visibility_changed()

func _build() -> void:
	halo = Sprite2D.new()
	halo.name = "Halo"
	halo.texture = _radial(128, Color(TEAL, 0.22), Color(TEAL, 0.0))
	halo.material = _additive()
	halo.position = Vector2(0, -flame_size.y * 0.35)
	halo.scale = Vector2(1.6, 1.5)
	add_child(halo)

	# duas camadas do mesmo fogo, com sementes e tamanhos diferentes: o contorno não se repete
	for i in 2:
		var s := Sprite2D.new()
		s.name = "Fogo%d" % i
		s.texture = _blank()
		var mat := ShaderMaterial.new()
		mat.shader = SHADER
		mat.set_shader_parameter("seed", 17.3 * i)
		mat.set_shader_parameter("speed", 1.5 + 0.35 * i)
		mat.set_shader_parameter("intensity", 1.0 if i == 0 else 0.55)
		s.material = mat
		var size := flame_size * (1.0 if i == 0 else 0.72)
		s.scale = Vector2(size.x / BLANK.x, size.y / BLANK.y)
		s.position = Vector2(0, -size.y * 0.5 + 6.0) # a base afunda um pouco na bacia
		add_child(s)
		_layers.append(s)

	embers = CPUParticles2D.new()
	embers.name = "Brasas"
	embers.amount = 18
	embers.lifetime = 2.2
	embers.preprocess = 2.0
	embers.local_coords = false
	embers.texture = _radial(16, Color(1, 1, 1, 1), Color(1, 1, 1, 0))
	embers.material = _additive()
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(12, 4)
	embers.position = Vector2(0, -10)
	embers.direction = Vector2(0, -1)
	embers.spread = 18.0
	embers.gravity = Vector2(0, -14)
	embers.initial_velocity_min = 18.0
	embers.initial_velocity_max = 46.0
	embers.tangential_accel_min = -12.0
	embers.tangential_accel_max = 12.0
	embers.scale_amount_min = 0.14
	embers.scale_amount_max = 0.32
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.86, 0.55, 1.0))
	ramp.set_color(1, Color(TEAL, 0.0))
	ramp.add_point(0.45, Color(GOLD, 0.8))
	embers.color_ramp = ramp
	add_child(embers)

	light = PointLight2D.new()
	light.name = "Luz"
	light.texture = _radial(256, Color(1, 1, 1, 1), Color(1, 1, 1, 0))
	light.texture_scale = 1.5
	light.color = Color(0.3, 0.85, 0.8)
	light.energy = light_energy
	light.position = Vector2(0, -flame_size.y * 0.4)
	add_child(light)

	sound = AudioStreamPlayer2D.new()
	sound.name = "Crepitar"
	var ogg := load(FIRE_SOUND) as AudioStreamOggVorbis
	if ogg != null:
		ogg = ogg.duplicate() as AudioStreamOggVorbis
		ogg.loop = true
		sound.stream = ogg
	sound.bus = &"Ambience"
	sound.volume_db = sound_db
	sound.max_distance = sound_distance
	sound.attenuation = 1.6
	add_child(sound)

func _process(delta: float) -> void:
	_time += delta
	# luz e halo respiram juntos, com dois senos fora de compasso (o fogo não pisca em ritmo)
	var f := sin(_time * 7.3) * 0.55 + sin(_time * 12.7 + 1.7) * 0.3 + sin(_time * 2.1) * 0.15
	light.energy = light_energy * (1.0 + light_flicker * f)
	halo.modulate.a = 0.8 + 0.2 * f
	_layers[1].rotation = sin(_time * 1.3) * 0.05

func _on_visibility_changed() -> void:
	var on := is_visible_in_tree()
	set_process(on)
	embers.emitting = on
	if sound.stream == null:
		return
	if on and not sound.playing:
		sound.play(randf() * sound.stream.get_length())
	elif not on:
		sound.stop()

func _additive() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m

## Retângulo branco (ImageTexture de verdade: uma GradientTexture2D pequena não dá UV de 0 a 1).
func _blank() -> ImageTexture:
	var img := Image.create_empty(int(BLANK.x), int(BLANK.y), false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	return ImageTexture.create_from_image(img)

## Textura redonda: `inner` no meio, `outer` na borda.
func _radial(size: int, inner: Color, outer: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, inner)
	g.set_color(1, outer)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = size
	t.height = size
	return t
