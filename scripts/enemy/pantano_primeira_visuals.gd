extends PantanoSpriteVisuals
class_name PantanoPrimeiraVisuals

## A Primeira da Turma com a arte das tiras (pantano_primeira_sheet.png): manto limpo, livro preso ao braço como escudo
## e a régua de ferro.
## Fluidez 60 FPS com texturas pintadas: rastros contínuos na investida, ondas pintadas nos golpes/devolução/queda do livro
## e fagulhas pintadas acompanhando a régua e o livro.

const S := PantanoPrimeira.AiState
## Ponta da régua erguida (aviso), o livro na frente do corpo e a mão que arranca a página.
const RULER_UP := Vector2(-32, -71)
const BOOK := Vector2(18, -40)
const PAGE_HAND := Vector2(22, -50)
const CHALK := Color(0.95, 0.94, 0.88)
const WHITE := Color(1.0, 1.0, 0.95)
const TEX_RING: Texture2D = preload("res://assets/vfx/vfx_onda_pintada.png")
const TEX_SPARK: Texture2D = preload("res://assets/vfx/vfx_faisca_pintada.png")

var _prev: int = -1
var _flash_t: float = 99.0
var _rings: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _ghosts: Array[Dictionary] = []
var _ghost_cd: float = 0.0
var _rng := RandomNumberGenerator.new()

func _init() -> void:
	sheet_id = "primeira"
	_rng.randomize()

func setup(owner_enemy: EnemyBase) -> void:
	super.setup(owner_enemy)
	(enemy as PantanoPrimeira).countered.connect(func(_k: StringName) -> void:
		_flash_t = 0.0
		_emit_ring(BOOK, 10.0, 88.0, 0.34, WHITE)
		_emit_sparks(BOOK, 12, WHITE, 85.0, 210.0))

func _emit_ring(pos: Vector2, r0: float, r1: float, dur: float, col: Color, sy: float = 1.0) -> void:
	_rings.append({"pos": pos, "r0": r0, "r1": r1, "t": 0.0, "dur": dur, "col": col, "sy": sy})

func _emit_sparks(pos: Vector2, count: int, col: Color, spd_min: float, spd_max: float) -> void:
	for i in count:
		var ang := _rng.randf_range(0.0, TAU)
		var spd := _rng.randf_range(spd_min, spd_max)
		_sparks.append({"pos": pos, "vel": Vector2(cos(ang), sin(ang)) * spd, "sz": _rng.randf_range(2.2, 4.4), "t": 0.0, "dur": _rng.randf_range(0.24, 0.44), "col": col})

func _on_state_changed(new_state: int) -> void:
	_prev = state
	match new_state:
		S.RULER_WINDUP:
			_emit_ring(RULER_UP, 42.0, 10.0, 0.32, TEAL)
		S.RULER_STRIKE:
			_emit_ring(Vector2(34.0, -34.0), 10.0, 68.0, 0.26, TEAL)
			_emit_sparks(Vector2(34.0, -34.0), 8, TEAL, 80.0, 185.0)
		S.CHARGE:
			_emit_ring(BOOK, 12.0, 74.0, 0.28, ORANGE)
		S.DROP_BOOK:
			_emit_ring(Vector2(0.0, -40.0), 14.0, 130.0, 0.48, ORANGE)
			_emit_sparks(Vector2(0.0, -40.0), 14, ORANGE, 85.0, 210.0)
		S.TRIP:
			_emit_ring(Vector2(16.0, -4.0), 10.0, 62.0, 0.3, CHALK, 0.28)
	super._on_state_changed(new_state)

func _process(delta: float) -> void:
	_flash_t += delta
	if enemy != null and not enemy.is_dead and state == S.CHARGE:
		_ghost_cd -= delta
		if _ghost_cd <= 0.0:
			_ghost_cd = 0.042
			_ghosts.append({"gpos": enemy.global_position, "t": 0.0, "dur": 0.18})
	else:
		_ghost_cd = 0.0
	for i in range(_ghosts.size() - 1, -1, -1):
		_ghosts[i]["t"] = float(_ghosts[i]["t"]) + delta
		if float(_ghosts[i]["t"]) >= float(_ghosts[i]["dur"]):
			_ghosts.remove_at(i)
	for i in range(_rings.size() - 1, -1, -1):
		_rings[i]["t"] = float(_rings[i]["t"]) + delta
		if float(_rings[i]["t"]) >= float(_rings[i]["dur"]):
			_rings.remove_at(i)
	for i in range(_sparks.size() - 1, -1, -1):
		var s := _sparks[i]
		s["t"] = float(s["t"]) + delta
		if float(s["t"]) >= float(s["dur"]):
			_sparks.remove_at(i)
			continue
		var v: Vector2 = s["vel"]
		v *= maxf(1.0 - delta * 3.8, 0.0)
		v.y += 100.0 * delta
		s["vel"] = v
		s["pos"] = (s["pos"] as Vector2) + v * delta
	super._process(delta)

## A pose de pé sem o livro (régua nas duas mãos), com um balanço que não acerta o passo.
func _bookless(speed: float) -> Array:
	draw_offset = Vector2(0, -absf(sin(time * speed)) * 1.5)
	draw_rotation = sin(time * speed * 0.5) * 0.03
	return ["drop_book", 2, false]

func _pick() -> Array:
	var p := enemy as PantanoPrimeira
	match state:
		S.LOOK:
			draw_rotation = 0.12
			if not p.has_book:
				return _bookless(2.0)
			return ["idle", loop("idle", time, 2.0), true]
		S.PATROL, S.CHASE:
			var moving := absf(p.velocity.x) > 1.0
			if not p.has_book:
				return _bookless(9.0 if moving else 2.0)
			if moving:
				return ["walk", loop("walk", time, 7.0 if state == S.CHASE else 5.0), true]
			return ["idle", loop("idle", time, 3.0), true]
		S.RULER_WINDUP:
			return ["ruler_windup", spread("ruler_windup", state_time, p.ruler_windup), false]
		S.RULER_STRIKE:
			return ["ruler_strike", 0, false]
		S.PAGE_WINDUP:
			return ["page_throw", spread("page_throw", state_time, p.page_windup) * 0.5, false]
		S.PAGE_THROW:
			return ["page_throw", 2, false]
		S.CHARGE_WINDUP:
			return ["charge_windup", spread("charge_windup", state_time, p.charge_windup), false]
		S.CHARGE:
			return ["charge", loop("charge", state_time, 10.0), true]
		S.RECOVER:
			if _prev == S.RULER_STRIKE:
				return ["ruler_strike", 1, false]
			if _prev == S.PAGE_THROW:
				return ["page_throw", 2, false]
			if not p.has_book:
				return _bookless(2.0)
			return ["idle", loop("idle", time, 3.0), true]
		S.COUNTER:
			return ["counter", spread("counter", state_time, p.counter_time), false]
		S.DROP_BOOK:
			return ["drop_book", spread("drop_book", state_time, p.drop_book_time * 0.7), false]
		S.TRIP:
			return ["trip", spread("trip", state_time, 0.3), false]
	return ["idle", loop("idle", time, 3.0), true]

func _draw_behind() -> void:
	var saved_off := draw_offset
	for g in _ghosts:
		var u := clampf(float(g["t"]) / maxf(float(g["dur"]), 0.01), 0.0, 1.0)
		draw_offset = to_local(g["gpos"] as Vector2)
		draw_frame("charge", 0.0, Color(ORANGE, (1.0 - u) * 0.32), false)
	draw_offset = saved_off

func _draw_effects() -> void:
	var p := enemy as PantanoPrimeira
	match state:
		S.RULER_WINDUP:
			var k := clampf(state_time / maxf(p.ruler_windup, 0.01), 0.0, 1.0)
			glow(RULER_UP, 10.0, TEAL, 0.6 + 1.6 * k)
		S.PAGE_WINDUP:
			glow(PAGE_HAND, 8.0, ORANGE, 0.8 + 1.2 * state_time / maxf(p.page_windup, 0.01))
		S.CHARGE_WINDUP, S.CHARGE:
			glow(BOOK, 14.0, ORANGE, 1.4 if state == S.CHARGE else 0.6 + 1.4 * state_time / maxf(p.charge_windup, 0.01))
	if _flash_t < 0.3:
		glow(BOOK, 22.0, WHITE, 2.4 * (1.0 - _flash_t / 0.3))
	# Ondas e fagulhas pintadas 60 FPS
	for r in _rings:
		var u := clampf(float(r["t"]) / maxf(float(r["dur"]), 0.01), 0.0, 1.0)
		var ue := 1.0 - pow(1.0 - u, 3.0)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), ue)
		var col: Color = r["col"]
		var d := rad * 2.35
		draw_set_transform(r["pos"] as Vector2, u * 0.45, Vector2(1.0, float(r["sy"])))
		draw_texture_rect(TEX_RING, Rect2(Vector2(-d, -d) * 0.5, Vector2(d, d)), false, Color(col, (1.0 - u) * 0.84))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for s in _sparks:
		var u := clampf(float(s["t"]) / maxf(float(s["dur"]), 0.01), 0.0, 1.0)
		var pos: Vector2 = s["pos"]
		var vel: Vector2 = s["vel"]
		var col: Color = s["col"]
		var sz := float(s["sz"]) * 4.8 * (1.0 - 0.45 * u)
		draw_set_transform(pos, vel.angle() + PI * 0.5, Vector2(0.85, 1.25))
		draw_texture_rect(TEX_SPARK, Rect2(Vector2(-sz, -sz) * 0.5, Vector2(sz, sz)), false, Color(col, (1.0 - u) * 0.9))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# as marcas de giz: quantos golpes iguais já vieram (a próxima repetição ela pega)
	if p.has_book and p.streak > 0:
		for i in p.streak:
			var x := -5.0 + i * 6.0
			draw_line(Vector2(x, -86), Vector2(x + 1.5, -78), Color(0.1, 0.1, 0.1, 0.6), 3.0)
			draw_line(Vector2(x, -86), Vector2(x + 1.5, -78), CHALK, 1.6)

func can_flinch() -> bool:
	return state in [S.PATROL, S.CHASE, S.RECOVER]
