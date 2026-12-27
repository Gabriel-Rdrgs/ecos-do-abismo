extends PantanoSpriteVisuals
class_name PantanoSapoVisuals

## Sapo Saltador com a arte das tiras (pantano_sapo_sheet.png). Parado: "idle" em laço. Agacha: "crouch" (aviso do
## salto) + brilho LARANJA no chão embaixo. Salto: "jump" (o 1º na saída, o 2º subindo, o 3º caindo). Pouso: "land".
## Papo: "sac" (o 2º quadro é o papo laranja aceso) + brilho LARANJA no papo. Língua: o corpo de boca aberta
## ("tongue") e a língua pintada (`pantano_sapo_lingua.png`) até onde chegou; errou: a tira "stuck" (a língua até o
## chão) e o resto deitado no chão, até a ponta. Sem o PNG, a linha antiga fica. Desequilibrado: "offbalance".
## Origem = entre as patas, virado para a direita.

const S := PantanoSapo.AiState
const TONGUE := Color(0.86, 0.5, 0.52)
const TONGUE_DARK := Color(0.42, 0.18, 0.2)
const TEX_TONGUE := "res://assets/sprites/enemy/pantano_sapo_lingua.png"
const SAC := Vector2(16, -10)
## Onde a língua da tira "stuck" encosta no chão (px, do centro).
const STUCK_TIP_X := 50.0

var _tex_tongue: Texture2D

func _init() -> void:
	sheet_id = "sapo"

func setup(owner_enemy: EnemyBase) -> void:
	_tex_tongue = load(TEX_TONGUE) as Texture2D
	super.setup(owner_enemy)

func _pick() -> Array:
	var sapo := enemy as PantanoSapo
	match state:
		S.CROUCH:
			return ["crouch", spread("crouch", state_time, sapo.crouch_time * 0.6), false]
		S.JUMP:
			if state_time < 0.1:
				return ["jump", state_time / 0.1, false]
			var fall := clampf(inverse_lerp(-90.0, 90.0, sapo.velocity.y), 0.0, 1.0)
			return ["jump", 1.0 + fall, false]
		S.LAND:
			return ["land", spread("land", state_time, sapo.land_time), false]
		S.OFFBALANCE:
			draw_offset = Vector2(sin(state_time * 16.0) * 1.4, 0)
			return ["offbalance", spread("offbalance", state_time, sapo.offbalance_time), false]
		S.SAC:
			return ["sac", spread("sac", state_time, sapo.sac_time), false]
		S.TONGUE, S.GRAB:
			return ["tongue", 2, false]
		S.STUCK:
			return ["stuck", loop("stuck", time, 4.0), true]
	return ["idle", loop("idle", time, 3.0), true]

func _draw_effects() -> void:
	var sapo := enemy as PantanoSapo
	match state:
		S.CROUCH:
			var k := clampf(state_time / sapo.crouch_time, 0.0, 1.0)
			glow(Vector2(0, -2), 18.0 + 8.0 * k, ORANGE, 0.7 + k)
		S.SAC:
			var k := clampf(state_time / sapo.sac_time, 0.0, 1.0)
			glow(SAC, 10.0 + 8.0 * k, ORANGE, 0.8 + k)
		S.TONGUE, S.GRAB:
			_tongue(PantanoSapo.MOUTH, PantanoSapo.MOUTH + Vector2(sapo.tongue_length, 0))
		S.STUCK:
			var tip := PantanoSapo.MOUTH.x + sapo.tongue_range
			if tip > STUCK_TIP_X:
				_tongue(Vector2(STUCK_TIP_X - 2.0, -1.5), Vector2(tip, -1.5))

func _tongue(from: Vector2, to: Vector2) -> void:
	var length := to.x - from.x
	if length < 1.0:
		return
	if _tex_tongue != null:
		var h := 14.0 if from.y < -8.0 else 9.0
		draw_texture_rect(_tex_tongue, Rect2(from.x, from.y - h * 0.5, length, h), false)
		return
	draw_line(from, to, TONGUE_DARK, 5.0)
	draw_line(from, to, TONGUE, 3.0)
	draw_circle(to, 3.5, TONGUE_DARK)
	draw_circle(to, 2.6, Color(0.95, 0.55, 0.4))

func can_flinch() -> bool:
	return state in [S.IDLE, S.LAND]
