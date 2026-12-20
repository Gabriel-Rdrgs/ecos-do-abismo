extends CavernasVisuals
class_name CavernasReflexoVisuals

## Reflexo do Vagante provisório: a silhueta do Eco-Vagante (capuz, manto curto, espada) em cristal
## translúcido. Segurado: espada erguida atrás tremendo, piscando teal. Aparece de dentro do chão.

const S := CavernasReflexo.AiState
const GLASS := Color(0.62, 0.9, 0.95, 0.55)
const TEX_SLASH: Texture2D = preload("res://assets/sprites/enemy/eco_retido_rastro_corte.png")

func _draw() -> void:
	var r := enemy as CavernasReflexo
	var rise := 1.0
	if state == S.APPEAR:
		rise = clampf(state_time / r.appear_time, 0.0, 1.0)
	var off := Vector2(0, (1.0 - rise) * 50.0)
	# manto + capuz
	shape(_moved(PackedVector2Array([Vector2(-10, 0), Vector2(-9, -30), Vector2(-6, -46), Vector2(6, -48), Vector2(10, -30),
		Vector2(12, 0)]), off), GLASS, Color(TEAL, 0.8))
	shape(_moved(PackedVector2Array([Vector2(-7, -46), Vector2(-5, -60), Vector2(5, -60), Vector2(9, -48)]), off),
		Color(GLASS, 0.7), Color(TEAL, 0.8))
	# espada
	var holding := r.is_holding()
	var hand := Vector2(10, -32) + off
	var tip := Vector2(36, -30) + off
	if state == S.WINDUP:
		tip = Vector2(-14, -72) + off if holding else Vector2(26, -60) + off
		if holding:
			var tremble := Vector2(sin(time * 55.0), 0)
			tip += tremble
	elif state == S.CUT:
		tip = Vector2(44, -14) + off
	var blink := state == S.WINDUP and fmod(state_time, 0.1) < 0.06
	draw_line(hand, tip, OUTLINE, 5.0)
	draw_line(hand, tip, TEAL if blink or state == S.CUT else CRYSTAL, 3.0)
	if state == S.CUT:
		var center := Vector2(30.0, -30.0) + off
		var sz := Vector2(60.0, 50.0)
		draw_texture_rect(TEX_SLASH, Rect2(center - sz * 0.5, sz), false, Color(1.0, 1.0, 1.0, 0.9))

func _moved(pts: PackedVector2Array, off: Vector2) -> PackedVector2Array:
	for i in pts.size():
		pts[i] += off
	return pts
