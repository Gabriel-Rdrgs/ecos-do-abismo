extends PantanoSpriteVisuals
class_name PantanoReiVisuals

## Visual do Rei dos Esporos (PantanoRei): escolhe a animação da folha `pantano_rei_sheet.png`
## e desenha os avisos de cor (laranja/teal/lampejo branco), a raiz no chão e a onda de esporos.
## A raiz, o aviso e a onda usam PNG (`process_pantano_golpes.py`). Sem o arquivo, o retângulo antigo fica.

const WHITE := Color(1.0, 1.0, 1.0, 0.95)
const TEX_ROOT := "res://assets/sprites/enemy/pantano_rei_raiz.png"
const TEX_WARN := "res://assets/sprites/enemy/pantano_rei_raiz_aviso.png"
const TEX_WAVE := "res://assets/sprites/enemy/pantano_rei_onda.png"
## O ponto marcado é o centro do player; os pés ficam ~28 px abaixo.
const FEET := 28.0

var _boss: PantanoRei = null
var _state_t: float = 0.0
var _last_state: int = -1
var _tex_root: Texture2D
var _tex_warn: Texture2D
var _tex_wave: Texture2D

func setup(owner_enemy: EnemyBase) -> void:
	sheet_id = "rei"
	_boss = owner_enemy as PantanoRei
	_tex_root = _load_tex(TEX_ROOT)
	_tex_warn = _load_tex(TEX_WARN)
	_tex_wave = _load_tex(TEX_WAVE)
	super.setup(owner_enemy)

func _load_tex(path: String) -> Texture2D:
	return load(path) as Texture2D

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
		return ["seated_idle", 0, false]
	match _boss.ai_state:
		PantanoRei.AiState.DORMANT, PantanoRei.AiState.IDLE:
			if not _boss.in_phase2:
				return ["seated_idle", _loop("seated_idle", 3.5), true]
			if absf(_boss.velocity.x) > 4.0:
				return ["walk", _loop("walk", 5.0), true]
			return ["stand_idle", _loop("stand_idle", 4.0), true]
		PantanoRei.AiState.RAIN_WINDUP:
			return ["swell", _loop("swell", 4.0), true]
		PantanoRei.AiState.RAIN_CAST:
			return ["rain", once("rain", _state_t, 7.0), false]
		PantanoRei.AiState.TEAL_WINDUP, PantanoRei.AiState.TEAL_CAST:
			return ["teal", once("teal", _state_t, 6.0), false]
		PantanoRei.AiState.BREATH_INHALE:
			return ["inhale", _loop("inhale", 4.0), true]
		PantanoRei.AiState.BREATH_EXHALE:
			return ["exhale", _loop("exhale", 5.0), true]
		PantanoRei.AiState.ROOT_HOLD, PantanoRei.AiState.ROOT_FLASH, PantanoRei.AiState.ROOT_STRIKE:
			return ["root_call", _loop("root_call", 5.0), true]
		PantanoRei.AiState.SHAKE_WINDUP, PantanoRei.AiState.SHAKE:
			return ["shake", _loop("shake", 8.0), true]
		PantanoRei.AiState.PHASE_CHANGE:
			return ["rise", once("rise", _state_t, 2.2), false]
		PantanoRei.AiState.SCEPTER_HOLD, PantanoRei.AiState.SCEPTER_FLASH:
			return ["scepter_raise", once("scepter_raise", _state_t, 4.0), false]
		PantanoRei.AiState.SCEPTER_STRIKE:
			return ["scepter_strike", once("scepter_strike", _state_t, 12.0), false]
		PantanoRei.AiState.STOMP_WINDUP:
			return ["stomp_windup", once("stomp_windup", _state_t, 5.0), false]
		PantanoRei.AiState.STOMP_IMPACT, PantanoRei.AiState.STOMP_RECOVER:
			return ["stomp", once("stomp", _state_t, 8.0), false]
		PantanoRei.AiState.JUMP_WINDUP, PantanoRei.AiState.JUMP_AIR:
			return ["jump", once("jump", _state_t, 7.0), false]
	return ["seated_idle", 0, false]

func _loop(anim: String, fps: float) -> float:
	return loop(anim, _state_t, fps)

func _draw_effects() -> void:
	if _boss == null:
		return
	match _boss.ai_state:
		PantanoRei.AiState.RAIN_WINDUP, PantanoRei.AiState.SHAKE_WINDUP, PantanoRei.AiState.STOMP_WINDUP, PantanoRei.AiState.JUMP_WINDUP:
			glow(Vector2(0.0, -82.0), 18.0, ORANGE, 1.3)
		PantanoRei.AiState.TEAL_WINDUP, PantanoRei.AiState.SCEPTER_HOLD:
			glow(Vector2(0.0, -82.0), 18.0, TEAL, 1.4)
		PantanoRei.AiState.SCEPTER_FLASH:
			glow(Vector2(0.0, -82.0), 22.0, WHITE, 1.8)
	if _boss.root_warning or _boss.root_flashing or _boss.root_active:
		_draw_root(to_local(_boss.root_pos))
	if _boss.wave_active:
		_draw_wave(to_local(_boss.wave_origin))

## Raiz aparável: o aviso é a rachadura teal no chão, o lampejo pinta a rachadura de branco
## e o golpe sobe a raiz. A hitbox continua a mesma (48×68 em volta do ponto marcado).
func _draw_root(p: Vector2) -> void:
	var floor_y := p.y + FEET
	if _boss.root_active:
		if _tex_root != null:
			draw_texture_rect(_tex_root, Rect2(p.x - 26.0, floor_y - 96.0, 52.0, 96.0), false)
			glow(Vector2(p.x, floor_y - 4.0), 22.0, TEAL, 0.8)
		else:
			draw_rect(Rect2(p.x - 16.0, p.y - 64.0, 32.0, 64.0), Color(0.22, 0.45, 0.34, 0.92))
			draw_rect(Rect2(p.x - 16.0, p.y - 64.0, 32.0, 64.0), TEAL, false, 2.0)
		return
	if _tex_warn != null:
		# O lampejo clareia a rachadura: o modulate multiplica, então passa de 1 para estourar o branco.
		var tint := Color(2.4, 2.4, 2.2, 1.0) if _boss.root_flashing else Color.WHITE
		var h := 20.0 if _boss.root_flashing else 16.0
		draw_texture_rect(_tex_warn, Rect2(p.x - 32.0, floor_y - h, 64.0, h), false, tint)
		if _boss.root_flashing:
			glow(Vector2(p.x, floor_y - 4.0), 20.0, WHITE, 1.1)
		else:
			glow(Vector2(p.x, floor_y - 4.0), 18.0, TEAL, 0.85)
		return
	if _boss.root_flashing:
		draw_rect(Rect2(p.x - 22.0, p.y - 10.0, 44.0, 10.0), WHITE)
	else:
		draw_rect(Rect2(p.x - 18.0, p.y - 6.0, 36.0, 6.0), TEAL)

## Onda laranja expandindo para os dois lados (acompanha `_boss.wave_radius`).
func _draw_wave(o: Vector2) -> void:
	var r := maxf(_boss.wave_radius, 24.0)
	if _tex_wave == null:
		draw_rect(Rect2(o.x + r - 32.0, o.y - 28.0, 64.0, 28.0), Color(ORANGE.r, ORANGE.g, ORANGE.b, 0.55))
		draw_rect(Rect2(o.x - r - 32.0, o.y - 28.0, 64.0, 28.0), Color(ORANGE.r, ORANGE.g, ORANGE.b, 0.55))
		return
	var size := Vector2(84.0, 36.0)
	draw_texture_rect(_tex_wave, Rect2(o.x + r - size.x * 0.5, o.y - size.y, size.x, size.y), false)
	draw_set_transform(Vector2(o.x - r + size.x * 0.5, o.y), 0.0, Vector2(-1.0, 1.0))
	draw_texture_rect(_tex_wave, Rect2(0.0, -size.y, size.x, size.y), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
