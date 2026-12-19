extends Node2D
class_name VilaDrizzle

## Garoa fina inclinada pelo vento na Ponte Partida (V5).
## Só visual (sem colisão): gotas leves que acompanham a câmera e inclinam com as rajadas de VilaWind.

@export var drop_count: int = 58
@export var floor_y: float = 288.0

var _drops: Array[Dictionary] = []
var _wind_node: Node = null

func _ready() -> void:
	z_index = 25
	var room := get_parent()
	if room != null:
		_wind_node = room.get_node_or_null("Ventania")
	_drops.clear()
	for i in clampi(drop_count, 16, 120):
		_drops.append({
			"x": randf_range(-520.0, 520.0),
			"y": randf_range(-340.0, 260.0),
			"speed": randf_range(340.0, 490.0),
			"len": randf_range(9.0, 17.0),
			"alpha": randf_range(0.14, 0.28),
		})

func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam != null:
		global_position = cam.get_screen_center_position()
	var gust := 0.0
	if _wind_node != null:
		gust = float(_wind_node.get("_strength"))
	var wind_x := -115.0 - gust * 190.0
	for d in _drops:
		var spd: float = d["speed"]
		d["x"] = float(d["x"]) + wind_x * delta
		d["y"] = float(d["y"]) + spd * delta
		if float(d["y"]) > 280.0 or float(d["x"]) < -540.0:
			d["x"] = randf_range(-420.0, 560.0)
			d["y"] = randf_range(-360.0, -240.0)
	queue_redraw()

func _draw() -> void:
	var gust := 0.0
	if _wind_node != null:
		gust = float(_wind_node.get("_strength"))
	var slant := -0.28 - gust * 0.34
	var base_col := Color(0.76, 0.80, 0.84, 1.0)
	for d in _drops:
		var x: float = d["x"]
		var y: float = d["y"]
		var l: float = d["len"]
		var a: float = d["alpha"]
		var p0 := Vector2(x, y)
		var p1 := p0 + Vector2(slant * l, l)
		draw_line(p0, p1, Color(base_col.r, base_col.g, base_col.b, a), 1.0, true)
		# Pequeno respingo sutil quando a gota cruza a altura do piso da ponte
		var world_y := global_position.y + y
		if absf(world_y - floor_y) < 10.0:
			draw_line(Vector2(x - 3.0, y), Vector2(x + 3.0, y - 1.5), Color(base_col.r, base_col.g, base_col.b, a * 0.8), 1.0)
