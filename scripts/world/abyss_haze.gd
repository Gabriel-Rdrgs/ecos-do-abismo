extends Node2D
class_name AbyssHaze

## A "boca" do abismo: o fogo do Abismo (art_bible: laranja ígneo) subindo do fundo do buraco.
## Camadas, de trás para a frente: névoa escura (desenhada aqui), brilho laranja que tremula, o fogo
## pintado por shader (assets/shaders/abyss_fire.gdshader: leito de brasas, línguas de chama de
## alturas diferentes e fumaça escura subindo; mesmo traço da chama da Âncora do Santuário), brasas
## redondas subindo e uma luz (PointLight2D) que tremula e pinta de laranja as paredes do buraco.
## Avisa o jogador de que aquele buraco machuca — diferente dos buracos de passagem, que não têm fogo.
## Criada pela KillZone. Procura sozinha os buracos: colunas do Terrain sem nenhum bloco na última linha
## (o buraco atravessa a sala até embaixo) dentro da largura da KillZone.

const TILE := 32.0
const FOG_COLOR := Color(0.035, 0.03, 0.04)
const GLOW_COLOR := Color(0.95, 0.42, 0.12)
const EMBER_RED := Color(0.45, 0.06, 0.02)
const FIRE_SHADER: Shader = preload("res://assets/shaders/abyss_fire.gdshader")
const LIGHT_COLOR := Color(1.0, 0.5, 0.22)
## Parte de cima da faixa do fogo reservada à fumaça (px).
const SMOKE_HEIGHT := 90.0

## Altura da névoa acima do topo da KillZone (px).
@export var fog_height: float = 230.0
## Até onde as chamas sobem acima do topo da KillZone (px). Nas salas, a borda de baixo da câmera
## fica ~30 px acima da KillZone: as pontas aparecem, a base fica escondida.
@export var fire_height: float = 235.0
## Com fogo (Ruínas) ou só a névoa escura (vales). A KillZone passa o dela antes do setup().
var fire: bool = true
## Força da luz do fogo nas paredes do buraco.
@export var light_energy: float = 0.9

## Borda de baixo da câmera da sala (y no mundo), INF se não houver.
var _camera_bottom: float = INF

static var _noise: NoiseTexture2D
static var _ember_texture: GradientTexture2D
static var _light_texture: GradientTexture2D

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
		if not fire:
			continue
		var rect := _openings[i]
		_add_glow(rect, i)
		_add_fire_band(rect, i)
		_add_embers(rect, i)
		_add_light(rect, i)
	queue_redraw()

func _draw() -> void:
	for rect in _openings:
		# névoa: degradê do transparente (na altura do chão) ao quase preto; brilho laranja fraco embaixo
		# a névoa termina onde o fogo nasce (pode ser acima da KillZone: ver _kill_top)
		var base := _kill_top(rect)
		var fog := Rect2(rect.position.x, base - fog_height, rect.size.x, fog_height)
		draw_texture_rect(_fog_texture, fog, false)
		if fire:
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

## O fogo pintado (shader), da largura do buraco: leito de brasas, línguas e fumaça por cima.
func _add_fire_band(rect: Rect2, index: int) -> void:
	var band := ColorRect.new()
	band.name = "Fogo%d" % index
	var height := fire_height + 30.0 + SMOKE_HEIGHT
	band.position = Vector2(rect.position.x, _kill_top(rect) - fire_height - SMOKE_HEIGHT)
	band.size = Vector2(rect.size.x, height)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = FIRE_SHADER
	mat.set_shader_parameter("noise_tex", _get_noise())
	mat.set_shader_parameter("size_px", band.size)
	mat.set_shader_parameter("fire_part", (fire_height + 30.0) / height)
	band.material = mat
	add_child(band)

## Luz do fogo: pinta de laranja as paredes e as beiradas do buraco, e tremula.
func _add_light(rect: Rect2, index: int) -> void:
	var light := PointLight2D.new()
	light.name = "Luz%d" % index
	light.texture = _get_light_texture()
	light.color = LIGHT_COLOR
	light.energy = light_energy
	light.position = Vector2(rect.get_center().x, _kill_top(rect) - 20.0)
	# a textura tem 256 px: cobre o buraco e um pouco das beiradas dos lados
	light.texture_scale = maxf(rect.size.x * 2.2, 380.0) / 256.0
	add_child(light)
	var tween := light.create_tween().set_loops()
	for k in 3:
		tween.tween_property(light, "energy", light_energy * randf_range(0.7, 1.1), randf_range(0.12, 0.35))
	tween.tween_property(light, "energy", light_energy, 0.3)

static func _get_light_texture() -> GradientTexture2D:
	if _light_texture == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.add_point(0.35, Color(1, 1, 1, 0.45))
		g.set_color(g.get_point_count() - 1, Color(1, 1, 1, 0))
		_light_texture = GradientTexture2D.new()
		_light_texture.gradient = g
		_light_texture.fill = GradientTexture2D.FILL_RADIAL
		_light_texture.fill_from = Vector2(0.5, 0.5)
		_light_texture.fill_to = Vector2(1.0, 0.5)
		_light_texture.width = 256
		_light_texture.height = 256
	return _light_texture

static func _get_ember_texture() -> GradientTexture2D:
	if _ember_texture == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.add_point(0.4, Color(1, 1, 1, 0.6))
		g.set_color(g.get_point_count() - 1, Color(1, 1, 1, 0))
		_ember_texture = GradientTexture2D.new()
		_ember_texture.gradient = g
		_ember_texture.fill = GradientTexture2D.FILL_RADIAL
		_ember_texture.fill_from = Vector2(0.5, 0.5)
		_ember_texture.fill_to = Vector2(1.0, 0.5)
		_ember_texture.width = 16
		_ember_texture.height = 16
	return _ember_texture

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
	embers.texture = _get_ember_texture()
	embers.amount = maxi(10, int(rect.size.x / 9.0))
	embers.lifetime = 3.2
	embers.preprocess = 3.2
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(rect.size.x / 2.0 - 6.0, 24.0)
	embers.direction = Vector2(0, -1)
	embers.spread = 18.0
	embers.gravity = Vector2(0, -6.0)
	embers.initial_velocity_min = 30.0
	embers.initial_velocity_max = 75.0
	embers.scale_amount_min = 0.25
	embers.scale_amount_max = 0.7
	# vão de um lado para o outro ao subir (o ar quente), em vez de subir em linha reta
	embers.tangential_accel_min = -18.0
	embers.tangential_accel_max = 18.0
	embers.damping_min = 6.0
	embers.damping_max = 14.0
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	embers.material = add
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.62, 0.25, 0.0))
	ramp.add_point(0.15, Color(1.0, 0.55, 0.18, 0.95))
	ramp.add_point(0.7, Color(0.9, 0.3, 0.08, 0.6))
	ramp.set_color(ramp.get_point_count() - 1, Color(0.5, 0.12, 0.05, 0.0))
	embers.color_ramp = ramp
	add_child(embers)
