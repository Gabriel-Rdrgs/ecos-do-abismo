extends PointLight2D
class_name SantuarioWarmLight

## Luz quente e pequena de vela ou lampião no Santuário: ilumina de leve o chão e a parede em volta
## e treme como chama (dois senos fora de compasso e um tremor raro mais forte). Posta pelo
## build_santuario.gd junto das velas e dos lampiões acesos. Sem textura no .tscn: o círculo é gerado.

@export var base_energy := 0.35
@export var radius := 90.0
@export var flicker := 0.18

var _t := 0.0
var _gust := 0.0

func _ready() -> void:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	texture = tex
	texture_scale = radius / 64.0
	if color == Color(1, 1, 1, 1):
		color = Color(1.0, 0.72, 0.42)
	_t = randf() * 10.0 # cada luz em outra fase
	energy = base_energy

func _process(delta: float) -> void:
	_t += delta
	if randf() < delta * 0.25:
		_gust = 1.0 # de vez em quando a chama dobra com um vento
	_gust = move_toward(_gust, 0.0, delta * 2.5)
	var f := sin(_t * 9.1) * 0.5 + sin(_t * 15.7 + 2.0) * 0.3 + sin(_t * 3.3) * 0.2
	energy = base_energy * (1.0 + flicker * f - 0.35 * _gust)
