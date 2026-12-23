extends Node
class_name BossMusic
## Trilha do chefe. Filho do chefe na cena; só escuta os sinais dele e pede a música ao AudioManager.
## - Acordou: fase 1 (M14 "Oath of the Stone Guard": a introdução grave, depois a parte que cresce em laço).
## - Começou a troca de fase: no tempo forte do próximo compasso entra a fase 2 (a parte cheia),
##   para ela cair "no tempo" e não no meio de uma batida.
## - Morreu: a música se corta e, depois do silêncio da cena da estátua, volta a música da área.
## - Se a cena sai (o player morreu e renasce na Âncora de outra sala) com a luta ainda tocando,
##   a música da área volta.

@export var phase1: StringName = &"guardiao_1"
@export var phase2: StringName = &"guardiao_2"
## Duração de um compasso da música (105 BPM, 4 tempos = 2,2857 s).
@export var bar_seconds: float = 2.2857
## Onde cai o primeiro tempo forte no arquivo da fase 1 (s): a fase 2 entra num tempo forte.
@export var bar_offset: float = 0.621
## Fade de entrada da fase 2: curto, porque ela começa numa pancada.
@export var phase2_fade: float = 0.08
@export var death_fade: float = 0.6
## Silêncio depois da morte do chefe antes de a música da área voltar.
@export var silence_after_death: float = 11.0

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
	var wait := bar_seconds - fposmod(AudioManager.music_position() - bar_offset, bar_seconds)
	_bar_timer.start(maxf(wait, 0.05))

func _start_phase2() -> void:
	AudioManager.play_music(phase2, phase2_fade)

func _on_died() -> void:
	_bar_timer.stop()
	AudioManager.fade_to_area_music(death_fade, silence_after_death)
