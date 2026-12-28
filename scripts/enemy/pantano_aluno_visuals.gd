extends PantanoSpriteVisuals
class_name PantanoAlunoVisuals

## Aluno Enlouquecido com a arte das tiras (pantano_aluno_sheet.png): manto de estudante, fungo nas costas, livro
## aberto numa mão e o estilete na outra. Anda lendo ("walk"). A lição: tira "taps" (estilete erguido, batida
## acesa em TEAL no livro, erguido de novo; o compasso é igual sempre) + um brilho TEAL na ponta do estilete em cada
## batida (aparável). Estocada: "thrust" (o 1º quadro com a lâmina acesa). Relê ("reread"), vira a página ("page").
## De longe, a tira "page" com o livro aceso em TEAL: é o aviso da faísca.
## Atordoado: "stun" (o livro cai). Origem = entre os pés, virado para a direita.

const S := PantanoAluno.AiState
## Ponta do estilete erguido (aviso) e da estocada.
const BLADE_UP := Vector2(26, -54)
const BLADE_THRUST := Vector2(62, -38)
const BOOK := Vector2(-10, -38)

var _prev: int = -1

func _init() -> void:
	sheet_id = "aluno"

func setup(owner_enemy: EnemyBase) -> void:
	var a := owner_enemy as PantanoAluno
	sheet_id = "aluno_livre" if (a != null and a.is_freed) else "aluno"
	super.setup(owner_enemy)

func _on_state_changed(new_state: int) -> void:
	_prev = state
	super._on_state_changed(new_state)

func _pick() -> Array:
	var a := enemy as PantanoAluno
	if a != null and a.is_freed:
		if a.is_studying:
			return ["study", loop("study", time, 2.5), true]
		return ["walk", loop("walk", time, 4.2), true]
	match state:
		S.TAP1:
			return ["taps", spread("taps", state_time, a.tap_time), false]
		S.TAP2:
			return ["taps", spread("taps", state_time, a.tap_time), false]
		S.GAP:
			return ["taps", float(frames("taps") - 1), false]
		S.THRUST:
			return ["thrust", 0, false]
		S.CAST:
			return ["page", spread("page", state_time, a.spell_windup), false]
		S.REREAD:
			# Depois da estocada, o braço volta. Depois da faísca, ele só relê.
			if _prev == S.THRUST and state_time < 0.16:
				return ["thrust", 1, false]
			return ["reread", loop("reread", state_time, 2.5), true]
		S.PAGE:
			return ["page", spread("page", state_time, a.page_time), false]
		S.CHASE:
			return ["walk", loop("walk", time, 7.0), true]
	return ["walk", loop("walk", time, 5.0), true]

func _draw_effects() -> void:
	var a := enemy as PantanoAluno
	if a != null and a.is_freed:
		return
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
		S.CAST:
			var k := clampf(state_time / maxf(a.spell_windup, 0.01), 0.0, 1.0)
			glow(BOOK, 10.0 + 6.0 * k, TEAL, 0.7 + k)

func can_flinch() -> bool:
	return state in [S.WALK, S.CHASE, S.REREAD]
