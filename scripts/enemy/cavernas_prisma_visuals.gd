extends CavernasSpriteVisuals
class_name CavernasPrismaVisuals

## Prisma Vigia com a arte das tiras (folha cavernas_prisma_sheet.png): prisma alto de cristal numa base de
## bronze, com uma lente no meio (a ~40 px do chão: lens_height). Carregando: fica laranja. Atirando: a lente
## brilha. Pulso: a lente pisca e um anel laranja mostra o alcance de verdade (pulse_range).
## Origem = base (o chão). Não vira.

const S := CavernasPrisma.AiState

var _prev_state: int = -1

func _init() -> void:
	sheet_id = "prisma"

func _on_state_changed(new_state: int) -> void:
	_prev_state = state
	super._on_state_changed(new_state)

func _pick() -> Array:
	var prisma := enemy as CavernasPrisma
	match state:
		S.CHARGE:
			return ["charge", spread("charge", state_time, prisma.charge_time)]
		S.COOLDOWN:
			if _prev_state == S.CHARGE and state_time < 0.3:
				return ["fire", loop("fire", state_time, 10.0)]
			if _prev_state == S.PULSE and state_time < 0.2:
				return ["pulse", 2]
		S.PULSE_WINDUP:
			return ["pulse", 0]
		S.PULSE:
			return ["pulse", 1]
	return ["idle", loop("idle", time, 2.0)]

func _draw_effects() -> void:
	if _dead_t >= 0.0:
		return
	var prisma := enemy as CavernasPrisma
	if state == S.PULSE_WINDUP or state == S.PULSE:
		var lens := Vector2(0, -prisma.lens_height)
		draw_arc(lens, prisma.pulse_range, 0.0, TAU, 32, Color(ORANGE, 0.35 if state == S.PULSE_WINDUP else 0.8), 3.0)

func death_anim() -> String:
	return "break"

func can_flinch() -> bool:
	return state in [S.IDLE, S.COOLDOWN]
