extends Node
class_name CavernasBossMusic

## Trilha dos chefes das Cavernas (Lapidário, Cristal Vivo). Filho do chefe; só escuta os sinais dele:
## awakened → fase 1; phase_changed (se existir) → fase 2 no próximo compasso; died → some devagar e
## volta a música da área. Reaproveita as faixas do Guardião até as Cavernas terem as suas.
## (O BossMusic das Ruínas é preso ao BossGuardiao; este serve a qualquer EnemyBase com `awakened`.)

@export var phase1: StringName = &"guardiao_1"
## Vazio = o chefe não troca de música na fase 2 (mini-chefe).
@export var phase2: StringName = &"guardiao_2"
@export var bar_seconds: float = 6.0
@export var death_fade: float = 4.0
@export var silence_after_death: float = 6.0

var _bar_timer: Timer

func _ready() -> void:
	var boss := get_parent() as EnemyBase
	boss.connect(&"awakened", _on_awakened)
	if boss.has_signal(&"phase_changed"):
		boss.connect(&"phase_changed", _on_phase_changed)
	boss.died.connect(_on_died)
	_bar_timer = Timer.new()
	_bar_timer.one_shot = true
	_bar_timer.timeout.connect(func() -> void: AudioManager.play_music(phase2, 0.3))
	add_child(_bar_timer)

func _exit_tree() -> void:
	if AudioManager.music_id() in [phase1, phase2]:
		AudioManager.resume_area_music()

func _on_awakened() -> void:
	AudioManager.play_music(phase1, 1.0)

func _on_phase_changed() -> void:
	if phase2 == &"" or not _bar_timer.is_stopped():
		return
	var wait := bar_seconds - fmod(AudioManager.music_position(), bar_seconds)
	_bar_timer.start(maxf(wait, 0.05))

func _on_died() -> void:
	_bar_timer.stop()
	AudioManager.fade_to_area_music(death_fade, silence_after_death)
