extends CavernasVisuals
class_name CavernasPrismaVisuals

## Prisma Vigia provisório: prisma alto de cristal numa base de pedra, com uma lente no meio.
## Carregando: a lente acende laranja (mais forte perto do disparo). Pulso: a lente pisca e um anel
## laranja mostra o alcance. Origem = base (o chão). Não vira (a lente aponta para a mira).

func _draw() -> void:
	var s := CavernasPrisma.AiState
	var prisma := enemy as CavernasPrisma
	# base
	shape(PackedVector2Array([Vector2(-16, 0), Vector2(-12, -8), Vector2(12, -8), Vector2(16, 0)]), ROCK)
	# prisma
	shape(PackedVector2Array([Vector2(-11, -8), Vector2(-9, -52), Vector2(0, -68), Vector2(9, -52), Vector2(11, -8)]),
		Color(CRYSTAL_DIM, 0.9))
	draw_line(Vector2(0, -66), Vector2(0, -10), Color(CRYSTAL, 0.6), 1.5)
	# lente
	var lens := Vector2(0, -40)
	var glow := 0.0
	if state == s.CHARGE:
		glow = clampf(state_time / prisma.charge_time, 0.0, 1.0)
	elif state == s.PULSE_WINDUP:
		glow = 1.0 if fmod(state_time, 0.1) < 0.06 else 0.3
	var lens_color := CRYSTAL.lerp(ORANGE, glow)
	draw_circle(lens, 7.0, OUTLINE)
	draw_circle(lens, 5.5, lens_color)
	draw_circle(lens + prisma.aim * 2.5 * Vector2(visual_flip(), 1), 2.0, Color(1, 1, 1, 0.8))
	if state == s.PULSE_WINDUP or state == s.PULSE:
		draw_arc(lens, prisma.pulse_range, 0.0, TAU, 32, Color(ORANGE, 0.35 if state == s.PULSE_WINDUP else 0.8), 3.0)

## O Visual pode estar espelhado (scale.x) pelo EnemyBase; a mira é global.
func visual_flip() -> float:
	return signf(scale.x) if scale.x != 0.0 else 1.0
