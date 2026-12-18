extends EnemyBasicVisuals
class_name VilaPartidoVisuals

## Visual do Vagante Partido: o mesmo do Oco (as linhas da folha vila_partido_sheet.png seguem a
## ordem da oco_sheet), mais a linha 9, o recuo (dash para trás), tocada no sinal `backstepped`.
## O aviso segurado não tem quadros próprios: para no último quadro do aviso e o EnemyBase treme.

const BACKSTEP := &"backstep"
const BACKSTEP_FRAMES: Array[int] = [54, 55, 56]


func setup(enemy: EnemyBasic) -> void:
	super.setup(enemy)
	var partido := enemy as VilaPartido
	if partido != null:
		StunAnimation.add(animation_player, BACKSTEP, BACKSTEP_FRAMES, partido.backstep_time + 0.12)
		partido.backstepped.connect(_on_backstepped)


func _on_backstepped() -> void:
	animation_player.play(BACKSTEP)


func _on_animation_finished(animation_name: StringName) -> void:
	super._on_animation_finished(animation_name)
	if animation_name == BACKSTEP and not _enemy.is_dead:
		_on_ai_state_changed(_enemy.ai_state)
