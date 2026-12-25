extends ValeSheetVisuals
class_name ValeSeguidorVisuals

## Visual do Seguidor (vale_seguidor_sheet.png, 6 colunas). O brilho do aviso é laranja, no pé: não se apara.

const DANGER := Color(1.0, 0.55, 0.2)

func _init() -> void:
	windup_sound = &"seguidor_warn"
	attack_sound = &"seguidor_corrida"

func _animations() -> Dictionary:
	return {
		&"idle": [[0, 1, 2, 3], 1.6, true],
		&"walk": [[12, 13, 14, 15, 16, 17], 0.8, true],
		&"windup": [[6, 7, 8, 7, 8, 7, 8], 0.6], # agacha e raspa o pé três vezes
		&"attack": [[12, 13, 14, 15, 16, 17], 0.36, true],
		&"recover": [[25, 1], 0.5],
		&"crash": [[18, 19], 0.3],
		&"hurt": [[24, 25], 0.2],
		&"stun": [[24, 20], 0.3],
		&"stun_loop": [[20, 21], 0.7, true],
		&"mercy_fall": [[30, 31, 32], 0.6],
		&"mercy_getup": [[33, 34, 35], 0.6],
		&"death": [[36, 37, 38, 39], 0.9],
	}

func _process(delta: float) -> void:
	super._process(delta)
	if _glint == null or _enemy.is_dead:
		return
	if animation_player.current_animation == "walk":
		animation_player.speed_scale = clampf(absf(_enemy.velocity.x) / 130.0, 0.0, 1.5)
	_glint.visible = _enemy.ai_state == EnemyBasic.AiState.WINDUP and not _enemy.is_stunned
	if _glint.visible: # um pulso a cada raspada
		var pulse := absf(sin(clampf(_windup_t / _enemy.windup_time, 0.0, 1.0) * PI * 3.0))
		_glint.position = Vector2(-26.0, 22.0)
		_glint.scale = Vector2.ONE * (0.12 + 0.14 * pulse)
		_glint.modulate = Color(DANGER, 0.35 + 0.65 * pulse)

func _on_ai_state_changed(state: EnemyBasic.AiState) -> void:
	super._on_ai_state_changed(state)
	if state == EnemyBasic.AiState.PATROL:
		animation_player.play(&"idle")
	elif state == EnemyBasic.AiState.RECOVER and (_enemy as ValeSeguidor).is_dizzy:
		animation_player.play(&"crash")
		animation_player.queue(StunAnimation.STUN_LOOP)
