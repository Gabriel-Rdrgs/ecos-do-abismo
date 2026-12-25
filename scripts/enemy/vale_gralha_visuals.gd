extends EnemyMothVisuals
class_name ValeGralhaVisuals

## Visual da Gralha de Cal (vale_gralha_sheet.png, 5 colunas): pousada, voo, mergulho, queda.

## A pintura do mergulho já aponta para baixo e para a direita: este é o ângulo dela.
const DIVE_ART_ANGLE := deg_to_rad(40.0)
## Morta ela descansa no corpo de colisão, mais curto que as pernas: a pintura sobe isto (px).
const DEAD_LIFT := 9.0

var _landed: bool = false

func setup(enemy: EnemyMoth) -> void:
	var table := {
		&"perch": [[0, 0, 0, 1, 1, 0, 0, 2], 4.0, true],
		&"hover": [[5, 6, 7, 8], 0.44, true],
		&"windup": [[10, 11], 0.4],
		&"dive": [[12, 13], 0.16, true],
		&"recover": [[8, 5, 6, 7], 0.5],
		&"hurt": [[15], 0.15],
		&"stun": [[15], 0.2],
		&"stun_loop": [[8, 6], 0.5, true],
		&"mercy_fall": [[15, 16], 0.5],
		&"mercy_getup": [[8, 5], 0.5],
		&"death": [[15, 16], 0.2],
		&"crumble": [[17, 18, 19], 0.5],
	}
	StunAnimation.replace_all(animation_player, table)
	super.setup(enemy)
	StunAnimation.replace_all(animation_player, table)
	(enemy as ValeGralha).perch_changed.connect(_on_perch_changed)
	_on_ai_state_changed(enemy.ai_state)
	animation_player.seek(randf() * 0.4) # o bando não se mexe junto

func _process(_delta: float) -> void:
	if _enemy != null and _enemy.is_dead and not _landed and _enemy.get_slide_collision_count() > 0: # voador: is_on_floor não vale
		_landed = true
		sprite.position.y -= DEAD_LIFT
		animation_player.play(&"crumble")
		var tween := create_tween()
		tween.tween_interval(0.8)
		tween.tween_property(sprite, "modulate:a", 0.0, 0.5)

func _on_perch_changed() -> void:
	if not _enemy.is_dead and _enemy.ai_state == EnemyMoth.AiState.HOVER:
		_on_ai_state_changed(EnemyMoth.AiState.HOVER)

func _on_ai_state_changed(state: EnemyMoth.AiState) -> void:
	var perched := state == EnemyMoth.AiState.HOVER and (_enemy as ValeGralha).perched
	animation_player.play(&"perch" if perched else ANIMATION_BY_STATE[state])
	sprite.rotation = 0.0
	match state:
		EnemyMoth.AiState.WINDUP:
			AudioManager.play(&"gralha_mergulho_warn", _enemy.global_position)
		EnemyMoth.AiState.DIVE:
			AudioManager.play(&"gralha_mergulho", _enemy.global_position)
			var dir := _enemy.dive_direction
			sprite.rotation = Vector2(dir.x * _enemy.facing_direction, dir.y).angle() - DIVE_ART_ANGLE
