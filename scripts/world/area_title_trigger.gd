extends Area2D
class_name AreaTitleTrigger

## A primeira chegada a uma área (cena de sala, `proposta_cutscenes.md`, parte 3). Na primeira vez que o player passa por
## aqui: a música e a HUD somem, ouve-se só o lugar e a câmera se abre devagar para a paisagem; depois vêm o letreiro
## (AreaTitle) e a música da área, e a câmera volta. O player continua solto: atacar, esquivar ou levar dano encerra a cena.
## Depois vira "coletado" (vai no próximo save): ao voltar, não aparece de novo. Area2D Mask 1.
## Sem `view_zoom`/`view_shift` (os padrões), só mostra o letreiro.

signal arrival_finished

const OPEN_TIME := 3.0
## Quanto a câmera fica aberta com o letreiro na tela.
const HOLD_TIME := 3.2
const CLOSE_TIME := 2.4
const CUT_TIME := 0.5
const MUSIC_FADE := 3.0
## O que não encerra a cena: andar, pular e cair.
const CALM_STATES: Array[Player.State] = [Player.State.IDLE, Player.State.RUN, Player.State.JUMP, Player.State.FALL]

@export var title: String = ""
@export var subtitle: String = ""
@export_group("Chegada")
## Zoom da paisagem (× o normal; menor que 1 = mais aberto). A câmera nunca abre além dos limites da sala.
@export_range(0.5, 1.0, 0.01) var view_zoom: float = 1.0
## Para onde a câmera se inclina (px; negativo em y = para cima).
@export var view_shift: Vector2 = Vector2.ZERO
## O som do lugar (id do AudioManager), ouvido no silêncio.
@export var sound: StringName = &""
@export var sound_volume: float = 0.0
## Uma das falas sussurradas da área (Cavernas: os cristais repetem vozes).
@export var whisper: bool = false

var _shown: bool = false
var _opening: bool = false
var _open: bool = false
var _hushed: bool = false
var _player: Player
var _hp: int = 0
var _timer: Timer
var _hud_tween: Tween

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	body_entered.connect(_on_body_entered)
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer_timeout)
	add_child(_timer)

func _on_body_entered(body: Node2D) -> void:
	if _shown or _opening or not body is Player:
		return
	var camera := _camera()
	if camera == null or (is_equal_approx(view_zoom, 1.0) and view_shift == Vector2.ZERO):
		_show_title()
		return
	_player = body as Player
	_opening = true
	_open = true
	_hushed = true
	AudioManager.play_music(&"", 0.8)
	if sound != &"":
		AudioManager.play(sound, Vector2.INF, sound_volume)
	if whisper:
		AudioManager.whispers().whisper()
	camera.open_view(view_zoom, view_shift, OPEN_TIME)
	_fade_hud(0.0, 1.0)
	_hp = _player.current_hp
	_player.hp_changed.connect(_on_hp_changed)
	_player.state_changed.connect(_on_player_state_changed)
	_timer.start(OPEN_TIME)

func _on_timer_timeout() -> void:
	if _opening:
		_show_title()
		_timer.start(HOLD_TIME)
	else:
		_close(CLOSE_TIME)

func _show_title() -> void:
	_opening = false
	_shown = true
	_resume_music()
	AreaTitle.show_title(get_parent(), title, subtitle)
	GameManager.mark_collected(self)

func _on_hp_changed(current: int, _maximum: int) -> void:
	if current < _hp:
		_cut()
	_hp = current

func _on_player_state_changed(_previous: Player.State, current: Player.State) -> void:
	if not current in CALM_STATES:
		_cut()

## O jogador quer jogar: a câmera volta logo (o letreiro aparece do mesmo jeito).
func _cut() -> void:
	if not _open:
		return
	_timer.stop()
	if _opening:
		_show_title()
	_close(CUT_TIME)

func _close(seconds: float) -> void:
	if not _open:
		return
	_open = false
	_player.hp_changed.disconnect(_on_hp_changed)
	_player.state_changed.disconnect(_on_player_state_changed)
	var camera := _camera()
	if camera != null:
		camera.close_view(seconds)
	_fade_hud(1.0, seconds)
	arrival_finished.emit()

## Saiu da sala antes do letreiro: a música da área volta na próxima (e a chegada se repete quando ele voltar).
func _exit_tree() -> void:
	_resume_music()

func _resume_music() -> void:
	if _hushed:
		_hushed = false
		AudioManager.resume_area_music(MUSIC_FADE)

func _fade_hud(alpha: float, seconds: float) -> void:
	var hud := get_node_or_null(^"../HUD/Root") as CanvasItem
	if hud == null:
		return
	if _hud_tween != null:
		_hud_tween.kill()
	_hud_tween = hud.create_tween()
	_hud_tween.tween_property(hud, "modulate:a", alpha, seconds)

func _camera() -> GameCamera:
	return get_viewport().get_camera_2d() as GameCamera

func has_shown() -> bool:
	return _shown
