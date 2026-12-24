extends ValeSheetVisuals
class_name ValeCarniceiroVisuals

## Visual do Carniceiro de Pedra (vale_carniceiro_sheet.png, 6 colunas): cada mordida com o seu quadro, o rosnado no meio.
## O brilho teal dos dentes (o de todo golpe que se apara) aparece no fim de cada aviso.

func _init() -> void:
	windup_sound = &"carniceiro_warn"
	attack_sound = &"carniceiro_mordida"

func _animations() -> Dictionary:
	return {
		&"idle": [[0, 1, 0, 1, 0, 1, 2, 3, 2, 3], 3.6, true], # rói, para e escuta
		&"walk": [[6, 7, 8, 9, 10, 11], 0.72, true],
		&"windup": [[12], 0.45],
		&"attack": [[13], 0.15],
		&"windup2": [[14], 0.35],
		&"attack2": [[15], 0.15],
		&"growl": [[18, 19], 0.16, true],
		&"windup3": [[24, 25], 0.45],
		&"attack3": [[26, 27], 0.12],
		&"recover": [[27, 27, 15], 0.9],
		&"hurt": [[30, 31], 0.2],
		&"stun": [[36, 37], 0.3],
		&"stun_loop": [[38, 39], 0.8, true],
		&"mercy_fall": [[42, 43, 44], 0.6],
		&"mercy_getup": [[45, 46, 47], 0.6],
		&"death": [[48, 49, 50, 51], 0.9],
	}

func _process(delta: float) -> void:
	super._process(delta)
	if _glint == null or _enemy.is_dead:
		return
	if animation_player.current_animation == "walk":
		animation_player.speed_scale = clampf(absf(_enemy.velocity.x) / 90.0, 0.0, 1.8)
	if _glint.visible: # nos dentes
		_glint.position = Vector2(28.0, -30.0) if (_enemy as ValeCarniceiro).bite == 2 else Vector2(34.0, -8.0)

func _on_ai_state_changed(state: EnemyBasic.AiState) -> void:
	super._on_ai_state_changed(state)
	var beast := _enemy as ValeCarniceiro
	match state:
		EnemyBasic.AiState.PATROL:
			animation_player.play(&"idle")
		EnemyBasic.AiState.WINDUP:
			if beast.bite > 0:
				animation_player.play(&"windup2" if beast.bite == 1 else &"windup3")
		EnemyBasic.AiState.ATTACK:
			if beast.bite > 0:
				animation_player.play(&"attack2" if beast.bite == 1 else &"attack3")
			if beast.bite == 2:
				AudioManager.play(&"carniceiro_terceira", beast.global_position)
		EnemyBasic.AiState.RECOVER:
			if beast.is_growling:
				animation_player.play(&"growl")
				AudioManager.play(&"carniceiro_rosna", beast.global_position)

func _on_health_changed(current: int, maximum: int) -> void:
	if not (_enemy as ValeCarniceiro).is_growling: # rosnando ele só pisca: a pausa é o aviso
		super._on_health_changed(current, maximum)
