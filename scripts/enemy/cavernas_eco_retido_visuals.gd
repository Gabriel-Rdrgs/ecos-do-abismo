extends CavernasVisuals
class_name CavernasEcoRetidoVisuals

## Eco Retido provisório: vulto translúcido de avental e luvas compridas, bisturi de cristal na mão.
## Aviso: bisturi erguido piscando teal + um contorno fraco do eco no lugar do corte. Corte: arco teal.
## Eco: o mesmo arco, mais apagado, com o contorno do vulto repetindo. Some: fica quase invisível.
## Origem = um pouco abaixo dos pés (ele flutua), virado para a direita.

const GHOST := Color(0.7, 0.88, 0.9)

func _draw() -> void:
	var s := CavernasEcoRetido.AiState
	var alpha := 0.75
	if state == s.FADE:
		alpha = 0.12
	var bob := sin(time * 3.0) * 2.0
	_figure(Vector2(0, bob), alpha, state == s.WINDUP)
	# contorno do eco: aparece no aviso e espera até o eco sair
	if state in [s.WINDUP, s.CUT, s.ECHO_WAIT, s.ECHO]:
		var echo_alpha := 0.18 if state != s.ECHO else 0.45
		_figure(Vector2(6, bob - 2), echo_alpha, false, true)
	if state == s.CUT:
		_arc(1.0)
	elif state == s.ECHO:
		_arc(0.45)

func _figure(at: Vector2, alpha: float, raised: bool, outline_only := false) -> void:
	var body := PackedVector2Array([at + Vector2(-10, -4), at + Vector2(-12, -34), at + Vector2(-6, -48),
		at + Vector2(6, -48), at + Vector2(12, -34), at + Vector2(14, -4), at + Vector2(0, 4)])
	if outline_only:
		var closed := body.duplicate()
		closed.append(body[0])
		draw_polyline(closed, Color(TEAL, alpha), 1.5)
		return
	shape(body, Color(GHOST, alpha * 0.6), Color(GHOST, alpha))
	# avental
	shape(PackedVector2Array([at + Vector2(-6, -30), at + Vector2(8, -30), at + Vector2(10, -6), at + Vector2(-8, -6)]),
		Color(BONE, alpha * 0.5), Color(BONE, alpha * 0.8))
	# cabeça (sem rosto)
	draw_circle(at + Vector2(1, -54), 7.0, Color(GHOST, alpha * 0.7))
	# luva + bisturi
	var hand := at + (Vector2(10, -58) if raised else Vector2(16, -30))
	draw_line(at + Vector2(6, -42), hand, Color(GHOST, alpha), 3.0)
	var blink := raised and fmod(state_time, 0.12) < 0.07
	var tip := hand + (Vector2(4, -14) if raised else Vector2(16, -2))
	draw_line(hand, tip, Color(TEAL if blink else CRYSTAL, maxf(alpha, 0.5)), 3.0)

func _arc(alpha: float) -> void:
	draw_arc(Vector2(18, -26), 28.0, -1.3, 1.0, 12, Color(TEAL, alpha), 4.0)
