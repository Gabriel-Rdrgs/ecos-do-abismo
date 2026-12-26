extends ValeSheetVisuals
class_name ValeSedentoVisuals

## Visual definitivo do Sedento (folha própria 6x6 `vale_sedento_sheet.png`, tiras ZS1–ZS6).

const SedentoScript := preload("res://scripts/enemy/vale_sedento.gd")
const BASE_TINT := Color.WHITE
const UNPARRYABLE_TINT := Color(1.55, 0.78, 0.35)

func _init() -> void:
	windup_sound = &"sedento_warn"
	attack_sound = &"sedento_mordida"

func setup(enemy: EnemyBasic) -> void:
	super.setup(enemy)
	sprite.modulate = BASE_TINT
	if enemy != null and enemy.has_signal("healed"):
		enemy.connect("healed", _on_healed)

func _animations() -> Dictionary:
	return {
		&"idle": [[0, 5], 1.6, true],
		&"walk": [[0, 1, 2, 3, 4, 5], 0.85, true],
		&"windup": [[6], 0.5],
		&"attack": [[7], 0.16],
		&"growl": [[8, 9], 0.25, true],
		&"windup2": [[10], 0.25],
		&"attack2": [[11], 0.16],
		&"pounce_warn": [[12, 13], 0.6],
		&"pounce": [[14], 0.45],
		&"recover": [[15, 5], 0.9],
		&"lick": [[18, 19, 20, 19], 0.7, true],
		&"hurt": [[24], 0.2],
		&"stun": [[25], 0.3],
		&"stun_loop": [[26, 27], 0.8, true],
		&"mercy_fall": [[25, 26, 27], 0.6],
		&"mercy_getup": [[26, 25, 5], 0.6],
		&"death": [[30, 31, 32, 33], 1.0],
	}

func _on_ai_state_changed(state: EnemyBasic.AiState) -> void:
	if _enemy == null:
		return
	sprite.modulate = BASE_TINT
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
	tw.tween_property(sprite, "modulate", BASE_TINT, 0.35)
