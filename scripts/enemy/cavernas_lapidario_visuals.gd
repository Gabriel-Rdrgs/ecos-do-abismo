extends CavernasSpriteVisuals
class_name CavernasLapidarioVisuals

## Lapidário com a arte das tiras (folha cavernas_lapidario_sheet.png): alto e magro, manto de oficina,
## lente de lapidar, duas lâminas curtas de cristal. Aviso dos cortes: lâminas erguidas (teal). Cortes: a
## lâmina da frente, a de trás e o 4º mais pesado. Estocada: lâminas LARANJA à frente. X: lâminas cruzadas
## na frente do rosto, tremendo. De costas depois da estocada: "exposed". Origem = pés, virado à direita.

const S := CavernasLapidario.AiState
const CUT_ANIMS := ["cut_a", "cut_b", "cut_a", "cut_final"]

var _cut_anim: String = "cut_a"
## Segundos desde o último golpe (o fim do corte continua no estado seguinte).
var _cut_t: float = 99.0

func _init() -> void:
	sheet_id = "lapidario"

func _on_state_changed(new_state: int) -> void:
	if new_state == S.CUT:
		var lap := enemy as CavernasLapidario
		_cut_anim = CUT_ANIMS[clampi(lap.cut_index, 0, CUT_ANIMS.size() - 1)]
		_cut_t = 0.0
	super._on_state_changed(new_state)

func _process(delta: float) -> void:
	_cut_t += delta
	super._process(delta)

func _pick() -> Array:
	var lap := enemy as CavernasLapidario
	draw_offset = Vector2.ZERO
	tint = Color.WHITE
	match state:
		S.DORMANT:
			return ["idle", 0]
		S.CUT:
			return [_cut_anim, 1]
		S.CUT_WINDUP:
			if _cut_t < 0.12:
				return [_cut_anim, 2]
			var hold := lap.cut_windups[clampi(lap.cut_index, 0, lap.cut_windups.size() - 1)]
			return ["cut_windup", spread("cut_windup", state_time, hold * 0.6)]
		S.RECOVER:
			if _cut_t < 0.2:
				return [_cut_anim, 2]
		S.THRUST_BACK:
			return ["thrust_windup", 0]
		S.THRUST_WINDUP:
			return ["thrust_windup", 1]
		S.THRUST:
			return ["thrust", mini(int(state_time * 12.0), 1)]
		S.EXPOSED:
			return ["exposed", loop("exposed", state_time, 3.0)]
		S.X_HOLD:
			draw_offset = Vector2(sin(time * 60.0) * 0.6, 0)
			if state_time < 0.12:
				return ["x_hold", 0]
			return ["x_hold", 1 + int(state_time * 8.0) % 2]
		S.X_CUT:
			return ["x_cut", once("x_cut", state_time, 12.0)]
		S.CARVE:
			return ["carve", once("carve", state_time, 8.0)]
		S.BACKSTEP:
			return ["backstep", spread("backstep", state_time, lap.backstep_time)]
		S.PARRIED:
			return ["hurt", 1]
	if absf(enemy.velocity.x) < 5.0:
		return ["idle", loop("idle", time, 2.0)]
	return ["walk", loop("walk", time, 7.0)]

func can_flinch() -> bool:
	return state in [S.CHASE, S.RECOVER]
