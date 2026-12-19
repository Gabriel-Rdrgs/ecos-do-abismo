extends CavernasSpriteVisuals
class_name CavernasLapidarioVisuals

## Lapidário com a arte das tiras (folha cavernas_lapidario_sheet.png): alto e magro, manto de oficina,
## lente de lapidar, duas lâminas curtas de cristal. Aviso dos cortes: lâminas erguidas (teal). Cortes: a
## lâmina da frente, a de trás e o 4º mais pesado. Estocada: lâminas LARANJA à frente. X: lâminas cruzadas
## na frente do rosto, tremendo. De costas depois da estocada: "exposed". Origem = pés, virado à direita.

const S := CavernasLapidario.AiState
const CUT_ANIMS := ["cut_a", "cut_b", "cut_a", "cut_final"]

const TRAIL_DUR := 0.19
const TEAL_LIGHT := Color(0.76, 0.98, 1.0)
const TEAL_CORE := Color(0.32, 0.88, 0.96)
const ORANGE_LIGHT := Color(1.0, 0.82, 0.42)
const ORANGE_CORE := Color(1.0, 0.48, 0.18)

var _cut_anim: String = "cut_a"
## Segundos desde o último golpe (o fim do corte continua no estado seguinte).
var _cut_t: float = 99.0
var _trail_kind: String = ""
var _trail_t: float = 99.0

func _init() -> void:
	sheet_id = "lapidario"

func _on_state_changed(new_state: int) -> void:
	if new_state == S.CUT:
		var lap := enemy as CavernasLapidario
		_cut_anim = CUT_ANIMS[clampi(lap.cut_index, 0, CUT_ANIMS.size() - 1)]
		_cut_t = 0.0
		_trail_kind = _cut_anim
		_trail_t = 0.0
	elif new_state == S.X_CUT:
		_trail_kind = "x_cut"
		_trail_t = 0.0
	elif new_state == S.THRUST:
		_trail_kind = "thrust"
		_trail_t = 0.0
	super._on_state_changed(new_state)

func _process(delta: float) -> void:
	_cut_t += delta
	_trail_t += delta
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
	# Brilhos de aviso (telegraph) nas lâminas antes dos cortes
	if state == S.CUT_WINDUP and _cut_t >= 0.12:
		var pulse := 0.55 + 0.45 * sin(state_time * 24.0)
		_draw_glint(Vector2(18.0, -48.0), 11.0 * pulse, TEAL_LIGHT, TEAL_CORE, 0.85)
	elif state == S.X_HOLD:
		var pulse := 0.7 + 0.3 * sin(state_time * 32.0)
		_draw_glint(Vector2(20.0, -42.0), 15.0 * pulse, TEAL_LIGHT, TEAL_CORE, 0.95)
	elif state == S.THRUST_WINDUP:
		_draw_glint(Vector2(26.0, -34.0), 14.0, ORANGE_LIGHT, ORANGE_CORE, 0.95)
		draw_line(Vector2(24.0, -34.0), Vector2(88.0, -34.0), Color(ORANGE_CORE, 0.42), 3.0, true)

	# Rastro ativo / feixe de luz do golpe (alinhado com o alcance de 88 px da AttackHitbox)
	if state == S.THRUST:
		_draw_thrust_streak(0.95)
		return
	if _trail_t < TRAIL_DUR:
		var a := 1.0 - (_trail_t / TRAIL_DUR)
		match _trail_kind:
			"cut_a":
				_draw_slash_arc(Vector2(18.0, -34.0), 68.0, -1.22, 0.85, a, 12.0, TEAL_CORE, TEAL_LIGHT)
			"cut_b":
				_draw_slash_arc(Vector2(18.0, -30.0), 68.0, 0.95, -1.10, a, 12.0, TEAL_CORE, TEAL_LIGHT)
			"cut_final":
				_draw_slash_arc(Vector2(16.0, -34.0), 72.0, -1.35, 1.05, a, 16.0, TEAL_CORE, TEAL_LIGHT)
				_draw_slash_arc(Vector2(20.0, -32.0), 58.0, -1.15, 0.90, a * 0.85, 9.0, TEAL_LIGHT, Color.WHITE)
			"x_cut":
				_draw_x_slash(a)
			"thrust":
				_draw_thrust_streak(a * 0.75)

func _draw_glint(pos: Vector2, r: float, bright: Color, core: Color, alpha: float) -> void:
	draw_circle(pos, r * 0.45, Color(core, alpha * 0.4))
	draw_line(pos + Vector2(-r, 0), pos + Vector2(r, 0), Color(bright, alpha), 2.2, true)
	draw_line(pos + Vector2(0, -r), pos + Vector2(0, r), Color(bright, alpha), 2.2, true)
	draw_line(pos + Vector2(-r * 0.55, -r * 0.55), pos + Vector2(r * 0.55, r * 0.55), Color(core, alpha * 0.85), 1.5, true)
	draw_line(pos + Vector2(-r * 0.55, r * 0.55), pos + Vector2(r * 0.55, -r * 0.55), Color(core, alpha * 0.85), 1.5, true)

func _draw_slash_arc(center: Vector2, radius: float, a0: float, a1: float, alpha: float, thickness: float, core: Color, bright: Color) -> void:
	var steps := 14
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in steps + 1:
		var t := float(i) / float(steps)
		var ang := lerpf(a0, a1, t)
		var taper := sin(t * PI)
		var dir := Vector2(cos(ang), sin(ang))
		outer.append(center + dir * radius)
		inner.append(center + dir * (radius - thickness * taper))
	var poly := PackedVector2Array()
	for p in outer:
		poly.append(p)
	for i in range(inner.size() - 1, -1, -1):
		poly.append(inner[i])
	draw_colored_polygon(poly, Color(core, alpha * 0.58))
	draw_polyline(outer, Color(bright, alpha * 0.95), 2.6, true)

func _draw_x_slash(alpha: float) -> void:
	var p1a := Vector2(14.0, -60.0)
	var p1b := Vector2(88.0, -6.0)
	var p2a := Vector2(14.0, -6.0)
	var p2b := Vector2(88.0, -60.0)
	draw_line(p1a, p1b, Color(TEAL_CORE, alpha * 0.65), 12.0, true)
	draw_line(p2a, p2b, Color(TEAL_CORE, alpha * 0.65), 12.0, true)
	draw_line(p1a, p1b, Color(TEAL_LIGHT, alpha * 0.98), 4.0, true)
	draw_line(p2a, p2b, Color(TEAL_LIGHT, alpha * 0.98), 4.0, true)
	_draw_glint(Vector2(51.0, -33.0), 18.0 * alpha, Color.WHITE, TEAL_CORE, alpha)

func _draw_thrust_streak(alpha: float) -> void:
	var tip := Vector2(88.0, -34.0)
	var tail := Vector2(-28.0, -34.0)
	var poly := PackedVector2Array([
		tail + Vector2(0, -10.0),
		tip,
		tail + Vector2(0, 10.0),
	])
	draw_colored_polygon(poly, Color(ORANGE_CORE, alpha * 0.52))
	draw_line(tail + Vector2(12.0, 0), tip, Color(ORANGE_LIGHT, alpha * 0.95), 4.0, true)
	draw_line(Vector2(18.0, -40.0), tip + Vector2(-4.0, -2.0), Color(ORANGE_CORE, alpha * 0.7), 2.0, true)
	draw_line(Vector2(18.0, -28.0), tip + Vector2(-4.0, 2.0), Color(ORANGE_CORE, alpha * 0.7), 2.0, true)

func can_flinch() -> bool:
	return state in [S.CHASE, S.RECOVER]
