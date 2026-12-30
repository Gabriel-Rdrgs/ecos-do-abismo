extends CavernasVisuals
class_name CavernasReflexoVisuals

## Reflexo do Vagante (invocado pelo Cristal Vivo): cópia translúcida de cristal do protagonista.
## Usa arte pintada (cavernas_reflexo_{idle,windup,cut}.png) + rastro pintado de corte.
## Fluidez: emergência suave com anel teal no chão, balanço/inclinação e rastros cristalinos ao correr,
## recuo de antecipação e anel condensando no golpe segurado (parry), e avanço com fade suave no corte.

const S := CavernasReflexo.AiState
const TEX_IDLE: Texture2D = preload("res://assets/sprites/enemy/cavernas_reflexo_idle.png")
const TEX_WINDUP: Texture2D = preload("res://assets/sprites/enemy/cavernas_reflexo_windup.png")
const TEX_CUT: Texture2D = preload("res://assets/sprites/enemy/cavernas_reflexo_cut.png")
const TEX_SLASH: Texture2D = preload("res://assets/sprites/enemy/eco_retido_rastro_corte.png")
const TEX_GLINT: Texture2D = preload("res://assets/sprites/enemy/lapidario_brilho_aviso.png")

var _ghosts: Array[Dictionary] = []
var _ghost_cd: float = 0.0
var _lean: float = 0.0
var _scale_x: float = 1.0
var _scale_y: float = 1.0

func _on_state_changed(new_state: int) -> void:
	super._on_state_changed(new_state)
	match new_state:
		S.WINDUP:
			_scale_x = 0.92
			_scale_y = 1.08
		S.CUT:
			_scale_x = 1.16
			_scale_y = 0.88
			if enemy != null:
				_ghosts.append({"gpos": enemy.global_position, "tex": TEX_WINDUP, "h": 76.0, "x_shift": -2.0, "t": 0.0, "dur": 0.16})
		S.RECOVER:
			_scale_x = 0.95
			_scale_y = 1.05

func _process(delta: float) -> void:
	var r := enemy as CavernasReflexo
	if r != null:
		var target_lean := 0.0
		if state == S.WALK and absf(r.velocity.x) > 10.0:
			target_lean = 0.09
			_ghost_cd -= delta
			if _ghost_cd <= 0.0:
				_ghost_cd = 0.075
				_ghosts.append({"gpos": r.global_position, "tex": TEX_IDLE, "h": 68.0, "x_shift": 2.0, "t": 0.0, "dur": 0.2})
		elif state == S.WINDUP:
			target_lean = -0.11 if r.is_holding() else -0.06
		elif state == S.CUT:
			target_lean = 0.14
		_lean = lerpf(_lean, target_lean, minf(delta * 12.0, 1.0))
	_scale_x = lerpf(_scale_x, 1.0, minf(delta * 11.0, 1.0))
	_scale_y = lerpf(_scale_y, 1.0, minf(delta * 11.0, 1.0))
	for i in range(_ghosts.size() - 1, -1, -1):
		_ghosts[i]["t"] = float(_ghosts[i]["t"]) + delta
		if float(_ghosts[i]["t"]) >= float(_ghosts[i]["dur"]):
			_ghosts.remove_at(i)
	super._process(delta)

func _draw() -> void:
	var r := enemy as CavernasReflexo
	if r == null:
		return

	# Rastros translúcidos ao correr/atacar
	for g in _ghosts:
		var u := clampf(float(g["t"]) / maxf(float(g["dur"]), 0.01), 0.0, 1.0)
		var gtex: Texture2D = g["tex"]
		var gh := float(g["h"])
		var gw := gh * float(gtex.get_width()) / float(gtex.get_height())
		var local_p := to_local(g["gpos"] as Vector2)
		var gdst := Rect2(local_p + Vector2(-gw * 0.5 + float(g["x_shift"]), -gh), Vector2(gw, gh))
		draw_texture_rect(gtex, gdst, false, Color(0.55, 0.96, 1.0, (1.0 - u) * 0.28))

	const TEX_RING: Texture2D = preload("res://assets/vfx/vfx_onda_pintada.png")
	var rise := 1.0
	if state == S.APPEAR:
		var raw := clampf(state_time / maxf(r.appear_time, 0.01), 0.0, 1.0)
		rise = 1.0 - pow(1.0 - raw, 3.0)
		# Onda pintada teal no chão enquanto o reflexo emerge
		var d := lerpf(10.0, 38.0, rise) * 2.35
		draw_set_transform(Vector2(0.0, -2.0), raw * 0.45, Vector2(1.0, 0.32))
		draw_texture_rect(TEX_RING, Rect2(Vector2(-d, -d) * 0.5, Vector2(d, d)), false, Color(TEAL, (1.0 - raw) * 0.85))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var alpha := 0.88 * rise
	var off := Vector2.ZERO
	if state == S.WALK and absf(r.velocity.x) > 10.0:
		off.y = -absf(sin(time * 13.0)) * 4.0

	var tex: Texture2D = TEX_IDLE
	var h := 68.0
	var x_shift := 2.0
	var tint := Color(0.92, 0.98, 1.0, alpha)

	var holding := r.is_holding()
	if state == S.WINDUP:
		tex = TEX_WINDUP
		h = 76.0
		x_shift = -4.0 if holding else -2.0
		if holding:
			off.x += sin(time * 62.0) * 1.6
		var blink := fmod(state_time, 0.1) < 0.06
		if blink:
			tint = Color(1.0, 1.25, 1.25, minf(alpha + 0.12, 1.0))
	elif state == S.CUT:
		tex = TEX_CUT
		h = 70.0
		var cut_u := clampf(state_time / maxf(r.cut_active_time, 0.01), 0.0, 1.0)
		x_shift = lerpf(16.0, 10.0, cut_u)
		tint = Color(1.0, 1.15, 1.18, 0.96)
	elif state == S.RECOVER:
		off.y = sin(time * 5.0) * 1.2

	var w := h * float(tex.get_width()) / float(tex.get_height())
	var src_h := tex.get_height() * rise
	var dst_h := h * rise
	if dst_h > 1.0:
		draw_set_transform(off, _lean, Vector2(_scale_x, _scale_y))
		var src := Rect2(0.0, 0.0, tex.get_width(), src_h)
		var dst := Rect2(Vector2(-w * 0.5 + x_shift, -dst_h), Vector2(w, dst_h))
		draw_texture_rect_region(tex, dst, src, tint)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if state == S.WINDUP:
		var pulse := 0.65 + 0.35 * sin(state_time * 30.0)
		var gsz := Vector2(28.0, 28.0) * pulse
		var gpos := Vector2(-18.0 if holding else 14.0, -64.0) + off
		draw_texture_rect(TEX_GLINT, Rect2(gpos - gsz * 0.5, gsz), false, Color(0.65, 0.98, 1.0, 0.92))
		if holding:
			var hold_u := clampf(state_time / maxf(r.hold_time if r.hold_time > 0.0 else 0.7, 0.1), 0.0, 1.0)
			var rd := lerpf(32.0, 8.0, hold_u) * 2.35
			draw_set_transform(gpos, hold_u * 0.9, Vector2.ONE)
			draw_texture_rect(TEX_RING, Rect2(Vector2(-rd, -rd) * 0.5, Vector2(rd, rd)), false, Color(0.65, 1.0, 0.98, 0.4 + 0.55 * hold_u))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif state == S.CUT:
		var cut_u := clampf(state_time / maxf(r.cut_active_time, 0.01), 0.0, 1.0)
		var center := Vector2(36.0, -30.0)
		var sz := Vector2(72.0, 58.0) * lerpf(1.08, 0.92, cut_u)
		draw_texture_rect(TEX_SLASH, Rect2(center - sz * 0.5, sz), false, Color(1.0, 1.0, 1.0, lerpf(0.95, 0.35, cut_u)))
