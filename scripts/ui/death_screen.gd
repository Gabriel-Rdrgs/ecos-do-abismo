extends CanvasLayer
class_name DeathScreen

## Tela de morte (estilo Souls): aparece quando o Eco-Vagante cai.
## Filha do GameManager (autoload), sobrevive à transição até o renascimento na Âncora.

const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const BOLD_FONT: Font = preload("res://assets/fonts/AlegreyaSC-Bold.ttf")
const CRIMSON := Color(0.84, 0.22, 0.20)
const GOLD := Color(0.76, 0.62, 0.38)
const SUB_TEXT := Color(0.84, 0.80, 0.72)

var _root: Control
var _vignette: ColorRect
var _band: ColorRect
var _line_top: ColorRect
var _line_bot: ColorRect
var _title: Label
var _subtitle: Label
var _tween: Tween

func _ready() -> void:
	layer = 65
	_build()
	clear()

func _build() -> void:
	_root = Control.new()
	_root.theme = THEME
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_vignette = ColorRect.new()
	_vignette.color = Color(0.03, 0.008, 0.014, 0.72)
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_vignette)

	_band = ColorRect.new()
	_band.color = Color(0.01, 0.005, 0.008, 0.84)
	_band.anchor_left = 0.0
	_band.anchor_right = 1.0
	_band.anchor_top = 0.5
	_band.anchor_bottom = 0.5
	_band.offset_top = -72.0
	_band.offset_bottom = 72.0
	_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_band)

	_line_top = _make_line(-72.0)
	_line_bot = _make_line(71.0)

	_title = Label.new()
	_title.text = "ECO EXTINTO"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.anchor_left = 0.0
	_title.anchor_right = 1.0
	_title.anchor_top = 0.5
	_title.anchor_bottom = 0.5
	_title.offset_top = -54.0
	_title.offset_bottom = 14.0
	_title.add_theme_font_override("font", BOLD_FONT)
	_title.add_theme_font_size_override("font_size", 54)
	_title.add_theme_color_override("font_color", CRIMSON)
	_title.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	_title.add_theme_constant_override("outline_size", 8)
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_title)

	_subtitle = Label.new()
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_subtitle.anchor_left = 0.0
	_subtitle.anchor_right = 1.0
	_subtitle.anchor_top = 0.5
	_subtitle.anchor_bottom = 0.5
	_subtitle.offset_top = 18.0
	_subtitle.offset_bottom = 52.0
	_subtitle.add_theme_font_size_override("font_size", 19)
	_subtitle.add_theme_color_override("font_color", SUB_TEXT)
	_subtitle.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.8))
	_subtitle.add_theme_constant_override("outline_size", 4)
	_subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_subtitle)

func _make_line(y_offset: float) -> ColorRect:
	var line := ColorRect.new()
	line.color = Color(GOLD, 0.65)
	line.anchor_left = 0.5
	line.anchor_right = 0.5
	line.anchor_top = 0.5
	line.anchor_bottom = 0.5
	line.offset_left = -240.0
	line.offset_right = 240.0
	line.offset_top = y_offset
	line.offset_bottom = y_offset + 1.5
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(line)
	return line

func show_death(subtitle_text: String = "As cinzas chamam de volta à Âncora.") -> void:
	if _tween != null:
		_tween.kill()
	_subtitle.text = subtitle_text
	_root.visible = true
	_root.modulate.a = 0.0
	_title.pivot_offset = Vector2(_root.size.x * 0.5, 34.0)
	_title.scale = Vector2(0.94, 0.94)
	_line_top.offset_left = -40.0
	_line_top.offset_right = 40.0
	_line_bot.offset_left = -40.0
	_line_bot.offset_right = 40.0

	_tween = create_tween()
	_tween.tween_property(_root, "modulate:a", 1.0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_title, "scale", Vector2(1.03, 1.03), 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_line_top, "offset_left", -260.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_line_top, "offset_right", 260.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_line_bot, "offset_left", -260.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_line_bot, "offset_right", 260.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func hide_death(duration: float = 0.45) -> void:
	if not _root.visible:
		return
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_root, "modulate:a", 0.0, duration)
	_tween.tween_callback(func() -> void: _root.visible = false)

func clear() -> void:
	if _tween != null:
		_tween.kill()
	if _root != null:
		_root.modulate.a = 0.0
		_root.visible = false
