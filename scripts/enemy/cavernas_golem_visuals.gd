extends CavernasVisuals
class_name CavernasGolemVisuals

## Golem de Cristal provisório: corpo largo e baixo de rocha, cristais nas costas, braço direito
## que termina numa maça de cristal. Aviso: o braço sobe e a maça pisca (teal). Preso: maça
## enterrada no chão na frente. Sacudir: os cristais das costas ficam laranja e tremem.
## Origem = pés (o chão), virado para a direita.

func _draw() -> void:
	var s := CavernasGolem.AiState
	var shake := Vector2.ZERO
	if state == s.SHAKE_WINDUP or state == s.SHAKE:
		shake = Vector2(sin(time * 70.0) * 2.0, 0)
	var walk := sin(time * 5.0) * 1.5 if state in [s.PATROL, s.CHASE] else 0.0
	# pernas
	shape(PackedVector2Array([Vector2(-20, 0), Vector2(-20, -14 + walk), Vector2(-6, -14 - walk), Vector2(-6, 0)]), ROCK)
	shape(PackedVector2Array([Vector2(6, 0), Vector2(6, -14 - walk), Vector2(20, -14 + walk), Vector2(20, 0)]), ROCK)
	# corpo (lean para a frente ao virar)
	var lean := -4.0 if state == s.TURN else 0.0
	var body := PackedVector2Array([Vector2(-28, -12), Vector2(-26, -44), Vector2(-8 + lean, -54),
		Vector2(18 + lean, -50), Vector2(26, -30), Vector2(24, -12)])
	for i in body.size():
		body[i] += shake
	shape(body, ROCK_LIGHT)
	# cristais das costas
	var back := ORANGE if state in [s.SHAKE_WINDUP, s.SHAKE] else CRYSTAL
	crystal(Vector2(-22, -40) + shake, 10, 22, back, -4)
	crystal(Vector2(-12, -50) + shake, 12, 26, back, -2)
	crystal(Vector2(-2, -52) + shake, 8, 16, CRYSTAL_DIM if back == CRYSTAL else back, 2)
	# olho
	draw_circle(Vector2(14, -40), 2.5, TEAL)
	# braço + maça
	var mace := Vector2(34, -26)
	if state == s.WINDUP:
		mace = Vector2(18, -72)
	elif state == s.SLAM or state == s.STUCK:
		mace = Vector2(46, -8)
	draw_line(Vector2(18, -38), mace, OUTLINE, 9.0)
	draw_line(Vector2(18, -38), mace, ROCK, 6.0)
	var glow := state == s.WINDUP and fmod(state_time, 0.08) < 0.05
	crystal(mace + Vector2(0, 10), 18, 22, TEAL if glow else CRYSTAL, 0)
	if state == s.STUCK:
		draw_line(Vector2(34, 0), Vector2(58, 0), Color(CRYSTAL_DIM, 0.8), 2.0) # rachado no chão
