extends CavernasSpriteVisuals
class_name CavernasEcoRetidoVisuals

## Eco Retido com a arte das tiras (folha cavernas_eco_retido_sheet.png): vulto translúcido de avental,
## bisturi de cristal. Aviso: bisturi erguido piscando teal + uma cópia fraca do vulto (o eco) a seu lado.
## Corte: tira "cut" (quadros 1–2 no golpe, o braço fica estendido até o eco; o 3º, voltando, no começo da
## recuperação) + arco teal. Eco: a cópia mais forte repete a tira "cut", com o mesmo arco mais apagado. Some: tira "fade".
## Origem = um pouco abaixo da ponta do vulto (ele flutua), virado para a direita.

const S := CavernasEcoRetido.AiState
const GHOST_ALPHA := 0.88
const RECOVER_FRAME_TIME := 0.18 # quanto o 3º quadro do corte (o braço voltando) fica no começo da recuperação
const TEX_SLASH: Texture2D = preload("res://assets/sprites/enemy/eco_retido_rastro_corte.png")

func _init() -> void:
	sheet_id = "eco_retido"

func _pick() -> Array:
	var eco := enemy as CavernasEcoRetido
	draw_offset = Vector2(0, sin(time * 3.0) * 2.0)
	tint = Color(1, 1, 1, GHOST_ALPHA)
	match state:
		S.WINDUP:
			if state_time > eco.windup_time * 0.5 and fmod(state_time, 0.12) < 0.07:
				tint = Color(0.8, 1.3, 1.25, GHOST_ALPHA)
			return ["windup", spread("windup", state_time, eco.windup_time * 0.5)]
		S.CUT:
			return ["cut", mini(int(state_time / maxf(eco.cut_active_time, 0.01) * 2.0), 1)]
		S.ECHO_WAIT, S.ECHO:
			return ["cut", 1]
		S.RECOVER:
			if state_time < RECOVER_FRAME_TIME:
				return ["cut", 2]
		S.FADE:
			return ["fade", spread("fade", state_time, eco.fade_time)]
	return ["float", loop("float", time, 6.0)]

func _draw_effects() -> void:
	var s := state
	if _dead_t >= 0.0 or _stun_t >= 0.0:
		return
	# o eco: cópia teal do vulto, um pouco à frente, que espera e repete o corte
	if s in [S.WINDUP, S.CUT, S.ECHO_WAIT, S.ECHO]:
		var echo_alpha := 0.45 if s == S.ECHO else 0.2
		var keep := draw_offset
		draw_offset += Vector2(6, -2)
		var echo_frame := mini(int(state_time / maxf((enemy as CavernasEcoRetido).cut_active_time, 0.01) * 2.0), 1)
		if s == S.ECHO:
			draw_frame("cut", echo_frame, Color(0.5, 1.4, 1.3, echo_alpha))
		else:
			draw_frame("float", 0, Color(0.5, 1.4, 1.3, echo_alpha))
		draw_offset = keep
	if s == S.CUT:
		_arc(0.95, 0.0)
	elif s == S.ECHO:
		_arc(0.55, 6.0)

func _arc(alpha: float, dx: float = 0.0) -> void:
	var center := Vector2(30.0 + dx, -26.0) + draw_offset
	var sz := Vector2(64.0, 54.0)
	draw_texture_rect(TEX_SLASH, Rect2(center - sz * 0.5, sz), false, Color(1.0, 1.0, 1.0, alpha))

func can_flinch() -> bool:
	return state in [S.HOVER, S.CHASE, S.RECOVER]
