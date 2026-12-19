extends CavernasSpriteVisuals
class_name CavernasGolemVisuals

## Golem de Cristal com a arte das tiras (folha cavernas_golem_sheet.png). Aviso: braço erguido com a maça
## de cristal, que pisca teal. Preso: maça enterrada, costas expostas. Sacudir: cristais das costas laranja
## e o corpo treme. Origem = pés, virado para a direita.

const S := CavernasGolem.AiState

func _init() -> void:
	sheet_id = "golem"

func _pick() -> Array:
	var golem := enemy as CavernasGolem
	draw_offset = Vector2.ZERO
	tint = Color.WHITE
	match state:
		S.TURN:
			return ["turn", spread("turn", state_time, golem.turn_time)]
		S.WINDUP:
			if fmod(state_time, 0.08) < 0.05:
				tint = Color(0.9, 1.25, 1.2)
			return ["windup", spread("windup", state_time, golem.windup_time * 0.7)]
		S.SLAM:
			return ["slam", spread("slam", state_time, golem.slam_active_time)]
		S.STUCK:
			return ["stuck", loop("stuck", state_time, 3.0)]
		S.SHAKE_WINDUP:
			draw_offset = Vector2(sin(time * 70.0) * 1.0, 0)
			return ["shake", 0]
		S.SHAKE:
			draw_offset = Vector2(sin(time * 70.0) * 2.0, 0)
			return ["shake", 1]
	if absf(enemy.velocity.x) < 5.0:
		return ["idle", loop("idle", time, 2.0)]
	return ["walk", loop("walk", time, 6.0)]

func can_flinch() -> bool:
	return state in [S.PATROL, S.CHASE]
