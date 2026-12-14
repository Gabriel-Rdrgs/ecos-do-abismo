extends Node2D
class_name AbyssHaze

## A "boca" do abismo: névoa escura que sobe do fundo e brasas laranja (o fogo do Abismo, art_bible).
## Avisa o jogador de que aquele buraco machuca — diferente dos buracos de passagem, que não têm névoa.
## Criada pela KillZone. Procura sozinha os buracos: colunas do Terrain sem nenhum bloco na última linha
## (o buraco atravessa a sala até embaixo) dentro da largura da KillZone.

const TILE := 32.0
const FOG_COLOR := Color(0.035, 0.03, 0.04)
const GLOW_COLOR := Color(0.95, 0.42, 0.12)

## Altura da névoa acima do topo da KillZone (px).
@export var fog_height: float = 160.0

var _fog_texture: GradientTexture2D
var _glow_texture: GradientTexture2D
var _openings: Array[Rect2] = [] ## buracos, em coordenadas locais (x0..x1, do topo da névoa até o fundo)

func _init() -> void:
	var clear := Color(FOG_COLOR, 0.0)
	_fog_texture = _make_vertical_gradient({0.0: clear, 0.3: Color(FOG_COLOR, 0.5),
		0.65: Color(FOG_COLOR, 0.88), 1.0: Color(FOG_COLOR, 1.0)})
	_glow_texture = _make_vertical_gradient({0.0: Color(GLOW_COLOR, 0.0), 0.55: Color(GLOW_COLOR, 0.0),
		0.8: Color(GLOW_COLOR, 0.16), 1.0: Color(GLOW_COLOR, 0.05)})

## `terrain`: o TileMapLayer da sala; `kill_top`/`kill_bottom`/`x_min`/`x_max`: a KillZone, no mundo.
func setup(terrain: TileMapLayer, kill_top: float, kill_bottom: float, x_min: float, x_max: float) -> void:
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
	for rect in _openings:
		_add_embers(rect)
	queue_redraw()

func _draw() -> void:
	for rect in _openings:
		# névoa: degradê do transparente (na altura do chão) ao quase preto; brilho laranja fraco embaixo
		var fog := Rect2(rect.position, Vector2(rect.size.x, fog_height))
		draw_texture_rect(_fog_texture, fog, false)
		draw_texture_rect(_glow_texture, fog, false)
		draw_rect(Rect2(rect.position.x, rect.position.y + fog_height, rect.size.x, rect.size.y - fog_height), FOG_COLOR)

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

## Brasas subindo do fundo do buraco.
func _add_embers(rect: Rect2) -> void:
	var embers := CPUParticles2D.new()
	embers.name = "Brasas"
	embers.position = Vector2(rect.get_center().x, rect.position.y + fog_height * 0.85)
	embers.amount = maxi(10, int(rect.size.x / 8.0))
	embers.lifetime = 2.2
	embers.preprocess = 2.2
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(rect.size.x / 2.0 - 6.0, 24.0)
	embers.direction = Vector2(0, -1)
	embers.spread = 18.0
	embers.gravity = Vector2(0, -6.0)
	embers.initial_velocity_min = 22.0
	embers.initial_velocity_max = 55.0
	embers.scale_amount_min = 2.0
	embers.scale_amount_max = 4.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.62, 0.25, 0.0))
	ramp.add_point(0.15, Color(1.0, 0.55, 0.18, 0.95))
	ramp.add_point(0.7, Color(0.9, 0.3, 0.08, 0.6))
	ramp.set_color(ramp.get_point_count() - 1, Color(0.5, 0.12, 0.05, 0.0))
	embers.color_ramp = ramp
	add_child(embers)
