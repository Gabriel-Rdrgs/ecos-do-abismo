extends EnemyBasicVisuals
class_name VilaPartidoVisuals

## Visual do Vagante Partido: o mesmo do Oco (as 9 primeiras linhas da folha vila_partido_sheet.png
## seguem a ordem da oco_sheet), mais três linhas dele:
##   9 = recuo (dash para trás), no sinal `backstepped`;
##  10 = aviso SEGURADO: depois de erguer a espada, os dois quadros do tremor em laço até o golpe;
##  11 = segundo corte: puxa a espada do chão (no aviso curto) e corta subindo (no golpe).

const BACKSTEP := &"backstep"
const HOLD := &"hold"
const CUT2_WINDUP := &"attack2_windup"
const CUT2 := &"attack2"
const BACKSTEP_FRAMES: Array[int] = [54, 55, 56]
const HOLD_FRAMES: Array[int] = [60, 61]
const CUT2_WINDUP_FRAMES: Array[int] = [66]
const CUT2_FRAMES: Array[int] = [67, 68]

var _partido: VilaPartido

func _init() -> void:
	windup_sound = &"partido_windup"
	attack_sound = &"partido_attack"


func setup(enemy: EnemyBasic) -> void:
	_partido = enemy as VilaPartido
	super.setup(enemy)
	if _partido != null:
		StunAnimation.add(animation_player, BACKSTEP, BACKSTEP_FRAMES, _partido.backstep_time + 0.12)
		StunAnimation.add(animation_player, HOLD, HOLD_FRAMES, 0.16, true)
		StunAnimation.add(animation_player, CUT2_WINDUP, CUT2_WINDUP_FRAMES, _partido.second_cut_delay)
		StunAnimation.add(animation_player, CUT2, CUT2_FRAMES, 0.2)
		_partido.backstepped.connect(_on_backstepped)


func _on_ai_state_changed(state: EnemyBasic.AiState) -> void:
	if _partido != null and _partido.in_second_cut:
		match state:
			EnemyBasic.AiState.WINDUP:
				animation_player.play(CUT2_WINDUP)
				return
			EnemyBasic.AiState.ATTACK:
				animation_player.play(CUT2)
				AudioManager.play(attack_sound, _enemy.global_position)
				return
	super._on_ai_state_changed(state)
	if state == EnemyBasic.AiState.WINDUP:
		animation_player.queue(HOLD) # ergueu a espada: segura tremendo até o golpe


func _on_backstepped() -> void:
	animation_player.play(BACKSTEP)


func _on_animation_finished(animation_name: StringName) -> void:
	super._on_animation_finished(animation_name)
	if animation_name == BACKSTEP and not _enemy.is_dead:
		_on_ai_state_changed(_enemy.ai_state)
