extends Node
class_name BossMusic
## Trilha do chefe. Filho do chefe na cena; só escuta os sinais dele e pede a música ao AudioManager.
## - Acordou: fase 1 (o pulso de percussão e o zumbido, sem a orquestra).
## - Começou a troca de fase: no início do próximo compasso entra a fase 2 (a parte orquestral),
##   para a orquestra cair "no tempo" e não no meio de uma batida.
## - Morreu: a música some devagar e, depois de um silêncio, volta a música da área.
## - Se a cena sai (o player morreu e renasce na Âncora de outra sala) com a luta ainda tocando,
##   a música da área volta.

@export var phase1: StringName = &"guardiao_1"
@export var phase2: StringName = &"guardiao_2"
## Duração de um compasso da música (80 BPM, 8 tempos = 6 s).
@export var bar_seconds: float = 6.0
@export var death_fade: float = 4.0
## Silêncio depois da morte do chefe antes de a música da área voltar.
@export var silence_after_death: float = 6.0

var _phase2_requested := false
var _bar_timer: Timer

func _ready() -> void:
	var boss := get_parent() as BossGuardiao
	boss.awakened.connect(_on_awakened)
	boss.state_changed.connect(_on_state_changed)
	boss.died.connect(_on_died)
	_bar_timer = Timer.new()
	_bar_timer.one_shot = true
	_bar_timer.timeout.connect(_start_phase2)
	add_child(_bar_timer)

func _exit_tree() -> void:
	if AudioManager.music_id() in [phase1, phase2]:
		AudioManager.resume_area_music()

func _on_awakened() -> void:
	AudioManager.play_music(phase1, 1.0)

func _on_state_changed(state: BossGuardiao.State) -> void:
	if state != BossGuardiao.State.PHASE_DOWN or _phase2_requested:
		return
	_phase2_requested = true
	var wait := bar_seconds - fmod(AudioManager.music_position(), bar_seconds)
	_bar_timer.start(maxf(wait, 0.05))

func _start_phase2() -> void:
	AudioManager.play_music(phase2, 0.3)

func _on_died() -> void:
	_bar_timer.stop()
	AudioManager.fade_to_area_music(death_fade, silence_after_death)
