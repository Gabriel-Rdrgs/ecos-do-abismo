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

var _dive_rot: float = 0.0

func _init() -> void:
	sheet_id = "folhas"

func death_anim() -> String:
	return "tear"

func _pick() -> Array:
	var leaf := enemy as PantanoFolha
	draw_offset = LIFT
	match state:
		S.SLEEP:
			var wake := fposmod(time + leaf.slot * 1.3, 3.0)
			var lift := 0.0 if wake < 2.2 else clampf((wake - 2.2) / 0.35, 0.0, 1.0)
			return ["sleep", lift, false]
		S.WAKE, S.RISE:
			return ["fly", loop("fly", state_time, 8.0), true]
		S.HOVER:
			return ["fly", loop("fly", time + leaf.slot * 0.2, 6.0), true]
		S.TREMBLE:
			draw_offset = LIFT + Vector2(sin(state_time * 26.0) * 1.5, sin(state_time * 18.0) * 0.7)
			var flap := fposmod(state_time * 6.0, 2.0)
			return ["dive", flap if flap <= 1.0 else 2.0 - flap, false]
		S.DIVE:
			var d := leaf.dive_direction
			var want := Vector2(absf(d.x), d.y).angle() - DIVE_ART_ANGLE
			_dive_rot = lerp_angle(_dive_rot, want, 0.28)
			draw_rotation = _dive_rot
			return ["dive", 2, false]
		S.SLIDE:
			return ["sleep", 0, false]
		S.SETTLE:
			return ["fly", loop("fly", time + leaf.slot * 0.2, 5.0), true]
	return ["fly", 0, false]

func _draw_effects() -> void:
	if state == S.TREMBLE:
		var k := clampf(state_time / (enemy as PantanoFolha).tremble_time, 0.0, 1.0)
		glow(LIFT, 14.0 + 4.0 * k, TEAL, 1.0 + k)
		glow(LIFT, 8.0, EDGE, 0.8 + k)

func can_flinch() -> bool:
	return false
