extends Node2D
class_name VilaClothesline

## Varal de roupas simples estendido entre casas/postes da Vila Cerrada.
## Balança ao vento e inclina forte para a esquerda durante rajadas de VilaWindGust. Só visual.

@export var end_offset: Vector2 = Vector2(180.0, -4.0)
@export var sag: float = 16.0
@export var cloth_count: int = 5
@export var seed_offset: int = 0

const ROPE_COLOR := Color(0.18, 0.15, 0.13, 0.88)
const OUTLINE_COLOR := Color(0.11, 0.09, 0.08, 0.78)
const PALETTE: Array[Color] = [
	Color(0.66, 0.62, 0.56), # linho cru
	Color(0.36, 0.40, 0.45), # azul-ardósia desbotado
	Color(0.52, 0.41, 0.33), # marrom-ocre
	Color(0.47, 0.31, 0.31), # vinho apagado
	Color(0.48, 0.46, 0.44), # lã cinzenta
]

var _time: float = 0.0
var _gust_blend: float = 0.0
var _wind: Node = null
var _items: Array[Dictionary] = []

func _ready() -> void:
	_time = fmod(absf(global_position.x) * 0.019 + float(seed_offset) * 1.3, TAU)
	_build_items()
	var root_room := get_tree().current_scene
	if root_room != null:
		_wind = root_room.find_child("Ventania", true, false)

func _build_items() -> void:
	_items.clear()
	var n := maxi(cloth_count, 2)
	for i in n:
		var t := lerpf(0.14, 0.86, float(i) / float(n - 1))
		var h_idx := posmod(i * 3 + seed_offset, 4)
		var c_idx := posmod(i * 2 + seed_offset, PALETTE.size())
		var w := 14.0
		var h := 20.0
		var kind := "cloth"
		match h_idx:
			0:
				w = 22.0
				h = 26.0
				kind = "sheet"
			1:
				w = 16.0
				h = 20.0
				kind = "tunic"
			2:
				w = 13.0
				h = 18.0
				kind = "cloth"
			_:
				w = 15.0
				h = 23.0
				kind = "apron"
		_items.append({
			"t": t,
			"w": w,
			"h": h,
			"kind": kind,
			"color": PALETTE[c_idx],
			"phase": float(i) * 1.17 + float(seed_offset) * 0.7,
		})

func _process(delta: float) -> void:
	var gusting := _wind != null and bool(_wind.call("is_gusting"))
	_gust_blend = move_toward(_gust_blend, 1.0 if gusting else 0.0, delta * 2.6)
	_time += delta * lerpf(1.9, 4.6, _gust_blend)
	queue_redraw()

func _rope_point(t: float) -> Vector2:
	var p := end_offset * t
	var dynamic_sag := sag * (1.0 - 0.14 * _gust_blend)
	p.y += sin(t * PI) * dynamic_sag
	return p

func _draw() -> void:
	# Corda catenária
	var pts := PackedVector2Array()
	var segs := 14
	for i in range(segs + 1):
		pts.append(_rope_point(float(i) / float(segs)))
	draw_polyline(pts, ROPE_COLOR, 1.6, true)

	# Peças de roupa penduradas
	for item in _items:
		var p := _rope_point(float(item["t"]))
		var w: float = item["w"]
		var h: float = item["h"]
		var col: Color = item["color"]
		var phase: float = item["phase"]
		var sway := sin(_time + phase) * lerpf(3.2, 8.5, _gust_blend) - 11.0 * _gust_blend
		var flutter := cos(_time * 1.6 + phase) * lerpf(1.2, 3.2, _gust_blend)

		var tl := p + Vector2(-w * 0.5, 1.0)
		var tr := p + Vector2(w * 0.5, 1.0)
		var br := p + Vector2(w * 0.5 + sway + flutter, h)
		var bl := p + Vector2(-w * 0.5 + sway, h + flutter * 0.4)
		var poly := PackedVector2Array([tl, tr, br, bl])

		draw_colored_polygon(poly, col)
		# Dobra pintada sutil no pano
		var fold_top := p + Vector2(0.0, 2.0)
		var fold_bot := p + Vector2(sway * 0.85, h * 0.92)
		draw_line(fold_top, fold_bot, col.darkened(0.24), 1.3, true)
		# Contorno suave + pregadores na corda
		draw_polyline(PackedVector2Array([tl, tr, br, bl, tl]), OUTLINE_COLOR, 1.1, true)
		draw_rect(Rect2(tl.x + 1.0, tl.y - 3.0, 2.5, 4.5), ROPE_COLOR)
		draw_rect(Rect2(tr.x - 3.5, tr.y - 3.0, 2.5, 4.5), ROPE_COLOR)
