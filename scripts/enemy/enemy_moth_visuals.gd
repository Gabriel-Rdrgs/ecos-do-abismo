extends Node2D
class_name EnemyMothVisuals

## Visual PROVISÓRIO da Mariposa de Cinza, desenhado com polígonos (_draw) até a arte chegar
## (prompts em docs/05_ai_handoffs/prompts_arte_mariposa.md).
## Só escuta sinais da EnemyMoth; não decide nada de jogo.
## Poses: flutuando (asas batendo), aviso (asas abertas e erguidas, corpo encolhido para trás),
## mergulho (asas fechadas para trás, como uma flecha), recuperação (asas caídas).

const WING := Color(0.56, 0.55, 0.53)         # cinza de cinza
const WING_DARK := Color(0.30, 0.29, 0.29)
const WING_SPOT := Color(0.78, 0.47, 0.24, 0.85) # pintas de brasa (marca da espécie, não aviso)
const BODY := Color(0.20, 0.19, 0.20)
const EYE := Color(0.92, 0.90, 0.82)

## Batidas de asa por segundo flutuando.
@export var flap_rate: float = 6.0

var _enemy: EnemyMoth
var _time: float = 0.0

func setup(enemy: EnemyMoth) -> void:
	_enemy = enemy

func _process(delta: float) -> void:
	if _enemy == null:
		return
	_time += delta
	queue_redraw()

func _draw() -> void:
	if _enemy == null:
		return
	var state := _enemy.ai_state
	var flap := sin(_time * TAU * flap_rate) # -1..1
	var spread: float      # quanto a asa abre (ângulo)
	var lift: float        # quanto a ponta sobe
	var body_back := 0.0   # corpo puxado para trás (aviso)
	if _enemy.is_dead:
		spread = 0.3
		lift = -6.0
	else:
		match state:
			EnemyMoth.AiState.WINDUP:
				spread = 1.15
				lift = 14.0 + flap * 2.0
				body_back = -4.0
			EnemyMoth.AiState.DIVE:
				spread = 0.15
				lift = -2.0
			EnemyMoth.AiState.RECOVER:
				spread = 0.55
				lift = -8.0 + flap * 2.0
			_:
				spread = 0.75 + flap * 0.25
				lift = 4.0 + flap * 9.0

	# No mergulho o desenho todo aponta para a direção do mergulho (como uma flecha).
	if state == EnemyMoth.AiState.DIVE and not _enemy.is_dead:
		var dir := _enemy.dive_direction
		# o Visual já é espelhado por scale.x (facing): desfaz o espelho no ângulo
		var local := Vector2(dir.x * _enemy.facing_direction, dir.y)
		draw_set_transform(Vector2.ZERO, local.angle(), Vector2.ONE)
	_draw_wing(-1.0, spread, lift, body_back) # asa de trás (mais escura)
	_draw_body(body_back)
	_draw_wing(1.0, spread, lift, body_back)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## side -1 = asa de trás, 1 = asa da frente. A mariposa olha para +x.
func _draw_wing(side: float, spread: float, lift: float, body_back: float) -> void:
	var root := Vector2(-2.0 + body_back, -2.0)
	var length := 24.0 * (0.55 + spread * 0.45)
	var tip := root + Vector2(-length * 0.55, -lift - length * 0.55 * spread)
	var back := root + Vector2(-length, 4.0 - lift * 0.3)
	var lower := root + Vector2(-length * 0.45, 10.0)
	var pts := PackedVector2Array([root, tip, back, lower])
	if side < 0.0:
		var shift := Vector2(4.0, -2.0)
		for i in pts.size():
			pts[i] += shift
		draw_colored_polygon(pts, WING_DARK)
		return
	draw_colored_polygon(pts, WING)
	draw_polyline(PackedVector2Array([root, tip, back, lower, root]), WING_DARK, 1.0)
	draw_circle(root.lerp(back, 0.55) + Vector2(0, -lift * 0.25 - 2.0), 2.4, WING_SPOT)
	draw_circle(root.lerp(tip, 0.6), 1.6, WING_SPOT)

func _draw_body(body_back: float) -> void:
	var c := Vector2(body_back, 0.0)
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(10, -2), c + Vector2(4, -6), c + Vector2(-8, -3),
		c + Vector2(-12, 2), c + Vector2(-6, 6), c + Vector2(6, 4)]), BODY)
	draw_circle(c + Vector2(8, -3), 1.5, EYE)
	# antenas
	draw_line(c + Vector2(8, -5), c + Vector2(13, -12), BODY, 1.0)
	draw_line(c + Vector2(7, -5), c + Vector2(9, -13), BODY, 1.0)
