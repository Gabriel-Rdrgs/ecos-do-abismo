extends HBoxContainer
class_name ActionPrompt

## Fileira de ícones das ações (ex.: [J] no teclado, [RB] no controle), que se redesenha
## sozinha quando o jogador troca de aparelho (autoload InputDevice).
## No controle, move_left + move_right juntos viram um só analógico com setas ← →.
## Usada pelas placas de tutorial, pelos avisos de "E Descansar/Abrir/Ler" e pelas telas.

## Ações do InputMap, na ordem em que aparecem.
@export var actions: Array[StringName] = []
## Se preenchido, usado no lugar de `actions` quando o jogador está no controle
## (ex.: a tela de habilidade mostra J no teclado e A no controle).
@export var gamepad_actions: Array[StringName] = []
## Altura de cada ícone (no espaço do nó; as placas do mundo usam 52 dentro da escala 0,25).
@export var glyph_size: float = 52.0

var _showing_gamepad: bool = false

func _ready() -> void:
	add_theme_constant_override("separation", roundi(glyph_size * 0.12))
	alignment = BoxContainer.ALIGNMENT_CENTER
	InputDevice.device_changed.connect(_on_device_changed)
	rebuild(InputDevice.using_gamepad)

func _on_device_changed(using_gamepad: bool) -> void:
	rebuild(using_gamepad)

func rebuild(gamepad: bool) -> void:
	_showing_gamepad = gamepad
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	var list: Array[StringName] = gamepad_actions if gamepad and not gamepad_actions.is_empty() else actions
	var skip_next := false
	for i in list.size():
		if skip_next:
			skip_next = false
			continue
		var glyph := InputGlyph.for_action(list[i], gamepad, glyph_size)
		# ← e → no mesmo analógico: um ícone só, com seta dos dois lados.
		if gamepad and i + 1 < list.size() and glyph.kind == InputGlyph.Kind.STICK:
			var next := InputGlyph.describe(list[i + 1], true)
			if next.kind == InputGlyph.Kind.STICK and next.direction == -glyph.direction:
				glyph.both_ways = true
				skip_next = true
		add_child(glyph)
	reset_size()
	minimum_size_changed.emit()

## Para testes: o que está desenhado agora (rótulos e formas).
func describe_shown() -> Array[String]:
	var shown: Array[String] = []
	for child: Node in get_children():
		var glyph := child as InputGlyph
		shown.append("%s:%s%s" % [InputGlyph.Kind.keys()[glyph.kind], glyph.label, "<>" if glyph.both_ways else ""])
	return shown

## Ícone(s) + texto numa linha centralizada (ex.: [E] Fechar), para as telas de UI.
static func with_text(prompt_actions: Array[StringName], text: String, size: float, font_size: int,
		color: Color, pad_actions: Array[StringName] = []) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", roundi(size * 0.35))
	var prompt := ActionPrompt.new()
	prompt.actions = prompt_actions
	prompt.gamepad_actions = pad_actions
	prompt.glyph_size = size
	line.add_child(prompt)
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.add_child(label)
	return line
