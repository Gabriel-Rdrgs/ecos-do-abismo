extends VBoxContainer
class_name VolumePanel
## Painel de volume (menu de pausa > Som): um controle deslizante por canal do AudioSettings
## e o botão "Voltar". Teclado/controle: ↑/↓ escolhe a linha, ←/→ muda o volume.
## Mexer em "Efeitos" toca um golpe, para ouvir o novo volume. Salva ao voltar.

signal closed

const ROW_WIDTH := 420.0
const FOCUS_COLOR := Color(0.55, 0.95, 0.88) # teal, como o texto do botão selecionado
var _sliders: Array[HSlider] = []
var _back: Button

func _ready() -> void:
	add_theme_constant_override("separation", 14)
	for ch: StringName in AudioSettings.CHANNELS:
		add_child(_make_row(ch))
	_back = Button.new()
	_back.text = "Voltar"
	_back.custom_minimum_size = Vector2(300, 58)
	_back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(_back)
	MenuButtons.setup([_back])
	_back.pressed.connect(close)
	visible = false

func open() -> void:
	for i in _sliders.size():
		_sliders[i].set_value_no_signal(AudioSettings.get_volume(AudioSettings.CHANNELS[i]))
		_update_label(_sliders[i])
	visible = true
	_sliders[0].grab_focus()

func close() -> void:
	AudioSettings.save()
	visible = false
	closed.emit()

func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		close()

func _make_row(channel: StringName) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(ROW_WIDTH, 0)
	row.add_theme_constant_override("separation", 16)
	var name_label := Label.new()
	name_label.text = AudioSettings.LABELS[channel]
	name_label.custom_minimum_size = Vector2(110, 0)
	row.add_child(name_label)
	var slider := HSlider.new()
	slider.name = "Slider_%s" % channel
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.custom_minimum_size = Vector2(220, 28)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.focus_mode = Control.FOCUS_ALL
	slider.set_meta(&"channel", channel)
	row.add_child(slider)
	var value_label := Label.new()
	value_label.custom_minimum_size = Vector2(60, 0)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value_label)
	slider.set_meta(&"value_label", value_label)
	slider.value_changed.connect(_on_value_changed.bind(slider))
	slider.focus_entered.connect(AudioManager.play.bind(&"ui_move"))
	slider.focus_entered.connect(name_label.add_theme_color_override.bind("font_color", FOCUS_COLOR))
	slider.focus_exited.connect(name_label.remove_theme_color_override.bind("font_color"))
	slider.mouse_entered.connect(slider.grab_focus)
	_sliders.append(slider)
	return row

func _on_value_changed(value: float, slider: HSlider) -> void:
	var channel: StringName = slider.get_meta(&"channel")
	AudioSettings.set_volume(channel, value)
	_update_label(slider)
	if channel == &"efeitos" or channel == &"geral":
		AudioManager.play(&"hit_stone") # amostra do volume novo (no bus dos efeitos)
	else:
		AudioManager.play(&"ui_move")

func _update_label(slider: HSlider) -> void:
	(slider.get_meta(&"value_label") as Label).text = "%d%%" % roundi(slider.value * 100.0)
