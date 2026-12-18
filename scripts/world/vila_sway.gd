extends Sprite2D
class_name VilaSway

## Balanço suave ao vento para peças penduradas da Vila (fitas, correntes/ganchos).
## Aumenta levemente a amplitude quando o VilaWindGust da sala está em rajada. Só visual.

@export var max_angle_deg: float = 2.8
@export var speed: float = 1.6
@export var gust_multiplier: float = 2.2

var _time: float = 0.0
var _base_rot: float = 0.0
var _wind: Node = null

func _ready() -> void:
	_base_rot = rotation
	_time = fmod(absf(global_position.x) * 0.017, TAU)
	var root_room := get_tree().current_scene
	if root_room != null:
		_wind = root_room.find_child("Ventania", true, false)

func _process(delta: float) -> void:
	var gusting := _wind != null and bool(_wind.call("is_gusting"))
	var mult := gust_multiplier if gusting else 1.0
	_time += delta * speed * (1.8 if gusting else 1.0)
	var amp := deg_to_rad(max_angle_deg * mult)
	var bias := -amp * 0.45 if gusting else 0.0
	rotation = _base_rot + bias + sin(_time) * amp
