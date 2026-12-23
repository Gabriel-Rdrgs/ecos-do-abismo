extends CavernasGolemVisuals
class_name CavernasGolemEspelhadoVisuals

## Golem Espelhado com a arte PROVISÓRIA: a folha do Golem comum, um pouco maior, com placas de espelho desenhadas em código
## (prompts da arte própria: docs/05_ai_handoffs/prompts_arte_elites.md, EG1 em diante). Quando a folha chegar, troque
## `sheet_id` e apague as placas. Na metade da vida elas caem (Placa solta: _shards).

const BIG := 1.15
const PLATE := Color(0.62, 0.78, 0.84, 0.9)
const SHINE := Color(0.96, 1.0, 1.0, 0.85)
const ROW_TINT := Color(1.35, 0.95, 0.6)
## Placas (canto de cima à esquerda, tamanho, inclinação), olhando para a direita; origem = pés.
const PLATES: Array[Array] = [
	[Vector2(2, -52), Vector2(15, 20), 0.12],
	[Vector2(11, -33), Vector2(13, 17), -0.08],
	[Vector2(-9, -38), Vector2(12, 17), 0.05],
]

var _shards: Array[Dictionary] = []

func setup(owner_enemy: EnemyBase) -> void:
	super.setup(owner_enemy)
	(owner_enemy as CavernasGolemEspelhado).plates_broken.connect(_drop_plates)

func _pick() -> Array:
	var golem := enemy as CavernasGolemEspelhado
	if golem.is_row and state == S.WINDUP:
		draw_offset = Vector2.ZERO
		tint = ROW_TINT if fmod(state_time, 0.12) < 0.07 else Color.WHITE
		return ["windup", spread("windup", state_time, golem.row_windup * 0.8)]
	return super._pick()

func _process(delta: float) -> void:
	for s: Dictionary in _shards:
		s["v"] += Vector2(0, 620.0 * delta)
		s["p"] += s["v"] * delta
		s["r"] += s["spin"] * delta
		s["life"] -= delta
		if s["p"].y > -4.0:
			s["p"].y = -4.0
			s["v"] = Vector2.ZERO
			s["spin"] = 0.0
	_shards = _shards.filter(func(s: Dictionary) -> bool: return s["life"] > 0.0)
	super._process(delta)

func draw_frame(anim: String, frame: int, color: Color = Color.WHITE) -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(BIG, BIG))
	super.draw_frame(anim, frame, color)
	draw_set_transform(Vector2.ZERO)

func _draw_effects() -> void:
	if (enemy as CavernasGolemEspelhado).has_plates and not enemy.is_dead:
		var bob := Vector2(0, -0.8 if fmod(time, 1.0) < 0.5 else 0.0) + draw_offset
		for plate: Array in PLATES:
			_draw_plate((plate[0] as Vector2) * BIG + bob, plate[1], plate[2], 1.0)
	for s: Dictionary in _shards:
		_draw_plate(s["p"], s["size"], s["r"], clampf(s["life"] / 0.4, 0.0, 1.0))

func _draw_plate(at: Vector2, size: Vector2, angle: float, alpha: float) -> void:
	draw_set_transform(at + size / 2.0, angle)
	var r := Rect2(-size / 2.0, size)
	var cut := 4.0
	var points := PackedVector2Array([r.position + Vector2(cut, 0), Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y - cut),
		r.end - Vector2(cut, 0), Vector2(r.position.x, r.end.y), r.position + Vector2(0, cut)])
	shape(points, Color(PLATE, PLATE.a * alpha), Color(OUTLINE, alpha))
	# o reflexo corre pela placa
	var x := r.position.x + fposmod(time * 14.0 + at.x, size.x - 5.0)
	draw_line(Vector2(x + 4.0, r.position.y + 2.0), Vector2(x, r.end.y - 2.0), Color(SHINE, SHINE.a * alpha), 1.6)
	draw_set_transform(Vector2.ZERO)

func _drop_plates() -> void:
	for plate: Array in PLATES:
		for i in 2:
			_shards.append({"p": (plate[0] as Vector2) * BIG + Vector2(0, i * 9.0), "size": Vector2(plate[1]) * Vector2(1.0, 0.5),
				"r": plate[2], "spin": randf_range(-7.0, 7.0), "v": Vector2(randf_range(-70.0, 110.0), randf_range(-190.0, -80.0)), "life": randf_range(1.4, 2.2)})
