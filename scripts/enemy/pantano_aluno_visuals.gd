extends PantanoSpriteVisuals
class_name PantanoAlunoVisuals

## Aluno Enlouquecido com a arte das tiras (pantano_aluno_sheet.png): manto de estudante, fungo nas costas, livro
## aberto numa mão e o estilete na outra. Anda lendo ("walk"). A lição: tira "taps" (estilete erguido, batida
## acesa em TEAL no livro, erguido de novo; o compasso é igual sempre) + um brilho TEAL na ponta do estilete em cada
## batida (aparável). Estocada: "thrust" (o 1º quadro com a lâmina acesa). Relê ("reread"), vira a página ("page").
## Atordoado: "stun" (o livro cai). Origem = entre os pés, virado para a direita.

const S := PantanoAluno.AiState
## Ponta do estilete erguido (aviso) e da estocada.
const BLADE_UP := Vector2(26, -54)
const BLADE_THRUST := Vector2(62, -38)

func _init() -> void:
	sheet_id = "aluno"

func _pick() -> Array:
	var a := enemy as PantanoAluno
	match state:
		S.TAP1:
			return ["taps", 0 if state_time < a.tap_time * 0.5 else 1]
		S.TAP2:
			return ["taps", 2 if state_time < a.tap_time * 0.5 else 1]
		S.GAP:
			return ["taps", 2]
		S.THRUST:
			return ["thrust", 0]
		S.REREAD:
			if state_time < 0.12:
				return ["thrust", 1]
			return ["reread", loop("reread", state_time, 2.5)]
		S.PAGE:
			return ["page", spread("page", state_time, a.page_time)]
		S.CHASE:
			return ["walk", loop("walk", time, 7.0)]
	return ["walk", loop("walk", time, 5.0)]

func _draw_effects() -> void:
	var a := enemy as PantanoAluno
	match state:
		S.TAP1, S.TAP2:
			# a batida: um pulso teal no estilete
			var k := 1.0 - absf(state_time / a.tap_time - 0.6) * 2.0
			if k > 0.0:
				glow(BLADE_UP, 9.0, TEAL, 1.6 * k)
		S.GAP:
			glow(BLADE_UP, 10.0, TEAL, 2.0)
		S.THRUST:
			glow(BLADE_THRUST, 8.0, TEAL, 2.0)

func can_flinch() -> bool:
	return state in [S.WALK, S.CHASE, S.REREAD]
