extends PantanoSpriteVisuals
class_name PantanoReiVisuals

## Visual do Rei dos Esporos (PantanoRei): escolhe a animação da folha `pantano_rei_sheet.png`
## e desenha os avisos de cor (laranja/teal/lampejo branco), a raiz no chão e a onda de esporos.

const WHITE := Color(1.0, 1.0, 1.0, 0.95)

var _boss: PantanoRei = null
var _state_t: float = 0.0
var _last_state: int = -1

func setup(owner_enemy: EnemyBase) -> void:
	sheet_id = "rei"
	_boss = owner_enemy as PantanoRei
	super.setup(owner_enemy)

func _process(delta: float) -> void:
	if _boss != null and int(_boss.ai_state) != _last_state:
		_last_state = int(_boss.ai_state)
		_state_t = 0.0
	else:
		_state_t += delta
	super._process(delta)

func death_anim() -> String:
	return "death2" if _boss != null and _boss.in_phase2 else "death1"

func can_flinch() -> bool:
	return _boss != null and _boss.ai_state == PantanoRei.AiState.IDLE

func _pick() -> Array:
	if _boss == null:
		return ["seated_idle", 0]
	match _boss.ai_state:
		PantanoRei.AiState.DORMANT, PantanoRei.AiState.IDLE:
			if not _boss.in_phase2:
				return ["seated_idle", _loop("seated_idle", 3.5)]
			if absf(_boss.velocity.x) > 4.0:
				return ["walk", _loop("walk", 5.0)]
			return ["stand_idle", _loop("stand_idle", 4.0)]
		PantanoRei.AiState.RAIN_WINDUP:
			return ["swell", _loop("swell", 4.0)]
		PantanoRei.AiState.RAIN_CAST:
			return ["rain", once("rain", _state_t, 7.0)]
		PantanoRei.AiState.TEAL_WINDUP, PantanoRei.AiState.TEAL_CAST:
			return ["teal", once("teal", _state_t, 6.0)]
		PantanoRei.AiState.BREATH_INHALE:
			return ["inhale", _loop("inhale", 4.0)]
		PantanoRei.AiState.BREATH_EXHALE:
			return ["exhale", _loop("exhale", 5.0)]
		PantanoRei.AiState.ROOT_HOLD, PantanoRei.AiState.ROOT_FLASH, PantanoRei.AiState.ROOT_STRIKE:
			return ["root_call", _loop("root_call", 5.0)]
		PantanoRei.AiState.SHAKE_WINDUP, PantanoRei.AiState.SHAKE:
			return ["shake", _loop("shake", 8.0)]
		PantanoRei.AiState.PHASE_CHANGE:
			return ["rise", once("rise", _state_t, 2.2)]
		PantanoRei.AiState.SCEPTER_HOLD, PantanoRei.AiState.SCEPTER_FLASH:
			return ["scepter_raise", once("scepter_raise", _state_t, 4.0)]
		PantanoRei.AiState.SCEPTER_STRIKE:
			return ["scepter_strike", once("scepter_strike", _state_t, 12.0)]
		PantanoRei.AiState.STOMP_WINDUP:
			return ["stomp_windup", once("stomp_windup", _state_t, 5.0)]
		PantanoRei.AiState.STOMP_IMPACT, PantanoRei.AiState.STOMP_RECOVER:
			return ["stomp", once("stomp", _state_t, 8.0)]
		PantanoRei.AiState.JUMP_WINDUP, PantanoRei.AiState.JUMP_AIR:
			return ["jump", once("jump", _state_t, 7.0)]
	return ["seated_idle", 0]

func _loop(anim: String, fps: float) -> int:
	var n := frames(anim)
	return 0 if n <= 0 else int(floor(_state_t * fps)) % n

func _draw_effects() -> void:
	if _boss == null:
		return
	match _boss.ai_state:
		PantanoRei.AiState.RAIN_WINDUP, PantanoRei.AiState.SHAKE_WINDUP, PantanoRei.AiState.STOMP_WINDUP, PantanoRei.AiState.JUMP_WINDUP:
			draw_circle(Vector2(0.0, -82.0), 14.0, Color(ORANGE.r, ORANGE.g, ORANGE.b, 0.55))
		PantanoRei.AiState.TEAL_WINDUP, PantanoRei.AiState.SCEPTER_HOLD:
			draw_circle(Vector2(0.0, -82.0), 14.0, Color(TEAL.r, TEAL.g, TEAL.b, 0.6))
		PantanoRei.AiState.SCEPTER_FLASH:
			draw_circle(Vector2(0.0, -82.0), 20.0, WHITE)
	if _boss.root_warning or _boss.root_flashing or _boss.root_active:
		var p := to_local(_boss.root_pos)
		if _boss.root_active:
			draw_rect(Rect2(p.x - 16.0, p.y - 64.0, 32.0, 64.0), Color(0.22, 0.45, 0.34, 0.92))
			draw_rect(Rect2(p.x - 16.0, p.y - 64.0, 32.0, 64.0), TEAL, false, 2.0)
		elif _boss.root_flashing:
			draw_rect(Rect2(p.x - 22.0, p.y - 10.0, 44.0, 10.0), WHITE)
		else:
			draw_rect(Rect2(p.x - 18.0, p.y - 6.0, 36.0, 6.0), TEAL)
	if _boss.wave_active:
		var o := to_local(_boss.wave_origin)
		draw_rect(Rect2(o.x - 96.0, o.y - 28.0, 192.0, 28.0), Color(ORANGE.r, ORANGE.g, ORANGE.b, 0.45))
