extends CavernasVisuals
class_name CavernasCristalVivoVisuals

## Cristal Vivo provisório: massa de cristal no fundo da arena (atrás do jogador), com o NÚCLEO teal
## pulsando dentro. Núcleo fechado: pequeno, coberto por placas. Aberto (ou atordoado): desce, cresce
## e brilha forte. Fase 2: rachaduras pelo corpo. Carregando o feixe: a luz do feixe sai laranja.
## Origem = chão, no meio do corpo.

const S := CavernasCristalVivo.AiState
const BODY := Color(0.2, 0.42, 0.48, 0.92)
const BODY_LIGHT := Color(0.42, 0.72, 0.76, 0.9)

func _draw() -> void:
	var boss := enemy as CavernasCristalVivo
	# corpo: um leque de cristais grandes saindo do chão
	var spikes := [[-150, 150, -20], [-100, 230, -10], [-40, 280, 0], [30, 260, 6], [95, 220, 12], [150, 140, 20]]
	for sp: Array in spikes:
		crystal(Vector2(sp[0], 0), 90.0, sp[1], BODY, sp[2])
	for sp: Array in spikes:
		draw_line(Vector2(sp[0], 0), Vector2(sp[0] + sp[2], -sp[1] * 0.9), Color(BODY_LIGHT, 0.5), 2.0)
	if boss.in_phase2:
		for i in 6:
			var x := -130.0 + i * 52.0
			draw_polyline(PackedVector2Array([Vector2(x, -20), Vector2(x + 14, -70), Vector2(x - 6, -120), Vector2(x + 10, -180)]),
				Color(1.0, 0.62, 0.3, 0.7), 2.0)
	# núcleo
	var core := Vector2(0, boss.hurt_box.position.y)
	var pulse := 0.5 + 0.5 * sin(time * (6.0 if boss.core_open else 2.5))
	var radius := 30.0 if boss.core_open else 18.0
	var col := TEAL
	if boss.is_stunned:
		col = Color(1.0, 0.94, 0.75)
	draw_circle(core, radius + 10.0 + pulse * 6.0, Color(col, 0.18))
	draw_circle(core, radius, Color(col, 0.65 + 0.35 * pulse))
	if not boss.core_open:
		# placas de cristal fechando o núcleo
		for a in 4:
			var ang := a * TAU / 4.0 + 0.4
			var tip := core + Vector2.RIGHT.rotated(ang) * 30.0
			draw_line(core, tip, Color(BODY_LIGHT, 0.95), 8.0)
	if state == S.BEAM_CHARGE:
		var o := boss.beam_origin() - boss.global_position
		draw_circle(o, 6.0 + pulse * 4.0, Color(ORANGE, 0.85))
