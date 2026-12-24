extends EnemyBasicVisuals
class_name ValeSeguidorVisuals

## Visual do Seguidor (PROVISÓRIO: a folha do Oco, mais pálida). O brilho do aviso é laranja, no pé: não se apara.

const DANGER := Color(1.0, 0.55, 0.2)

func _init() -> void:
	windup_sound = &"seguidor_warn"
	attack_sound = &"seguidor_corrida"

func _process(delta: float) -> void:
	super._process(delta)
	if _glint == null or _enemy.is_dead:
		return
	_glint.visible = _enemy.ai_state == EnemyBasic.AiState.WINDUP and not _enemy.is_stunned
	if _glint.visible: # raspa o pé três vezes: três pulsos
		var pulse := absf(sin(clampf(_windup_t / _enemy.windup_time, 0.0, 1.0) * PI * 3.0))
		_glint.position = Vector2(-8.0, 22.0)
		_glint.scale = Vector2.ONE * (0.12 + 0.14 * pulse)
		_glint.modulate = Color(DANGER, 0.35 + 0.65 * pulse)

func _on_ai_state_changed(state: EnemyBasic.AiState) -> void:
	super._on_ai_state_changed(state)
	if state == EnemyBasic.AiState.ATTACK:
		animation_player.play("walk") # a corrida
	elif state == EnemyBasic.AiState.RECOVER and (_enemy as ValeSeguidor).is_dizzy:
		animation_player.play(StunAnimation.STUN_LOOP)
