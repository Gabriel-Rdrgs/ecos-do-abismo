extends ValeSheetVisuals
class_name ValeSedentoVisuals

## Visual provisório do Sedento (reaproveita a folha do Carniceiro em escala maior com brilho âmbar até chegarem as
## tiras próprias ZS1–ZS7 em docs/05_ai_handoffs/prompts_assets_faltantes_vale.md).

const SedentoScript := preload("res://scripts/enemy/vale_sedento.gd")
const AMBER_TINT := Color(1.18, 0.86, 0.62)
const UNPARRYABLE_TINT := Color(1.65, 0.72, 0.25)

func _init() -> void:
	windup_sound = &"sedento_warn"
	attack_sound = &"sedento_mordida"

func setup(enemy: EnemyBasic) -> void:
	super.setup(enemy)
	sprite.modulate = AMBER_TINT
	if enemy != null and enemy.has_signal("healed"):
		enemy.connect("healed", _on_healed)

func _animations() -> Dictionary:
	return {
		&"idle": [[0, 1, 0, 1, 2, 3], 2.8, true],
		&"walk": [[6, 7, 8, 9, 10, 11], 0.85, true],
		&"windup": [[12], 0.5],
		&"attack": [[13], 0.16],
		&"windup2": [[24, 25], 0.25],
		&"attack2": [[26, 27], 0.16],
		&"growl": [[18, 19], 0.2, true],
		&"pounce_warn": [[18, 24], 0.6],
		&"pounce": [[26, 27], 0.45],
		&"lick": [[0, 1], 0.4, true],
		&"recover": [[27, 15], 0.9],
		&"hurt": [[30, 31], 0.2],
		&"stun": [[36, 37], 0.3],
		&"stun_loop": [[38, 39], 0.8, true],
		&"mercy_fall": [[42, 43, 44], 0.6],
		&"mercy_getup": [[45, 46, 47], 0.6],
		&"death": [[48, 49, 50, 51], 0.9],
	}

func _on_ai_state_changed(state: EnemyBasic.AiState) -> void:
	if _enemy == null:
		return
	sprite.modulate = AMBER_TINT
	var move: int = int(_enemy.get("move"))
	match state:
		EnemyBasic.AiState.PATROL:
			animation_player.play(&"idle")
		EnemyBasic.AiState.CHASE:
			animation_player.play(&"walk")
		EnemyBasic.AiState.WINDUP:
			if bool(_enemy.call("is_unparryable_windup")):
				sprite.modulate = UNPARRYABLE_TINT
				animation_player.play(&"pounce_warn")
				var snd := &"sedento_farejar_warn" if move == SedentoScript.Move.SNIFF else &"sedento_bote_warn"
				AudioManager.play(snd, _enemy.global_position)
				AudioManager.play(&"unparryable", _enemy.global_position)
			else:
				animation_player.play(&"windup2" if int(_enemy.get("bite_step")) == 1 else &"windup")
				AudioManager.play(windup_sound, _enemy.global_position)
		EnemyBasic.AiState.ATTACK:
			if move == SedentoScript.Move.POUNCE or move == SedentoScript.Move.SNIFF:
				animation_player.play(&"pounce")
				AudioManager.play(&"sedento_bote", _enemy.global_position)
			else:
				animation_player.play(&"attack2" if int(_enemy.get("bite_step")) == 1 else &"attack")
				AudioManager.play(attack_sound, _enemy.global_position)
		EnemyBasic.AiState.RECOVER:
			if bool(_enemy.get("is_holding")):
				animation_player.play(&"growl")
			elif bool(_enemy.get("is_licking")):
				animation_player.play(&"lick")
				AudioManager.play(&"sedento_lamber", _enemy.global_position)
			else:
				animation_player.play(&"recover")
		_:
			super._on_ai_state_changed(state)

func _on_healed(_amount: int) -> void:
	sprite.modulate = Color(1.8, 1.15, 0.45)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", AMBER_TINT, 0.35)
