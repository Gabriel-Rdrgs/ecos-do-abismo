extends CavernasGolemVisuals
class_name CavernasGolemEspelhadoVisuals

## Golem Espelhado com a arte das tiras (folha cavernas_golem_espelhado_sheet.png). Na metade da vida toca "quebra", os
## cacos das placas voam e, daí em diante, ele usa a folha do Golem comum, aumentada para o tamanho dele (BARE_SCALE).

const SHARDS: Texture2D = preload("res://assets/sprites/enemy/golem_espelhado_cacos.png")
const SHARD_CELL := 64.0
const SHARD_SCALE := 0.26
## Altura em pé da folha dele / a do Golem comum (processar_inimigos.py: 161 / 140).
const BARE_SCALE := 1.15
const ROW_TINT := Color(1.35, 0.95, 0.6)
## A quebra: tempo até as placas saltarem (quadro 1) e o total da animação (s).
const BURST_AT := 0.25
const BREAK_TIME := 0.9
## Depois da fileira a maça fica laranja no chão por este tempo (s) antes de ele tentar soltá-la.
const ROW_HOLD := 0.3

var _shards: Array[Dictionary] = []
## Tempo desde que as placas começaram a quebrar; -1 = ainda inteiras.
var _break_t: float = -1.0
var _bare: bool = false

func _init() -> void:
	sheet_id = "golem_espelhado"

func setup(owner_enemy: EnemyBase) -> void:
	super.setup(owner_enemy)
	(owner_enemy as CavernasGolemEspelhado).plates_broken.connect(func() -> void: _break_t = 0.0)

func _pick() -> Array:
	draw_offset = Vector2.ZERO
	tint = Color.WHITE
	if _break_t >= 0.0 and not _bare:
		return ["quebra", 0 if _break_t < BURST_AT else 1 + spread_frames(_break_t - BURST_AT, BREAK_TIME - BURST_AT, 3)]
	var golem := enemy as CavernasGolemEspelhado
	if golem.is_row and state == S.WINDUP:
		if _bare:
			tint = ROW_TINT if fmod(state_time, 0.12) < 0.07 else Color.WHITE
			return ["windup", spread("windup", state_time, golem.row_windup * 0.8)]
		return ["fileira", 0 if state_time < golem.row_windup * 0.5 else 1]
	if not _bare:
		if golem.is_row and (state == S.SLAM or (state == S.STUCK and state_time < ROW_HOLD)):
			return ["fileira", 2]
		if state == S.SLAM:
			return ["stuck", 1] # a maça já enterrada: o golpe dura 0,1 s
		if state == S.SHAKE:
			return ["shake", 1 + int(state_time * 20.0) % 2]
	return super._pick()

func spread_frames(t: float, duration: float, count: int) -> int:
	return clampi(int(t / duration * count), 0, count - 1)

func _process(delta: float) -> void:
	if _break_t >= 0.0 and not _bare:
		var before := _break_t
		_break_t += delta
		if before < BURST_AT and _break_t >= BURST_AT:
			_drop_plates()
		if _break_t >= BREAK_TIME or enemy.is_stunned:
			_use_bare_sheet()
	if enemy != null and enemy.is_dead and not _bare:
		_use_bare_sheet() # a queda é a do Golem comum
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

func _use_bare_sheet() -> void:
	_bare = true
	var data: Dictionary = CavernasSheets.DATA["golem"]
	_texture = load(String(data["texture"])) as Texture2D
	_cell = data["cell"]
	_base = float(data["base"])
	_rows = data["rows"]

func draw_frame(anim: String, frame: int, color: Color = Color.WHITE) -> void:
	if not _bare:
		super.draw_frame(anim, frame, color)
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(BARE_SCALE, BARE_SCALE))
	super.draw_frame(anim, frame, color)
	draw_set_transform(Vector2.ZERO)

func _draw_effects() -> void:
	for s: Dictionary in _shards:
		draw_set_transform(s["p"], s["r"], Vector2.ONE * SHARD_SCALE)
		draw_texture_rect_region(SHARDS, Rect2(-Vector2.ONE * SHARD_CELL / 2.0, Vector2.ONE * SHARD_CELL),
			Rect2(SHARD_CELL * int(s["i"]), 0.0, SHARD_CELL, SHARD_CELL), Color(1.0, 1.0, 1.0, clampf(s["life"] / 0.4, 0.0, 1.0)))
	draw_set_transform(Vector2.ZERO)

func _drop_plates() -> void:
	for i in 10:
		_shards.append({"i": i % 6, "p": Vector2(randf_range(-10.0, 26.0), randf_range(-66.0, -26.0)), "r": randf_range(-PI, PI),
			"spin": randf_range(-7.0, 7.0), "v": Vector2(randf_range(-150.0, 190.0), randf_range(-210.0, -80.0)), "life": randf_range(1.4, 2.2)})
