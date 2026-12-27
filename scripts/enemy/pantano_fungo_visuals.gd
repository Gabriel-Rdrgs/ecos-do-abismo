extends PantanoSpriteVisuals
class_name PantanoFungoVisuals

## Fungo Cuspidor com a arte das tiras (pantano_fungo_sheet.png): corpo curvado preso ao chão, chapéu largo.
## Parado: o chapéu respira (tira "idle" em laço). Aviso do cuspe: tira "windup" (o 2º quadro é o chapéu inchado em
## laranja) + brilho LARANJA crescendo no chapéu (não aparável). Cuspe: tira "spit". Fechado: tira "close" (o jogo
## toca de trás para a frente para abrir). Atordoado: a tira "stun" e, no laço (3–4), o sprite balança.
## Origem = a base da raiz, virado para a direita.

const S := PantanoFungo.AiState
const CAP := Vector2(0, -38)

func _init() -> void:
	sheet_id = "fungo"

func _pick() -> Array:
	var f := enemy as PantanoFungo
	match state:
		S.WINDUP:
			return ["windup", spread("windup", state_time, f.windup_time), false]
		S.SPIT:
			return ["spit", spread("spit", state_time, f.spit_time), false]
		S.CLOSING:
			return ["close", spread("close", state_time, f.close_time), false]
		S.CLOSED:
			return ["close", 1, false]
		S.OPENING:
			return ["close", 1.0 - spread("close", state_time, f.open_time), false]
	return ["idle", loop("idle", time, 4.0), true]

func stun_frame(t: float) -> float:
	var i := super.stun_frame(t)
	if i >= 2.0:
		draw_rotation = sin(t * 6.0) * 0.08 # a tira balança pouco: o jogo inclina o sprite
	return i

func _draw_effects() -> void:
	if state == S.WINDUP:
		var f := enemy as PantanoFungo
		var k := clampf(state_time / f.windup_time, 0.0, 1.0)
		glow(CAP, 16.0 + 10.0 * k, ORANGE, 0.6 + k)
	elif state == S.SPIT and state_time < 0.12:
		glow(Vector2(12, -30), 10.0, SPORE, 1.5)

func can_flinch() -> bool:
	return state in [S.IDLE, S.CLOSED]
