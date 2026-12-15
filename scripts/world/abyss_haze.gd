extends Node2D
class_name AbyssHaze

## A "boca" do abismo: o fogo do Abismo (art_bible: laranja ígneo) subindo do fundo do buraco.
## Camadas, de trás para a frente: névoa escura (desenhada aqui), brilho laranja que tremula, faixa de
## chamas por shader (assets/shaders/abyss_fire.gdshader), chamas animadas (assets/vfx/abismo/
## chama_abismo.png, 40 quadros, "Fire FX" de Mikodrak, CC0) e brasas subindo.
## Avisa o jogador de que aquele buraco machuca — diferente dos buracos de passagem, que não têm fogo.
## Criada pela KillZone. Procura sozinha os buracos: colunas do Terrain sem nenhum bloco na última linha
## (o buraco atravessa a sala até embaixo) dentro da largura da KillZone.

const TILE := 32.0
const FOG_COLOR := Color(0.035, 0.03, 0.04)
const GLOW_COLOR := Color(0.95, 0.42, 0.12)
const EMBER_RED := Color(0.45, 0.06, 0.02)
const FIRE_SHADER: Shader = preload("res://assets/shaders/abyss_fire.gdshader")
const FLAME_SHEET: Texture2D = preload("res://assets/vfx/abismo/chama_abismo.png")
const FLAME_FRAME := Vector2i(81, 123)
const FLAME_COLUMNS := 8
const FLAME_FRAMES := 40
## Laranja avermelhado: a chama original é amarela; com a soma de luz fica laranja forte.
const FLAME_TINT := Color(1.0, 0.45, 0.2, 0.75)

## Altura da névoa acima do topo da KillZone (px).
@export var fog_height: float = 230.0
## Até onde as chamas sobem acima do topo da KillZone (px). Nas salas, a borda de baixo da câmera
## fica ~30 px acima da KillZone: as pontas aparecem, a base fica escondida.
@export var fire_height: float = 165.0
## Uma chama animada a cada tantos px do buraco.
@export var flame_spacing: float = 34.0

## Borda de baixo da câmera da sala (y no mundo), INF se não houver.
var _camera_bottom: float = INF

static var _noise: NoiseTexture2D
static var _flame_frames: SpriteFrames

var _fog_texture: GradientTexture2D
var _glow_texture: GradientTexture2D
var _openings: Array[Rect2] = [] ## buracos, em coordenadas locais (x0..x1, do topo da névoa até o fundo)

func _init() -> void:
	var clear := Color(FOG_COLOR, 0.0)
	_fog_texture = _make_vertical_gradient({0.0: clear, 0.2: Color(FOG_COLOR, 0.6),
		0.5: Color(FOG_COLOR, 0.93), 1.0: Color(FOG_COLOR, 1.0)})
	_glow_texture = _make_vertical_gradient({0.0: Color(GLOW_COLOR, 0.0), 0.4: Color(EMBER_RED, 0.12),
		0.8: Color(EMBER_RED, 0.35), 1.0: Color(GLOW_COLOR, 0.45)})

## `terrain`: o TileMapLayer da sala; `kill_top`/`kill_bottom`/`x_min`/`x_max`: a KillZone, no mundo.
func setup(terrain: TileMapLayer, kill_top: float, kill_bottom: float, x_min: float, x_max: float) -> void:
	var cam := get_parent().get_node_or_null("GameCamera") as Camera2D
	if cam != null and cam.limit_bottom < 1000000:
		_camera_bottom = float(cam.limit_bottom)
	var used := terrain.get_used_rect()
	var bottom_row := used.end.y - 1
	var run_start := -1
	for c in range(used.position.x, used.end.x + 1):
		var x := terrain.to_global(terrain.map_to_local(Vector2i(c, bottom_row))).x
		var empty := c < used.end.x and terrain.get_cell_source_id(Vector2i(c, bottom_row)) == -1 \
			and x > x_min and x < x_max
		if empty and run_start == -1:
			run_start = c
		elif not empty and run_start != -1:
			var left := terrain.to_global(terrain.map_to_local(Vector2i(run_start, bottom_row))).x - TILE / 2.0
			var right := terrain.to_global(terrain.map_to_local(Vector2i(c - 1, bottom_row))).x + TILE / 2.0
			var rect := Rect2(left, kill_top - fog_height, right - left, kill_bottom - kill_top + fog_height)
			_openings.append(Rect2(to_local(rect.position), rect.size))
			run_start = -1
	for i in _openings.size():
		var rect := _openings[i]
		_add_glow(rect, i)
		_add_fire_band(rect, i)
		_add_flames(rect, i)
		_add_embers(rect, i)
	queue_redraw()

func _draw() -> void:
	for rect in _openings:
		# névoa: degradê do transparente (na altura do chão) ao quase preto; brilho laranja fraco embaixo
		# a névoa termina onde o fogo nasce (pode ser acima da KillZone: ver _kill_top)
		var base := _kill_top(rect)
		var fog := Rect2(rect.position.x, base - fog_height, rect.size.x, fog_height)
		draw_texture_rect(_fog_texture, fog, false)
		draw_texture_rect(_glow_texture, fog, false)
		draw_rect(Rect2(rect.position.x, base, rect.size.x, rect.end.y - base), FOG_COLOR)

func _make_vertical_gradient(colors: Dictionary) -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array(colors.keys())
	gradient.colors = PackedColorArray(colors.values())
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.width = 4
	tex.height = 64
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	return tex

## Onde as chamas nascem, em coordenadas locais: o topo da KillZone ou, se a câmera não desce até
## lá, um pouco abaixo da borda de baixo da câmera (o fogo precisa aparecer na tela).
func _kill_top(rect: Rect2) -> float:
	var top := rect.position.y + fog_height
	if _camera_bottom < INF:
		top = minf(top, to_local(Vector2(0, _camera_bottom)).y + 24.0)
	return top

## Brilho laranja nas paredes do buraco, que tremula devagar.
func _add_glow(rect: Rect2, index: int) -> void:
	var glow := TextureRect.new()
	glow.name = "Brilho%d" % index
	glow.texture = _make_vertical_gradient({0.0: Color(GLOW_COLOR, 0.0), 0.5: Color(GLOW_COLOR, 0.1),
		1.0: Color(GLOW_COLOR, 0.45)})
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.position = Vector2(rect.position.x, _kill_top(rect) - fire_height * 1.6)
	glow.size = Vector2(rect.size.x, fire_height * 1.6 + 40.0)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = add
	add_child(glow)
	var tween := glow.create_tween().set_loops()
	tween.tween_property(glow, "modulate:a", 0.7, randf_range(0.5, 0.8)).set_trans(Tween.TRANS_SINE)
	tween.tween_property(glow, "modulate:a", 1.0, randf_range(0.5, 0.8)).set_trans(Tween.TRANS_SINE)

## Faixa contínua de chamas (shader), da largura do buraco.
func _add_fire_band(rect: Rect2, index: int) -> void:
	var band := ColorRect.new()
	band.name = "Fogo%d" % index
	band.position = Vector2(rect.position.x, _kill_top(rect) - fire_height)
	band.size = Vector2(rect.size.x, fire_height + 60.0)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = FIRE_SHADER
	mat.set_shader_parameter("noise_tex", _get_noise())
	mat.set_shader_parameter("tiles", Vector2(rect.size.x / 70.0, band.size.y / 110.0))
	band.material = mat
	add_child(band)

## Chamas animadas lado a lado, com tamanho, quadro e velocidade diferentes (não marcham juntas).
func _add_flames(rect: Rect2, index: int) -> void:
	var count := maxi(1, int((rect.size.x - 16.0) / flame_spacing))
	var step := (rect.size.x - 16.0) / count
	for i in count:
		var flame := AnimatedSprite2D.new()
		flame.name = "Chama%d_%d" % [index, i]
		flame.sprite_frames = _get_flame_frames()
		flame.centered = false
		var scale_f := randf_range(1.25, 1.8)
		flame.scale = Vector2(scale_f, scale_f * randf_range(1.0, 1.3))
		flame.flip_h = randf() < 0.5
		var w := FLAME_FRAME.x * flame.scale.x
		var x := rect.position.x + 8.0 + step * (i + 0.5) - w / 2.0 + randf_range(-6.0, 6.0)
		flame.position = Vector2(x, _kill_top(rect) + 40.0 + randf_range(0.0, 30.0) - FLAME_FRAME.y * flame.scale.y)
		flame.modulate = FLAME_TINT
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		flame.material = add
		flame.speed_scale = randf_range(0.85, 1.15)
		add_child(flame)
		flame.play(&"fogo")
		flame.frame = randi() % FLAME_FRAMES

static func _get_flame_frames() -> SpriteFrames:
	if _flame_frames == null:
		_flame_frames = SpriteFrames.new()
		_flame_frames.add_animation(&"fogo")
		_flame_frames.set_animation_speed(&"fogo", 24.0)
		_flame_frames.set_animation_loop(&"fogo", true)
		for i in FLAME_FRAMES:
			var atlas := AtlasTexture.new()
			atlas.atlas = FLAME_SHEET
			atlas.region = Rect2(Vector2((i % FLAME_COLUMNS) * FLAME_FRAME.x, (i / FLAME_COLUMNS) * FLAME_FRAME.y), FLAME_FRAME)
			_flame_frames.add_frame(&"fogo", atlas)
		if _flame_frames.has_animation(&"default"):
			_flame_frames.remove_animation(&"default")
	return _flame_frames

static func _get_noise() -> NoiseTexture2D:
	if _noise == null:
		var fast := FastNoiseLite.new()
		fast.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		fast.frequency = 0.012
		fast.fractal_octaves = 3
		_noise = NoiseTexture2D.new()
		_noise.width = 256
		_noise.height = 256
		_noise.seamless = true
		_noise.noise = fast
	return _noise

## Brasas subindo do fundo do buraco.
func _add_embers(rect: Rect2, index: int) -> void:
	var embers := CPUParticles2D.new()
	embers.name = "Brasas%d" % index
	embers.position = Vector2(rect.get_center().x, _kill_top(rect) - 10.0)
	embers.amount = maxi(14, int(rect.size.x / 5.0))
	embers.lifetime = 3.2
	embers.preprocess = 3.2
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(rect.size.x / 2.0 - 6.0, 24.0)
	embers.direction = Vector2(0, -1)
	embers.spread = 18.0
	embers.gravity = Vector2(0, -6.0)
	embers.initial_velocity_min = 30.0
	embers.initial_velocity_max = 75.0
	embers.scale_amount_min = 2.0
	embers.scale_amount_max = 5.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.62, 0.25, 0.0))
	ramp.add_point(0.15, Color(1.0, 0.55, 0.18, 0.95))
	ramp.add_point(0.7, Color(0.9, 0.3, 0.08, 0.6))
	ramp.set_color(ramp.get_point_count() - 1, Color(0.5, 0.12, 0.05, 0.0))
	embers.color_ramp = ramp
	add_child(embers)
