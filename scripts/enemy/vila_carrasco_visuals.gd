extends Node2D
class_name VilaCarrascoVisuals

## Visual PROVISÓRIO do Carrasco, desenhado em código (silhueta encapuzada + machado + corrente) até a
## arte K1–K20 (docs/05_ai_handoffs/prompts_arte_vila.md). Só escuta o VilaCarrasco; não decide nada de jogo.
## Lê cada golpe pela pose do machado: erguido (segurado, treme), cravado no chão, baixo (varredura),
## mãos à frente (agarrão). Avisos não aparáveis acendem em laranja, como no resto do jogo.
## Desenhado virado para a direita (o nó Visual espelha com scale.x).

const CLOTH := Color(0.16, 0.15, 0.16)
const CLOTH_LIGHT := Color(0.27, 0.25, 0.25)
const SKIN := Color(0.42, 0.36, 0.32)
const IRON := Color(0.55, 0.56, 0.58)
const WOOD := Color(0.33, 0.24, 0.16)
const CHAIN := Color(0.45, 0.44, 0.42)
const ORANGE := Color(1.0, 0.55, 0.15)
const STUN_GOLD := Color(1.0, 0.9, 0.6)

var _boss: VilaCarrasco
var _time: float = 0.0
## Ângulo do cabo (rad, 0 = para a frente na horizontal; negativo = para cima).
var _axe_angle: float = 0.6
var _axe_target: float = 0.6
var _hands := Vector2(16, -62)

func setup(boss: VilaCarrasco) -> void:
	_boss = boss
	boss.state_changed.connect(_on_state_changed)
	_on_state_changed(boss.state)

func _on_state_changed(state: VilaCarrasco.State) -> void:
	match state:
		VilaCarrasco.State.CHOP_WINDUP:
			_axe_target = -2.2 # erguido atrás da cabeça
		VilaCarrasco.State.CHOP, VilaCarrasco.State.CHOP_STUCK:
			_axe_target = 1.1 # cravado no chão à frente
		VilaCarrasco.State.SWEEP_WINDUP:
			_axe_target = 2.6 # puxado para trás, baixo
		VilaCarrasco.State.SWEEP, VilaCarrasco.State.SWEEP_RECOVER:
			_axe_target = 0.35 # rente ao chão, à frente
		VilaCarrasco.State.GRAB_WINDUP, VilaCarrasco.State.GRAB:
			_axe_target = 1.9 # machado de lado, mãos livres
		VilaCarrasco.State.CHAIN_WINDUP:
			_axe_target = -2.8 # girando acima da cabeça
		_:
			_axe_target = 0.9
	if state == VilaCarrasco.State.CHOP:
		_axe_angle = _axe_target # desce de uma vez (o "bate rápido")
	if state == VilaCarrasco.State.SWEEP:
		_axe_angle = _axe_target

func _process(delta: float) -> void:
	if _boss == null:
		return
	_time += delta
	_axe_angle = lerp_angle(_axe_angle, _axe_target, minf(delta * 10.0, 1.0))
	if _boss.state == VilaCarrasco.State.CHAIN_WINDUP:
		_axe_angle = -1.6 + sin(_time * 14.0) * 1.2 # girando
	queue_redraw()

func _draw() -> void:
	if _boss == null:
		return
	var dead := _boss.is_dead
	var lean := 10.0 if _boss.state in [VilaCarrasco.State.STAGGER, VilaCarrasco.State.PARRIED] else 0.0
	if dead:
		lean = 30.0
	# corpo: manto largo, capuz pontudo
	var body := PackedVector2Array([Vector2(-30, 0), Vector2(30, 0), Vector2(22 + lean * 0.3, -70),
		Vector2(14 + lean, -96), Vector2(2 + lean, -108), Vector2(-14 + lean, -94), Vector2(-24, -66)])
	draw_colored_polygon(body, CLOTH)
	draw_polyline(body + PackedVector2Array([body[0]]), CLOTH_LIGHT, 2.0)
	# rosto escondido: só a fenda do capuz
	draw_line(Vector2(4 + lean, -90), Vector2(14 + lean, -88), Color(0.05, 0.05, 0.05), 3.0)
	# braços até as mãos
	draw_line(Vector2(0 + lean * 0.5, -72), _hands, SKIN, 7.0)
	# o aviso não aparável: brilho laranja em volta
	var unparryable := _boss.state in VilaCarrasco.UNPARRYABLE_WINDUPS
	if unparryable:
		var pulse := 0.35 + 0.25 * sin(_time * 18.0)
		draw_circle(Vector2(0, -56), 64.0, Color(ORANGE, pulse * 0.35))
	if _boss.is_stunned:
		draw_circle(Vector2(0, -116), 8.0 + 2.0 * sin(_time * 8.0), Color(STUN_GOLD, 0.7))
	# machado na corrente (fase 2) ou na mão
	if _boss.chain_length > 1.0:
		var tip := Vector2(_boss.chain_length, -_boss.chain_height)
		_draw_chain(_hands, tip)
		_draw_axe_head(tip, 0.0, true)
		return
	var dir := Vector2.from_angle(_axe_angle)
	var end := _hands + dir * 70.0
	draw_line(_hands - dir * 16.0, end, WOOD, 5.0)
	_draw_axe_head(end, _axe_angle, unparryable)

func _draw_axe_head(at: Vector2, angle: float, glow: bool) -> void:
	var n := Vector2.from_angle(angle + PI / 2.0)
	var d := Vector2.from_angle(angle)
	var blade := PackedVector2Array([at - d * 6.0, at + n * 22.0 - d * 2.0, at + n * 20.0 + d * 14.0, at + d * 6.0])
	if glow:
		draw_circle(at + n * 10.0, 22.0, Color(ORANGE, 0.3))
	draw_colored_polygon(blade, IRON)

func _draw_chain(from: Vector2, to: Vector2) -> void:
	var links := int(from.distance_to(to) / 9.0)
	for i in links:
		var p := from.lerp(to, float(i) / maxf(links, 1))
		draw_circle(p, 2.5, CHAIN)
