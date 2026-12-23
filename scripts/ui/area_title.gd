extends CanvasLayer
class_name AreaTitle

## Letreiro de área (estilo Souls): o nome da região aparece grande no alto da tela, entre dois
## filetes dourados, e some sozinho. Não pausa nem trava nada.
## Uso: AreaTitle.show_title(self, "Ruínas Cinzentas", "Leito de Cinzas")

const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const BOLD_FONT: Font = preload("res://assets/fonts/AlegreyaSC-Bold.ttf")
const GOLD := Color(0.78, 0.66, 0.4)
const TEXT := Color(0.9, 0.87, 0.78)
const SCREEN := Vector2(1152, 648)
const FADE_IN := 1.4
const HOLD := 2.6
const FADE_OUT := 1.6

var _box: Control

static func show_title(parent: Node, title: String, subtitle: String = "") -> AreaTitle:
	var t := AreaTitle.new()
	parent.add_child(t)
	t._build(title, subtitle)
	return t

func _build(title: String, subtitle: String) -> void:
	layer = 40
	_box = Control.new()
	_box.theme = THEME
	_box.size = SCREEN
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.modulate.a = 0.0
	add_child(_box)
	var name_label := _label(Lang.t(title).to_upper(), 40, TEXT, 120)
	name_label.add_theme_font_override("font", BOLD_FONT)
	name_label.add_theme_constant_override("outline_size", 8)
	if not subtitle.is_empty():
		_label(subtitle, 20, GOLD, 182)
	for y: float in [112.0, 176.0]:
		var line := ColorRect.new()
		line.color = Color(GOLD, 0.7)
		line.size = Vector2(360, 1)
		line.position = Vector2((SCREEN.x - 360.0) / 2.0, y)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_box.add_child(line)
	var tween := create_tween()
	tween.tween_property(_box, "modulate:a", 1.0, FADE_IN)
	tween.tween_interval(HOLD)
	tween.tween_property(_box, "modulate:a", 0.0, FADE_OUT)
	tween.tween_callback(queue_free)

func _label(text: String, font_size: int, color: Color, y: float) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, y)
	l.size = Vector2(SCREEN.x, 56)
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	l.add_theme_constant_override("outline_size", 5)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(l)
	return l
