extends Area2D
class_name ListeningSpot

## Escuta (docs/01_game_design/proposta_escuta.md, aprovada pelo dev em 23/12): quem fica PARADO aqui por `still_time`
## segundos ouve um pedaço de conversa que ficou no lugar. Sem botão, sem aviso; a pista é a poeira lenta e teal.
## - Andou, atacou ou apanhou (o player saiu de IDLE): a conversa some e a música volta. Pode parar e ouvir de novo.
## - Com um inimigo vivo a menos de `calm_radius`, não se ouve nada.
## - `needs_flag`: só existe depois dessa marca da história (ex.: a mesa de corte, depois do Lapidário).
## As falas são as linhas de um DialogData (data/dialog/escuta_*.tres), alternando quem fala: uma à esquerda, outra à direita.
## Origem no chão. Monta os filhos sozinho. Layer 0 / Mask 1. Não vai no save.

signal heard

@export var dialog: DialogData
@export var whisper: AudioStream
@export var needs_flag: String = ""
## Com esta marca, a Escuta passa a usar `after_dialog` (ex.: a fonte depois da água entregue).
@export var after_flag: String = ""
@export var after_dialog: DialogData
## Marca opcional da história gravada quando o player ouve a Escuta até o fim (investigação por pistas).
@export var mark_flag: String = ""
## Distância (px) para cada lado em que se ouve.
@export var radius: float = 96.0
@export var still_time: float = 2.0
@export var calm_radius: float = 260.0
## Altura das falas acima do chão (px).
@export var caption_height: float = 118.0

## O ar que para: toca quando a música abaixa; a conversa entra logo depois.
const SILENCE: AudioStream = preload("res://assets/audio/sfx/ia_escuta_silencio.wav")
const VOICE_DB := -6.0
const SILENCE_DB := -6.0
const VOICE_DELAY := 0.8

const COLOR_WORDS := Color(0.8, 0.96, 0.93)
const FADE_IN := 0.6
const FADE_OUT := 0.7
## Quanto cada fala espera a próxima: um tempo fixo e mais um pouco por letra.
const LINE_TIME := 1.3
const LETTER_TIME := 0.035
const LAST_HOLD := 2.6
const LINE_GAP := 19.0
const SIDE_SHIFT := 34.0
const EDGE := 10.0
const MOTES := 14
const MOTES_ALPHA := 0.75

var is_playing: bool = false
var labels: Array[Label] = []

var _player: Player
var _still: Timer
var _voice: AudioStreamPlayer2D
var _hush_sound: AudioStreamPlayer2D
var _motes: CPUParticles2D
var _motes_tween: Tween
var _tween: Tween
var _hushing: bool = false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(radius * 2.0, 64.0)
	shape.shape = box
	shape.position = Vector2(0, -32)
	add_child(shape)
	_still = Timer.new()
	_still.one_shot = true
	_still.wait_time = still_time
	_still.timeout.connect(_on_still)
	add_child(_still)
	_voice = _build_sound(whisper, VOICE_DB)
	_hush_sound = _build_sound(SILENCE, SILENCE_DB)
	_build_motes()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _build_sound(stream: AudioStream, volume: float) -> AudioStreamPlayer2D:
	var sound := AudioStreamPlayer2D.new()
	sound.bus = &"Ecos"
	sound.stream = stream
	sound.volume_db = volume
	sound.max_distance = 900.0
	sound.position = Vector2(0, -40)
	add_child(sound)
	return sound

func _exit_tree() -> void:
	_set_hush(false) # saiu da sala no meio da conversa

func _on_body_entered(body: Node2D) -> void:
	if not body is Player or not _exists():
		return
	_player = body as Player
	_player.state_changed.connect(_on_player_state)
	_show_motes(true)
	if _player.state == Player.State.IDLE:
		_still.start()

func _on_body_exited(body: Node2D) -> void:
	if body != _player:
		return
	_player.state_changed.disconnect(_on_player_state)
	_player = null
	_show_motes(false)
	_stop()

func _on_player_state(_previous: Player.State, current: Player.State) -> void:
	if current == Player.State.IDLE:
		_still.start()
	else:
		_stop()

func _spoken() -> DialogData:
	if after_flag != "" and after_dialog != null and GameManager.has_flag(after_flag):
		return after_dialog
	return dialog

func _exists() -> bool:
	return _spoken() != null and (needs_flag == "" or GameManager.has_flag(needs_flag))

func _on_still() -> void:
	if is_playing or _player == null:
		return
	if _enemy_near():
		_still.start() # espera a calma: se o inimigo for embora, ouve-se sem precisar andar
		return
	_play()

func _enemy_near() -> bool:
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		var enemy := node as EnemyBase
		if enemy != null and not enemy.is_dead and enemy.global_position.distance_to(global_position) < calm_radius:
			return true
	return false

func _play() -> void:
	is_playing = true
	_set_hush(true)
	if _tween != null:
		_tween.kill() # a conversa anterior ainda sumindo
	_silence()
	_hush_sound.play()
	_tween = create_tween()
	_tween.tween_interval(VOICE_DELAY)
	_tween.tween_callback(_voice.play)
	var spoken := _spoken()
	for i in spoken.lines.size():
		var label := _build_label(i)
		_tween.tween_property(label, "modulate:a", 1.0, FADE_IN)
		if i < spoken.lines.size() - 1:
			_tween.tween_interval(LINE_TIME + LETTER_TIME * spoken.lines[i].length())
	_tween.tween_callback(_on_heard)
	_tween.tween_interval(LAST_HOLD)
	_tween.tween_callback(_stop)

func _on_heard() -> void:
	if mark_flag != "" and not GameManager.has_flag(mark_flag):
		GameManager.set_flag(mark_flag)
		GameManager.save_progress()
	heard.emit()

## Acabou ou foi interrompida: as falas somem e a música volta.
func _stop() -> void:
	_still.stop()
	if not is_playing:
		return
	is_playing = false
	_set_hush(false)
	_tween.kill()
	_tween = create_tween().set_parallel()
	for label in labels:
		_tween.tween_property(label, "modulate:a", 0.0, FADE_OUT)
	_tween.tween_property(_voice, "volume_db", -40.0, FADE_OUT)
	_tween.tween_property(_hush_sound, "volume_db", -40.0, FADE_OUT)
	_tween.chain().tween_callback(_silence)

func _silence() -> void:
	_voice.stop()
	_voice.volume_db = VOICE_DB
	_hush_sound.stop()
	_hush_sound.volume_db = SILENCE_DB
	_clear_labels()

func _clear_labels() -> void:
	for label in labels:
		label.queue_free()
	labels.clear()

func _set_hush(on: bool) -> void:
	if on == _hushing:
		return
	_hushing = on
	AudioManager.hush_music(on, 1.2 if on else 2.2)

## Uma fala. Montada 4x maior e reduzida (como a WorldPrompt), para o texto ficar nítido com o zoom da câmera.
func _build_label(index: int) -> Label:
	var label := Label.new()
	label.theme = load("res://assets/ui/tema_padrao.tres") as Theme
	label.text = _spoken().lines[index]
	label.add_theme_font_size_override("font_size", 66)
	label.add_theme_color_override("font_color", COLOR_WORDS)
	label.add_theme_color_override("font_outline_color", Color(0.02, 0.06, 0.07, 0.9))
	label.add_theme_constant_override("outline_size", 14)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size = Vector2(1800, 88)
	label.scale = Vector2(0.25, 0.25)
	var side := -SIDE_SHIFT if index % 2 == 0 else SIDE_SHIFT
	label.position = Vector2(side - 225.0, -caption_height + LINE_GAP * index)
	label.z_index = 40 # na frente das paredes: a fala pode passar por cima delas
	label.modulate.a = 0.0
	add_child(label)
	label.position.x += _shift_into_room(global_position.x + side, label.get_minimum_size().x * label.scale.x)
	labels.append(label)
	return label

## Quanto andar para a fala de largura `width`, centrada em `center`, não passar da borda da sala.
func _shift_into_room(center: float, width: float) -> float:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return 0.0
	var half := width / 2.0 + EDGE
	return clampf(center, camera.limit_left + half, maxf(camera.limit_right - half, camera.limit_left + half)) - center

## A pista: poeira mais lenta que a do ar da sala, levemente teal, só com o player por perto.
func _build_motes() -> void:
	_motes = CPUParticles2D.new()
	_motes.texture = preload("res://assets/vfx/vfx_nevoa_rastro.png")
	_motes.amount = MOTES
	_motes.lifetime = 7.0
	_motes.preprocess = 7.0
	_motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_motes.emission_rect_extents = Vector2(radius * 0.8, 40.0)
	_motes.position = Vector2(0, -48)
	_motes.direction = Vector2.UP
	_motes.spread = 60.0
	_motes.gravity = Vector2.ZERO
	_motes.initial_velocity_min = 1.0
	_motes.initial_velocity_max = 3.0
	_motes.angle_max = 360.0
	_motes.scale_amount_min = 0.025
	_motes.scale_amount_max = 0.06
	_motes.color = Color(0.55, 0.92, 0.88)
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	ramp.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	_motes.color_ramp = ramp
	_motes.modulate.a = 0.0
	_motes.z_index = 5
	_motes.emitting = false
	add_child(_motes)

func _show_motes(on: bool) -> void:
	if _motes_tween != null:
		_motes_tween.kill()
	_motes_tween = create_tween()
	if on:
		_motes.emitting = true
	_motes_tween.tween_property(_motes, "modulate:a", MOTES_ALPHA if on else 0.0, 1.2)
	if not on:
		_motes_tween.tween_callback(_motes.set_emitting.bind(false))
