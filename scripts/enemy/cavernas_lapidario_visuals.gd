extends CavernasSpriteVisuals
class_name CavernasLapidarioVisuals

## Lapidário com a arte das tiras (folha cavernas_lapidario_sheet.png): alto e magro, manto de oficina,
## lente de lapidar, duas lâminas curtas de cristal.
## Fluidez 60 FPS: rastros translúcidos na estocada/recuo/X, anéis convergentes nos avisos (parry X e
## estocada laranja), ondas de choque e estilhaços de cristal voando das lâminas em cada golpe.

const S := CavernasLapidario.AiState
const CUT_ANIMS := ["cut_a", "cut_b", "cut_a", "cut_final"]

const TRAIL_DUR := 0.20
const TEX_CUT: Texture2D = preload("res://assets/sprites/enemy/lapidario_rastro_corte.png")
const TEX_X: Texture2D = preload("res://assets/sprites/enemy/lapidario_rastro_x.png")
const TEX_THRUST: Texture2D = preload("res://assets/sprites/enemy/lapidario_rastro_estocada.png")
const TEX_GLINT: Texture2D = preload("res://assets/sprites/enemy/lapidario_brilho_aviso.png")
const TEAL_LIGHT := Color(0.76, 0.98, 1.0)
const TEAL_CORE := Color(0.32, 0.88, 0.96)
const ORANGE_LIGHT := Color(1.0, 0.82, 0.42)
const ORANGE_CORE := Color(1.0, 0.48, 0.18)

var _cut_anim: String = "cut_a"
## Segundos desde o último golpe (o fim do corte continua no estado seguinte).
var _cut_t: float = 99.0
var _trail_kind: String = ""
var _trail_t: float = 99.0
var _ghosts: Array[Dictionary] = []
var _ghost_cd: float = 0.0
var _rings: Array[Dictionary] = []
var _shards: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()

func _init() -> void:
	sheet_id = "lapidario"
	_rng.randomize()

func _emit_ring(pos: Vector2, r0: float, r1: float, dur: float, col: Color, w: float = 2.8) -> void:
	_rings.append({"pos": pos, "r0": r0, "r1": r1, "t": 0.0, "dur": dur, "col": col, "w": w})

func _emit_shards(pos: Vector2, count: int, col: Color, spd_min: float, spd_max: float) -> void:
	for i in count:
		var ang := _rng.randf_range(0.0, TAU)
		var spd := _rng.randf_range(spd_min, spd_max)
		_shards.append({
			"pos": pos + Vector2(_rng.randf_range(-8.0, 8.0), _rng.randf_range(-8.0, 8.0)),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"rot": ang,
			"sz": _rng.randf_range(3.2, 6.8),
			"t": 0.0,
			"dur": _rng.randf_range(0.22, 0.42),
			"col": col,
		})

func _on_state_changed(new_state: int) -> void:
	if new_state == S.CUT:
		var lap := enemy as CavernasLapidario
		_cut_anim = CUT_ANIMS[clampi(lap.cut_index, 0, CUT_ANIMS.size() - 1)]
		_cut_t = 0.0
		_trail_kind = _cut_anim
		_trail_t = 0.0
		var heavy := lap.cut_index == 3
		_emit_shards(Vector2(48.0, -34.0), 10 if heavy else 5, TEAL_LIGHT, 85.0, 210.0)
		if heavy:
			_emit_ring(Vector2(48.0, -34.0), 10.0, 72.0, 0.28, TEAL_CORE, 3.2)
	elif new_state == S.X_HOLD:
		_emit_ring(Vector2(20.0, -42.0), 54.0, 10.0, 0.42, TEAL_LIGHT, 2.6)
	elif new_state == S.X_CUT:
		_trail_kind = "x_cut"
		_trail_t = 0.0
		_emit_ring(Vector2(48.0, -34.0), 12.0, 92.0, 0.32, TEAL_LIGHT, 3.6)
		_emit_shards(Vector2(48.0, -34.0), 12, TEAL_LIGHT, 100.0, 240.0)
	elif new_state == S.THRUST_WINDUP:
		_emit_ring(Vector2(26.0, -34.0), 48.0, 10.0, 0.34, ORANGE_CORE, 2.8)
	elif new_state == S.THRUST:
		_trail_kind = "thrust"
		_trail_t = 0.0
		_emit_ring(Vector2(26.0, -34.0), 10.0, 78.0, 0.28, ORANGE_CORE, 3.5)
		_emit_shards(Vector2(34.0, -34.0), 10, ORANGE_LIGHT, 90.0, 220.0)
	elif new_state == S.CARVE:
		_emit_ring(Vector2(0.0, -44.0), 16.0, 145.0, 0.48, ORANGE_CORE, 4.0)
		_emit_shards(Vector2(0.0, -44.0), 14, ORANGE_LIGHT, 95.0, 240.0)
	super._on_state_changed(new_state)

func _process(delta: float) -> void:
	_cut_t += delta
	_trail_t += delta
	if enemy != null and not enemy.is_dead and state in [S.THRUST, S.BACKSTEP, S.X_CUT]:
		_ghost_cd -= delta
		if _ghost_cd <= 0.0:
			_ghost_cd = 0.038
			var anim := "thrust" if state == S.THRUST else ("backstep" if state == S.BACKSTEP else "x_cut")
			var col := ORANGE_CORE if state == S.THRUST else TEAL_CORE
			_ghosts.append({"gpos": enemy.global_position, "anim": anim, "t": 0.0, "dur": 0.16, "col": col})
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
	for i in range(_shards.size() - 1, -1, -1):
		var sh := _shards[i]
		sh["t"] = float(sh["t"]) + delta
		if float(sh["t"]) >= float(sh["dur"]):
			_shards.remove_at(i)
			continue
		var v: Vector2 = sh["vel"]
		v *= maxf(1.0 - delta * 4.0, 0.0)
		v.y += 130.0 * delta
		sh["vel"] = v
		sh["pos"] = (sh["pos"] as Vector2) + v * delta
		sh["rot"] = float(sh["rot"]) + delta * 7.5
	super._process(delta)

func _pick() -> Array:
	var lap := enemy as CavernasLapidario
	draw_offset = Vector2.ZERO
	tint = Color.WHITE
	match state:
		S.DORMANT:
			return ["idle", 0]
		S.CUT:
			return [_cut_anim, 1]
		S.CUT_WINDUP:
			if _cut_t < 0.12:
				return [_cut_anim, 2]
			var hold := lap.cut_windups[clampi(lap.cut_index, 0, lap.cut_windups.size() - 1)]
			return ["cut_windup", spread("cut_windup", state_time, hold * 0.6)]
		S.RECOVER:
			if _cut_t < 0.2:
				return [_cut_anim, 2]
		S.THRUST_BACK:
			return ["thrust_windup", 0]
		S.THRUST_WINDUP:
			return ["thrust_windup", 1]
		S.THRUST:
			return ["thrust", mini(int(state_time * 12.0), 1)]
		S.EXPOSED:
			return ["exposed", loop("exposed", state_time, 3.0)]
		S.X_HOLD:
			draw_offset = Vector2(sin(time * 60.0) * 0.6, 0)
			if state_time < 0.12:
				return ["x_hold", 0]
			return ["x_hold", 1 + int(state_time * 8.0) % 2]
		S.X_CUT:
			return ["x_cut", once("x_cut", state_time, 12.0)]
		S.CARVE:
			return ["carve", once("carve", state_time, 8.0)]
		S.BACKSTEP:
			return ["backstep", spread("backstep", state_time, lap.backstep_time)]
		S.PARRIED:
			return ["hurt", 1]
	if absf(enemy.velocity.x) < 5.0:
		return ["idle", loop("idle", time, 2.0)]
	return ["walk", loop("walk", time, 7.0)]

func _draw_effects() -> void:
	# Rastros translúcidos na estocada, recuo e corte em X
	var saved_off := draw_offset
	for g in _ghosts:
		var u := clampf(float(g["t"]) / maxf(float(g["dur"]), 0.01), 0.0, 1.0)
		var col: Color = g["col"]
		draw_offset = to_local(g["gpos"] as Vector2)
		draw_frame(String(g["anim"]), 0, Color(col, (1.0 - u) * 0.30))
	draw_offset = saved_off

	# Ondas pintadas convergentes/expansivas 60 FPS
	const TEX_RING: Texture2D = preload("res://assets/vfx/vfx_onda_pintada.png")
	for r in _rings:
		var u := clampf(float(r["t"]) / maxf(float(r["dur"]), 0.01), 0.0, 1.0)
		var ue := 1.0 - pow(1.0 - u, 3.0)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), ue)
		var col: Color = r["col"]
		var d := rad * 2.35
		draw_set_transform(r["pos"] as Vector2, u * 0.45, Vector2.ONE)
		draw_texture_rect(TEX_RING, Rect2(Vector2(-d, -d) * 0.5, Vector2(d, d)), false, Color(col, (1.0 - u) * 0.85))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Estilhaços cristalinos 60 FPS
	for sh in _shards:
		var u := clampf(float(sh["t"]) / maxf(float(sh["dur"]), 0.01), 0.0, 1.0)
		var pos: Vector2 = sh["pos"]
		var rot := float(sh["rot"])
		var sz := float(sh["sz"]) * (1.0 - 0.5 * u)
		var col: Color = sh["col"]
		var fwd := Vector2(cos(rot), sin(rot)) * sz
		var side := Vector2(-sin(rot), cos(rot)) * (sz * 0.42)
		draw_colored_polygon(PackedVector2Array([pos + fwd, pos + side, pos - fwd * 0.8, pos - side]), Color(col, (1.0 - u) * 0.92))

	# Brilho sutil de aviso (telegraph) nas lâminas antes dos cortes
	if state == S.CUT_WINDUP and _cut_t >= 0.12:
		var pulse := 0.55 + 0.45 * sin(state_time * 24.0)
		_draw_glint(Vector2(18.0, -48.0), 10.0 * pulse, TEAL_LIGHT, TEAL_CORE, 0.8)
	elif state == S.X_HOLD:
		var pulse := 0.7 + 0.3 * sin(state_time * 32.0)
		_draw_glint(Vector2(20.0, -42.0), 13.0 * pulse, TEAL_LIGHT, TEAL_CORE, 0.9)
	elif state == S.THRUST_WINDUP:
		_draw_glint(Vector2(26.0, -34.0), 13.0, ORANGE_LIGHT, ORANGE_CORE, 0.95)

	# Rastro pintado do golpe (alinhado com o alcance de 88 px da AttackHitbox)
	if state == S.THRUST:
		_draw_vfx(TEX_THRUST, Vector2(36.0, -34.0), Vector2(124.0, 56.0), Color(1.0, 1.0, 1.0, 0.95))
		return
	if _trail_t < TRAIL_DUR:
		var p := _trail_t / TRAIL_DUR
		var a := pow(1.0 - p, 1.35)
		var punch := 0.92 + 0.14 * sin(minf(p * 3.0, 1.0) * PI * 0.5)
		match _trail_kind:
			"cut_a":
				_draw_vfx(TEX_CUT, Vector2(52.0, -34.0), Vector2(78.0, 96.0) * punch, Color(1.0, 1.0, 1.0, a))
			"cut_b":
				_draw_vfx(TEX_CUT, Vector2(52.0, -32.0), Vector2(78.0, -96.0) * punch, Color(1.0, 1.0, 1.0, a))
			"cut_final":
				_draw_vfx(TEX_CUT, Vector2(56.0, -34.0), Vector2(92.0, 112.0) * punch, Color(1.0, 1.0, 1.0, a))
				_draw_vfx(TEX_CUT, Vector2(48.0, -32.0), Vector2(76.0, -92.0) * punch, Color(0.85, 0.98, 1.0, a * 0.65))
			"x_cut":
				_draw_vfx(TEX_X, Vector2(52.0, -34.0), Vector2(92.0, 92.0) * punch, Color(1.0, 1.0, 1.0, a))
			"thrust":
				_draw_vfx(TEX_THRUST, Vector2(36.0, -34.0), Vector2(124.0, 56.0), Color(1.0, 1.0, 1.0, a * 0.8))

func _draw_vfx(tex: Texture2D, center: Vector2, size: Vector2, col: Color) -> void:
	if tex == null:
		return
	draw_texture_rect(tex, Rect2(center - size * 0.5, size), false, col)

func _draw_glint(pos: Vector2, r: float, bright: Color, _core: Color, alpha: float) -> void:
	var sz := Vector2(r * 2.6, r * 2.6)
	_draw_vfx(TEX_GLINT, pos, sz, Color(bright, alpha))

func can_flinch() -> bool:
	return state in [S.CHASE, S.RECOVER]
