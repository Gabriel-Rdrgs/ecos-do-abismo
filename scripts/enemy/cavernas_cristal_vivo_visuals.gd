extends CavernasVisuals
class_name CavernasCristalVivoVisuals

## Cristal Vivo com a arte do dev: o corpo (massa de cristal no fundo da arena) e, por cima do buraco do
## meio, o NÚCLEO. Corpo: inteiro, rachado (fase 2, luz laranja) e quebrado (vencido). Núcleo: fechado
## (placas de cristal), aberto (teal) e atordoado (branco-dourado); aberto pulsa. Carregando o feixe: um
## ponto laranja na saída do feixe. Encaixe da arte em CavernasCristalVivoArt (gerado por
## tools/levels/cavernas/processar_cristal_vivo.py). Origem = chão, no meio do corpo.

const S := CavernasCristalVivo.AiState
const A := preload("res://scripts/enemy/cavernas_cristal_vivo_art.gd")
const TEX_GLINT: Texture2D = preload("res://assets/sprites/enemy/lapidario_brilho_aviso.png")

var _body: Dictionary = {}
var _core: Dictionary = {}

func setup(owner_enemy: EnemyBase) -> void:
	super.setup(owner_enemy)
	for n: String in ["corpo", "corpo_rachado", "corpo_quebrado"]:
		_body[n] = load(A.DIR + n + ".png")
	for n: String in ["fechado", "aberto", "atordoado"]:
		_core[n] = load(A.DIR + "nucleo_" + n + ".png")

func _draw() -> void:
	var boss := enemy as CavernasCristalVivo
	if boss == null or _body.is_empty():
		return
	var body_name := "corpo"
	if boss.is_dead:
		body_name = "corpo_quebrado"
	elif boss.in_phase2:
		body_name = "corpo_rachado"
	var shake := Vector2.ZERO
	if state == S.PHASE_CHANGE:
		shake = Vector2(sin(time * 60.0) * 2.0, 0)
	var size := A.BODY_SIZE * 0.5
	draw_texture_rect(_body[body_name], Rect2(Vector2(-A.BODY_HOLE_X * 0.5, -size.y) + shake, size), false)
	if boss.is_dead:
		return
	# núcleo
	var core := Vector2(0, boss.hurt_box.position.y) + shake
	var pulse := 0.5 + 0.5 * sin(time * (6.0 if boss.core_open else 2.5))
	var core_name := "fechado"
	var glow := TEAL
	if boss.is_stunned:
		core_name = "atordoado"
		glow = Color(1.0, 0.94, 0.75)
	elif boss.core_open:
		core_name = "aberto"
	if core_name != "fechado":
		var g := A.CORE_PX * (1.25 + 0.18 * pulse)
		draw_texture_rect(TEX_GLINT, Rect2(core - Vector2(g, g) * 0.5, Vector2(g, g)), false, Color(glow, 0.45))
	var d := A.CORE_PX * (1.0 + (0.04 * pulse if core_name != "fechado" else 0.0))
	draw_texture_rect(_core[core_name], Rect2(core - Vector2(d, d) * 0.5, Vector2(d, d)), false)
	if state == S.BEAM_CHARGE:
		var o := boss.beam_origin() - boss.global_position
		var bs := 34.0 + pulse * 18.0
		draw_texture_rect(TEX_GLINT, Rect2(o - Vector2(bs, bs) * 0.5, Vector2(bs, bs)), false, Color(1.0, 0.62, 0.22, 0.95))
