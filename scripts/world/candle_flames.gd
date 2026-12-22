extends Node2D
class_name CandleFlames

## Chamas de vela acesas (só visual): uma gotinha de fogo em cada ponto de `points` e um brilho quente em
## volta, tudo somado como luz. Cada chama treme no seu ritmo; o brilho respira junto.
## Ponha como filho do sprite das velas/lampião: os pontos ficam nas coordenadas da textura do sprite
## (o pavio), e a escala do sprite vale também para a chama.

## Onde fica cada pavio (base da chama).
@export var points: PackedVector2Array = PackedVector2Array()
## Altura da chama (px, antes da escala do pai).
@export var flame_height: float = 9.0
## Raio do brilho em volta de cada chama (0 = sem brilho).
@export var glow_radius: float = 22.0
@export var glow_color: Color = Color(1.0, 0.72, 0.38, 0.35)
## Brilho grande extra (lampião: o vidro inteiro acende). Centro e raio; raio 0 = nenhum.
@export var halo_center: Vector2 = Vector2.ZERO
@export var halo_radius: float = 0.0

const CORE := Color(1.0, 0.97, 0.85, 0.95)
const OUTER := Color(1.0, 0.66, 0.26, 0.8)

## Brilho redondo em degradê (o centro forte, a borda some), um só para todas as velas.
static var _glow_tex: GradientTexture2D

var _time: float = 0.0
var _phase: PackedFloat32Array = PackedFloat32Array()

func _ready() -> void:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	if _glow_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.add_point(0.35, Color(1, 1, 1, 0.45))
		g.set_color(g.get_point_count() - 1, Color(1, 1, 1, 0))
		_glow_tex = GradientTexture2D.new()
		_glow_tex.gradient = g
		_glow_tex.fill = GradientTexture2D.FILL_RADIAL
		_glow_tex.fill_from = Vector2(0.5, 0.5)
		_glow_tex.fill_to = Vector2(1.0, 0.5)
		_glow_tex.width = 64
		_glow_tex.height = 64
	_time = randf() * 10.0
	for i in points.size():
		_phase.append(randf() * TAU)

## Acende mais uma vela (EchoCandles).
func add_flame(point: Vector2) -> void:
	points.append(point)
	_phase.append(randf() * TAU)

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

## Quanto a chama `i` está "puxada" agora (0,8..1,15): soma de ondas fora de fase, parece vento leve.
func flicker(i: int) -> float:
	var p := _phase[i] if i < _phase.size() else 0.0
	return 1.0 + 0.09 * sin(_time * 9.0 + p) + 0.05 * sin(_time * 23.0 + p * 2.3)

func _draw() -> void:
	if halo_radius > 0.0:
		var f := flicker(0)
		_glow(halo_center, halo_radius * (0.96 + 0.04 * f), Color(glow_color, glow_color.a * f))
	for i in points.size():
		var f := flicker(i)
		var base := points[i]
		if glow_radius > 0.0:
			_glow(base + Vector2(0, -flame_height * 0.5), glow_radius * f, Color(glow_color, glow_color.a * f))
		var h := flame_height * f
		var lean := sin(_time * 3.1 + float(i)) * flame_height * 0.12
		_flame(base, h, lean, OUTER)
		_flame(base + Vector2(0, -h * 0.08), h * 0.55, lean * 0.6, CORE)

## Gota de fogo: base redonda e a ponta inclinada `lean`.
func _flame(base: Vector2, h: float, lean: float, color: Color) -> void:
	var w := h * 0.32
	var tip := base + Vector2(lean, -h)
	var pts := PackedVector2Array()
	for k in 9: # meia volta embaixo
		var a := PI * float(k) / 8.0
		pts.append(base + Vector2(cos(a) * w, -w + sin(a) * w))
	pts.append(tip)
	draw_colored_polygon(pts, color)

## Brilho redondo que some na borda.
func _glow(center: Vector2, radius: float, color: Color) -> void:
	draw_texture_rect(_glow_tex, Rect2(center - Vector2(radius, radius), Vector2(radius, radius) * 2.0), false, color)
