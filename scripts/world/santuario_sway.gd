extends Node2D
class_name SantuarioSway

## Balanço leve de pano pendurado (estandartes do Santuário) no vento do alto: gira em volta do ponto
## de cima (o pivô do hang() do construtor) com dois senos fora de compasso. Filho do sprite: gira o pai.

@export var degrees := 2.2
@export var period := 4.0

var _t := 0.0
var _base := 0.0

func _ready() -> void:
	_t = randf() * period
	_base = (get_parent() as Node2D).rotation

func _process(delta: float) -> void:
	_t += delta
	var w := TAU / period
	(get_parent() as Node2D).rotation = _base + deg_to_rad(degrees) * (sin(_t * w) * 0.75 + sin(_t * w * 2.3 + 1.0) * 0.25)
