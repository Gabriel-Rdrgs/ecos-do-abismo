extends CanvasLayer
class_name LastEchoWords

## A frase de um Último Eco, embaixo na tela, por alguns segundos, sem pausar. Também fica no inventário (Objetos).
## Uso: LastEchoWords.show_for(player, echo_id). Troca de sala leva a frase embora com o player.

const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const FADE: float = 0.7
const HOLD: float = 5.0
const COLOR_WORDS := Color(0.86, 0.98, 0.95)
const COLOR_WHO := Color(0.5, 0.85, 0.8)

var delay: float = 0.0 # espera antes de aparecer (s)
var words: Label
var who: Label

static func show_for(player: Player, echo_id: String) -> LastEchoWords:
	return show_text(player, LastEchoes.words(echo_id), LastEchoes.who(echo_id))

## A mesma tela para outra voz (Três Batidas, Quem Eles Foram). Uma frase por vez: a nova tira a anterior.
static func show_text(player: Player, text: String, speaker: String, wait: float = 0.0) -> LastEchoWords:
	var old := player.get_node_or_null("LastEchoWords")
	if old != null:
		player.remove_child(old)
		old.queue_free()
	var screen := LastEchoWords.new()
	screen.name = "LastEchoWords"
	screen.delay = wait
	screen._build(text, speaker)
	player.add_child(screen)
	return screen

func _build(text: String, speaker: String) -> void:
	layer = 5
	words = _line("\"%s\"" % Lang.t(text), 30, COLOR_WORDS, -150.0)
	# frase longa quebra em duas linhas e cresce para cima, sem encostar nas bordas
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	words.offset_left = 90.0
	words.offset_right = -90.0
	words.offset_top = -200.0
	who = _line("— " + Lang.t(speaker), 22, COLOR_WHO, -106.0)

func _line(text: String, size: int, color: Color, top: float) -> Label:
	var label := Label.new()
	label.theme = THEME
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.05, 0.9))
	label.add_theme_constant_override("outline_size", 8)
	label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	label.offset_top = top
	label.offset_bottom = top + 40.0
	label.modulate.a = 0.0
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label

func _ready() -> void:
	var tween := create_tween()
	if delay > 0.0:
		tween.tween_interval(delay)
	tween.tween_property(words, "modulate:a", 1.0, FADE)
	tween.tween_property(who, "modulate:a", 1.0, FADE)
	tween.tween_interval(HOLD)
	tween.tween_property(words, "modulate:a", 0.0, FADE)
	tween.parallel().tween_property(who, "modulate:a", 0.0, FADE)
	tween.tween_callback(queue_free)
