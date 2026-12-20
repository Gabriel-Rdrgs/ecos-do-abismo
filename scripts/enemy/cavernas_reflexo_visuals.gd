extends CavernasVisuals
class_name CavernasReflexoVisuals

## Reflexo do Vagante (invocado pelo Cristal Vivo): cópia translúcida de cristal do protagonista.
## Usa arte pintada (cavernas_reflexo_{idle,windup,cut}.png) + rastro pintado de corte.
## Segurado: espada erguida atrás tremendo com brilho teal; aparece emergindo do chão.

const S := CavernasReflexo.AiState
const TEX_IDLE: Texture2D = preload("res://assets/sprites/enemy/cavernas_reflexo_idle.png")
const TEX_WINDUP: Texture2D = preload("res://assets/sprites/enemy/cavernas_reflexo_windup.png")
const TEX_CUT: Texture2D = preload("res://assets/sprites/enemy/cavernas_reflexo_cut.png")
const TEX_SLASH: Texture2D = preload("res://assets/sprites/enemy/eco_retido_rastro_corte.png")
const TEX_GLINT: Texture2D = preload("res://assets/sprites/enemy/lapidario_brilho_aviso.png")

func _draw() -> void:
	var r := enemy as CavernasReflexo
	if r == null:
		return
	var rise := 1.0
	if state == S.APPEAR:
		rise = clampf(state_time / maxf(r.appear_time, 0.01), 0.0, 1.0)
	var alpha := 0.86 * rise
	var off := Vector2(0.0, (1.0 - rise) * 28.0)

	var tex: Texture2D = TEX_IDLE
	var h := 68.0
	var x_shift := 2.0
	var tint := Color(0.92, 0.98, 1.0, alpha)

	var holding := r.is_holding()
	if state == S.WINDUP:
		tex = TEX_WINDUP
		h = 76.0
		x_shift = -2.0
		if holding:
			off.x += sin(time * 55.0) * 1.4
		var blink := fmod(state_time, 0.1) < 0.06
		if blink:
			tint = Color(1.0, 1.25, 1.25, minf(alpha + 0.12, 1.0))
	elif state == S.CUT:
		tex = TEX_CUT
		h = 70.0
		x_shift = 12.0
		tint = Color(1.0, 1.12, 1.15, 0.95)

	var w := h * float(tex.get_width()) / float(tex.get_height())
	# Emerge de baixo para cima no APPEAR recortando a região superior proporcional a `rise`
	var src_h := tex.get_height() * rise
	var dst_h := h * rise
	if dst_h > 1.0:
		var src := Rect2(0.0, 0.0, tex.get_width(), src_h)
		var dst := Rect2(Vector2(-w * 0.5 + x_shift, -dst_h) + Vector2(off.x, 0.0), Vector2(w, dst_h))
		draw_texture_rect_region(tex, dst, src, tint)

	if state == S.WINDUP:
		var pulse := 0.65 + 0.35 * sin(state_time * 28.0)
		var gsz := Vector2(26.0, 26.0) * pulse
		var gpos := Vector2(-18.0 if holding else 14.0, -64.0) + Vector2(off.x, 0.0)
		draw_texture_rect(TEX_GLINT, Rect2(gpos - gsz * 0.5, gsz), false, Color(0.65, 0.98, 1.0, 0.9))
	elif state == S.CUT:
		var center := Vector2(34.0, -30.0)
		var sz := Vector2(68.0, 56.0)
		draw_texture_rect(TEX_SLASH, Rect2(center - sz * 0.5, sz), false, Color(1.0, 1.0, 1.0, 0.92))
