extends Node
class_name ValeHeart

## O coração do Colosso (Vale, C3): uma batida grave a cada `calm_interval` s. Ninguém explica. No Cerco ela dispara
## (`race`) e depois volta ao ritmo lento (`calm`).

@export var calm_interval: float = 8.0
@export var race_interval: float = 0.85

var racing: bool = false
var _timer: Timer

func _ready() -> void:
	_timer = Timer.new()
	_timer.timeout.connect(_beat)
	add_child(_timer)
	_timer.start(calm_interval)

func race() -> void:
	racing = true
	_beat()
	_timer.start(race_interval)

func calm() -> void:
	racing = false
	_timer.start(calm_interval)

func _beat() -> void:
	AudioManager.play(&"vale_coracao", Vector2.INF, 5.0 if racing else 0.0)
