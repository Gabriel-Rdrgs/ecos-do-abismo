extends CavernasVisuals
class_name CavernasLapidarioVisuals

## Lapidário provisório: alto e magro, manto de oficina com mangas presas, lente de lapidar no lugar de
## um olho, duas lâminas curtas de cristal. Aviso dos cortes: lâminas erguidas piscando teal.
## Estocada: lâminas à frente, brilho LARANJA. Corte em X: lâminas cruzadas na frente do rosto,
## tremendo (teal). De costas: a lente some (ele olha para o outro lado). Origem = pés, virado à direita.

const ROBE := Color(0.32, 0.29, 0.27)
const ROBE_DARK := Color(0.2, 0.18, 0.17)
const SKIN := Color(0.72, 0.68, 0.6)
const LENS := Color(0.9, 0.78, 0.42)
const S := CavernasLapidario.AiState

func _draw() -> void:
	var shake := Vector2.ZERO
	if state == S.X_HOLD:
		shake = Vector2(sin(time * 60.0) * 1.2, 0)
	var lean := 0.0
	if state in [S.THRUST_WINDUP, S.THRUST]:
		lean = 10.0
	elif state == S.THRUST_BACK or state == S.BACKSTEP:
		lean = -6.0
	# manto (alto e estreito)
	shape(PackedVector2Array([Vector2(-12, 0), Vector2(-10, -50), Vector2(-6 + lean, -70), Vector2(8 + lean, -70),
		Vector2(12 + lean * 0.5, -48), Vector2(14, 0)]), ROBE)
	draw_line(Vector2(-2, -4), Vector2(2 + lean, -62), ROBE_DARK, 3.0)
	# cabeça
	var head := Vector2(2 + lean, -78) + shake
	draw_circle(head, 8.0, OUTLINE)
	draw_circle(head, 6.5, SKIN)
	if state != S.EXPOSED:
		draw_circle(head + Vector2(4, -1), 3.0, LENS) # lente de lapidar
		draw_circle(head + Vector2(4, -1), 1.3, Color(0.2, 0.15, 0.1))
	# lâminas
	var teal_blink := fmod(state_time, 0.1) < 0.06
	var col := CRYSTAL
	var a1 := Vector2(18, -40)
	var a2 := Vector2(14, -30)
	var t1 := Vector2(36, -44)
	var t2 := Vector2(32, -26)
	match state:
		S.CUT_WINDUP:
			a1 = Vector2(10, -66); t1 = Vector2(22, -90)
			a2 = Vector2(4, -60); t2 = Vector2(10, -86)
			col = TEAL if teal_blink else CRYSTAL
		S.CUT, S.X_CUT:
			a1 = Vector2(24, -44); t1 = Vector2(52, -18)
			a2 = Vector2(22, -36); t2 = Vector2(50, -54)
			col = TEAL
		S.THRUST_WINDUP, S.THRUST:
			a1 = Vector2(24 + lean, -46); t1 = Vector2(58 + lean, -46)
			a2 = Vector2(22 + lean, -38); t2 = Vector2(56 + lean, -38)
			col = ORANGE
		S.X_HOLD:
			a1 = Vector2(10, -70) + shake; t1 = Vector2(30, -96) + shake
			a2 = Vector2(30, -70) + shake; t2 = Vector2(10, -96) + shake
			col = TEAL if teal_blink else CRYSTAL
		S.EXPOSED:
			a1 = Vector2(-14, -40); t1 = Vector2(-30, -26)
			a2 = Vector2(-10, -34); t2 = Vector2(-26, -18)
	draw_line(Vector2(4 + lean, -56), a1, ROBE_DARK, 4.0)
	draw_line(Vector2(2 + lean, -52), a2, ROBE_DARK, 4.0)
	for pair: Array in [[a1, t1], [a2, t2]]:
		draw_line(pair[0], pair[1], OUTLINE, 5.0)
		draw_line(pair[0], pair[1], col, 3.0)
	if state == S.CARVE:
		draw_arc(Vector2(0, -60), 30.0, PI, TAU, 10, Color(ORANGE, 0.6), 2.0)
