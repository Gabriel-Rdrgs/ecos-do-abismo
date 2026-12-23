extends TextureRect
class_name TitleCover

## A pintura da tela inicial, viva: shader title_cover (água, névoa, luz que respira), poeira de luz e o deslize leve com o
## mouse. Duas capas (dev, 23/12): AGUA (CP1) abre o jogo; CALICE (CP2) só depois do fim. Arte: tools/art/build_capas.py.

enum Kind { AGUA, CALICE }

const FILES: Array[String] = ["agua", "calice"]
const FOLDER := "res://assets/ui/titulo/capa_%s.png"
const SHADER: Shader = preload("res://assets/shaders/title_cover.gdshader")
const WAKE_DELAY := 0.8
const WAKE_TIME := 4.5
const SWAY := Vector2(0.010, 0.006) # deslize próprio
const FOLLOW := Vector2(0.014, 0.008) # deslize com o mouse
const GOLD := Color(1.0, 0.80, 0.48)
const ASH := Color(0.78, 0.82, 0.86)

## A luz só se acende uma vez por sessão; voltar ao título já a encontra acesa.
static var _awake := false

var _mat: ShaderMaterial
var _time := 0.0
var _look := Vector2.ZERO
var _dust: Array[CPUParticles2D] = []

func show_cover(kind: Kind, replay: bool = false) -> void:
	texture = load(FOLDER % FILES[kind])
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.set_shader_parameter("cover", int(kind))
	_mat.set_shader_parameter("map", load(FOLDER % (FILES[kind] + "_mapa")))
	material = _mat
	for old in _dust:
		old.queue_free()
	_dust.clear()
	if kind == Kind.AGUA:
		_add_dust(Rect2(0.0, 0.0, 1.0, 0.42), Vector2(-5, 9), ASH, 16) # cinza, no mundo que caiu
		_add_dust(Rect2(0.32, 0.60, 0.42, 0.2), Vector2(2, 7), GOLD, 18) # fagulhas que "sobem" no mundo ao contrário
	else:
		_add_dust(Rect2(0.40, 0.18, 0.20, 0.30), Vector2(1, -11), GOLD, 26)
		_add_dust(Rect2(0.0, 0.55, 1.0, 0.45), Vector2(5, -4), ASH, 14)
	if _awake and not replay:
		return
	_awake = true
	_mat.set_shader_parameter("wake", 0.0)
	var tween := create_tween()
	tween.tween_interval(WAKE_DELAY)
	tween.tween_method(func(v: float) -> void: _mat.set_shader_parameter("wake", v), 0.0, 1.0, WAKE_TIME).set_trans(Tween.TRANS_SINE)

func _process(delta: float) -> void:
	if _mat == null:
		return
	_time += delta
	var target := (get_local_mouse_position() / size - Vector2(0.5, 0.5)).clamp(Vector2(-0.5, -0.5), Vector2(0.5, 0.5))
	_look = _look.lerp(target, 1.0 - exp(-delta * 2.0))
	_mat.set_shader_parameter("offset", Vector2(sin(_time * 0.13), cos(_time * 0.17)) * SWAY + _look * FOLLOW)

## `area` em fração da tela.
func _add_dust(area: Rect2, drift: Vector2, color: Color, amount: int) -> void:
	var p := CPUParticles2D.new()
	p.position = area.get_center() * size
	p.amount = amount
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = area.size * size / 2.0
	p.direction = drift.normalized()
	p.spread = 25.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = drift.length() * 0.5
	p.initial_velocity_max = drift.length() * 1.4
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.9
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	ramp.colors = PackedColorArray([Color(color, 0.0), Color(color, 0.6), Color(color, 0.45), Color(color, 0.0)])
	p.color_ramp = ramp
	add_child(p)
	_dust.append(p)
