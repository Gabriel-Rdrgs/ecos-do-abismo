extends PantanoSpriteVisuals
class_name PantanoFolhaVisuals

## Uma Folha Solta com a arte das tiras (pantano_folhas_sheet.png; a origem do quadro é o meio da página).
## Dormindo: "sleep" (uma ponta levanta de vez em quando). Acordando e no ar: "fly" (ainda falta a tira "acordar":
## a subida usa o voo). Tremor do aviso: os quadros 1–2 de "dive" trocando rápido + brilho BRANCO-TEAL (aparável).
## Mergulho: o 3º quadro de "dive" (a página curva como uma lâmina), girado na direção do mergulho. Morte: "tear".

const S := PantanoFolha.AiState
## A página fica um pouco acima da origem (a origem da folha é o chão em que ela dorme).
const LIFT := Vector2(0, -5)
## Direção natural da página do 3º quadro de "dive" (para baixo e para a frente).
const DIVE_ART_ANGLE := PI / 4.0
const EDGE := Color(0.85, 1.0, 0.96)

func _init() -> void:
	sheet_id = "folhas"

func death_anim() -> String:
	return "tear"

func _pick() -> Array:
	var leaf := enemy as PantanoFolha
	draw_offset = LIFT
	match state:
		S.SLEEP:
			return ["sleep", 1 if fmod(time + leaf.slot * 1.3, 3.0) > 2.4 else 0]
		S.WAKE, S.RISE:
			return ["fly", loop("fly", state_time, 8.0)]
		S.HOVER:
			return ["fly", loop("fly", time + leaf.slot * 0.2, 6.0)]
		S.TREMBLE:
			draw_offset = LIFT + Vector2(sin(state_time * 90.0) * 1.2, 0)
			return ["dive", int(state_time * 20.0) % 2]
		S.DIVE:
			var d := leaf.dive_direction
			draw_rotation = Vector2(absf(d.x), d.y).angle() - DIVE_ART_ANGLE
			return ["dive", 2]
		S.SLIDE:
			return ["sleep", 0]
		S.SETTLE:
			return ["fly", 1]
	return ["fly", 0]

func _draw_effects() -> void:
	if state == S.TREMBLE:
		var k := clampf(state_time / (enemy as PantanoFolha).tremble_time, 0.0, 1.0)
		glow(LIFT, 14.0 + 4.0 * k, TEAL, 1.0 + k)
		glow(LIFT, 8.0, EDGE, 0.8 + k)

func can_flinch() -> bool:
	return false
