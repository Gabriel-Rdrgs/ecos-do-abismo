extends Sprite2D

## Depois que a Elowen recebe a água, a pintura da fonte baixa. O pedido já foi cumprido.

var _full_y: float = 0.0
var _lowered: bool = false

func _ready() -> void:
	_full_y = position.y
	_sync()

func _process(_delta: float) -> void:
	if not _lowered:
		_sync()

func _sync() -> void:
	if not GameManager.has_flag("elowen_agua_parada"):
		return
	_lowered = true
	position.y = _full_y + 14.0
	modulate = Color(0.62, 0.68, 0.66, 1.0)
	set_process(false)
