extends Control
class_name ExtrasScreen

## Tela "Extras" (botão do título): por enquanto, a Trilha sonora.
## À esquerda a lista de faixas (`SoundtrackData`); à direita a capa, o título, onde toca e o tempo.
## Escolher uma faixa toca do começo; apertar de novo a que toca pausa/continua.
## A faixa toca inteira, sem laço (as de área: introdução + uma volta do laço, com o fim sumindo),
## e ao acabar passa para a próxima.
## Esc / B (ui_cancel) ou o botão "Voltar" voltam ao título.

@export_file("*.tscn") var title_scene: String = "res://scenes/ui/title_screen.tscn"

const SCREEN := Vector2(1152, 648)
const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const BOLD_FONT: Font = preload("res://assets/fonts/AlegreyaSC-Bold.ttf")
const BACKGROUND: Texture2D = preload("res://assets/textures/ruinas_fundo_longe_01.png")
const GOLD := Color(0.78, 0.66, 0.40)
const TEXT_LIGHT := Color(0.90, 0.87, 0.78)
const TEXT_MUTED := Color(0.68, 0.65, 0.58)
const COVER_SIZE := 360.0
const FADE_TIME := 0.5
const MUSIC_DB := -6.0
const PLAYING_MARK := "♪  "
## As músicas de área são arquivos de laço (acabam no meio do som): nos últimos segundos o volume desce.
const END_FADE := 4.0

var _player: AudioStreamPlayer
var _track_buttons: Array[Button] = []
var _back_button: Button
var _cover: TextureRect
var _title: Label
var _where: Label
var _time: Label
var _progress: ProgressBar
var _fade: ColorRect
var _current: int = -1
var _leaving: bool = false
## Última posição vista tocando (com a faixa pausada, o tocador pode informar 0).
var _last_pos: float = 0.0

func _ready() -> void:
	theme = THEME
	_build_background()
	_build_layout()
	_player = AudioStreamPlayer.new()
	_player.bus = &"Music"
	_player.volume_db = MUSIC_DB
	_player.finished.connect(_on_track_finished)
	add_child(_player)
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.size = SCREEN
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)

	AudioManager.play_ambience(&"", 1.0) # cala o vento e a música do título
	var buttons: Array[Button] = _track_buttons.duplicate()
	buttons.append(_back_button)
	MenuButtons.setup(buttons)
	if _track_buttons.is_empty():
		_back_button.grab_focus()
	else:
		_show_track(0)
		_track_buttons[0].grab_focus()
	create_tween().tween_property(_fade, "color:a", 0.0, FADE_TIME)

func _process(_delta: float) -> void:
	if _current < 0 or _player.stream == null:
		return
	var length := _player.stream.get_length()
	if is_playing():
		_last_pos = _player.get_playback_position()
	var pos := _last_pos
	if not _leaving:
		_player.volume_db = MUSIC_DB + linear_to_db(clampf((length - pos) / END_FADE, 0.001, 1.0))
	_progress.max_value = maxf(length, 0.01)
	_progress.value = pos
	_time.text = "%s / %s" % [_clock(pos), _clock(length)]

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		leave()

## Toca a faixa `index` do começo; se já é a que toca, pausa ou continua.
func select_track(index: int) -> void:
	if index == _current and _player.stream != null:
		_player.stream_paused = not _player.stream_paused
		_refresh_marks()
		return
	var info := SoundtrackData.track(index)
	var stream := load(str(info["file"])) as AudioStream
	if stream == null:
		push_warning("[Extras] faixa não encontrada: %s" % info["file"])
		return
	stream = stream.duplicate() as AudioStream
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = false
	_show_track(index)
	_player.stream = stream
	_player.stream_paused = false
	_player.play()
	_refresh_marks()

func current_track() -> int:
	return _current

func is_playing() -> bool:
	return _player.playing and not _player.stream_paused

func leave() -> void:
	if _leaving:
		return
	_leaving = true
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, FADE_TIME)
	tween.parallel().tween_property(_player, "volume_db", -40.0, FADE_TIME)
	tween.tween_callback(_go_to_title)

func _go_to_title() -> void:
	get_tree().change_scene_to_file(title_scene)

func _on_track_finished() -> void:
	if SoundtrackData.count() == 0:
		return
	var next := (_current + 1) % SoundtrackData.count()
	_current = -1 # força recomeçar mesmo se for a mesma (lista de uma faixa só)
	select_track(next)

## Mostra capa, título e onde toca (sem tocar).
func _show_track(index: int) -> void:
	_current = index
	var info := SoundtrackData.track(index)
	_cover.texture = load(str(info["cover"])) as Texture2D
	_title.text = str(info["title"])
	_where.text = str(info["where"])
	_last_pos = 0.0
	_progress.value = 0.0
	_time.text = ""

func _refresh_marks() -> void:
	for i in _track_buttons.size():
		var title := str(SoundtrackData.track(i)["title"])
		var playing := i == _current and _player.playing and not _player.stream_paused
		_track_buttons[i].text = (PLAYING_MARK + title) if playing else title

func _clock(seconds: float) -> String:
	var s := int(seconds)
	return "%d:%02d" % [s / 60, s % 60]

# --- montagem ---------------------------------------------------------------

func _build_background() -> void:
	var bg := TextureRect.new()
	bg.texture = BACKGROUND
	bg.size = SCREEN
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.3, 0.32, 0.34)
	add_child(bg)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.035, 0.05, 0.6)
	shade.size = SCREEN
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

func _build_layout() -> void:
	var header := _label("EXTRAS  ·  TRILHA SONORA", 30, TEXT_LIGHT, true)
	header.position = Vector2(0, 34)
	header.size = Vector2(SCREEN.x, 40)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(header)
	var line := ColorRect.new()
	line.color = Color(GOLD, 0.45)
	line.position = Vector2(120, 82)
	line.size = Vector2(SCREEN.x - 240, 1)
	add_child(line)

	# Lista de faixas (esquerda)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# a lista é maior que a tela: rola sozinha até a música escolhida, sem passar por cima do Voltar
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(120, 104)
	scroll.size = Vector2(400, 440)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	add_child(scroll)
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	for i in SoundtrackData.count():
		var button := Button.new()
		button.text = str(SoundtrackData.track(i)["title"])
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(380, 44)
		button.add_theme_stylebox_override("normal", MenuButtons.compact_style(button, "normal"))
		button.pressed.connect(_on_track_pressed.bind(i))
		list.add_child(button)
		_track_buttons.append(button)

	_back_button = Button.new()
	_back_button.text = "Voltar"
	_back_button.position = Vector2(120, 560)
	_back_button.custom_minimum_size = Vector2(180, 48)
	_back_button.pressed.connect(leave)
	add_child(_back_button)

	# Capa e informações (direita)
	var frame := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.058, 0.075, 0.96)
	style.border_color = Color(GOLD, 0.6)
	style.set_border_width_all(2)
	frame.add_theme_stylebox_override("panel", style)
	frame.position = Vector2(620 - 4, 100 - 4)
	frame.size = Vector2(COVER_SIZE + 8, COVER_SIZE + 8)
	add_child(frame)
	_cover = TextureRect.new()
	_cover.position = Vector2(620, 100)
	_cover.size = Vector2(COVER_SIZE, COVER_SIZE)
	_cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(_cover)

	_title = _label("", 24, TEXT_LIGHT, true)
	_title.position = Vector2(600, 474)
	_title.size = Vector2(400, 32)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_title)
	_where = _label("", 15, TEXT_MUTED, false)
	_where.position = Vector2(600, 506)
	_where.size = Vector2(400, 22)
	_where.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_where)

	_progress = ProgressBar.new()
	_progress.show_percentage = false
	_progress.position = Vector2(620, 542)
	_progress.size = Vector2(COVER_SIZE, 6)
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.12, 0.13, 0.15, 0.9)
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = GOLD
	_progress.add_theme_stylebox_override("background", bg_style)
	_progress.add_theme_stylebox_override("fill", fill_style)
	add_child(_progress)
	_time = _label("", 14, TEXT_MUTED, false)
	_time.position = Vector2(620, 554)
	_time.size = Vector2(COVER_SIZE, 20)
	_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_time)

func _on_track_pressed(index: int) -> void:
	select_track(index)

func _label(text: String, font_size: int, color: Color, bold: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if bold:
		label.add_theme_font_override("font", BOLD_FONT)
	return label
