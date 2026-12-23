extends Control
class_name InputGlyph

## Um ícone de entrada: tecla do teclado ou botão do controle, no estilo das teclas de pedra
## (pedra cinza, aro dourado gasto, letra teal). Desenhado em código, então fica nítido em
## qualquer tamanho. Tecla com arte própria (assets/ui/teclas/pequenas/tecla_*.png) usa a arte.
##
## Normalmente não é criado à mão: ActionPrompt cria um por ação e troca quando o
## jogador alterna entre teclado e controle (autoload InputDevice).
##
## `describe(ação, controle?)` lê o InputMap e diz o que desenhar; os testes usam isso para
## conferir que cada ação mostra o botão certo.

enum Kind { TEXTURE, KEY, FACE, SHOULDER, TRIGGER, STICK, DPAD, MENU }

const KEY_TEXTURES := "res://assets/ui/teclas/pequenas/tecla_%s.png"

const OUTLINE := Color(0.07, 0.08, 0.09, 1)
const STONE := Color(0.37, 0.41, 0.42, 1)
const STONE_DARK := Color(0.24, 0.27, 0.28, 1)
const RIM := Color(0.72, 0.6, 0.33, 1)
const LETTER := Color(0.64, 0.94, 0.87, 1)

## Botões do controle (índices do Godot, layout Xbox): o que escrever e qual forma usar.
const PAD_BUTTONS := {
	JOY_BUTTON_A: ["A", Kind.FACE], JOY_BUTTON_B: ["B", Kind.FACE],
	JOY_BUTTON_X: ["X", Kind.FACE], JOY_BUTTON_Y: ["Y", Kind.FACE],
	JOY_BUTTON_LEFT_SHOULDER: ["LB", Kind.SHOULDER], JOY_BUTTON_RIGHT_SHOULDER: ["RB", Kind.SHOULDER],
	JOY_BUTTON_BACK: ["Select", Kind.MENU], JOY_BUTTON_START: ["Start", Kind.MENU],
	JOY_BUTTON_LEFT_STICK: ["L3", Kind.FACE], JOY_BUTTON_RIGHT_STICK: ["R3", Kind.FACE],
}
const PAD_DPAD := {
	JOY_BUTTON_DPAD_UP: Vector2.UP, JOY_BUTTON_DPAD_DOWN: Vector2.DOWN,
	JOY_BUTTON_DPAD_LEFT: Vector2.LEFT, JOY_BUTTON_DPAD_RIGHT: Vector2.RIGHT,
}
## Nomes de teclas em português (o resto usa o nome do Godot: "J", "Shift", "Tab"...).
const KEY_NAMES := {"Space": "Espaço", "Escape": "Esc", "Enter": "Enter"}

var kind: Kind = Kind.KEY
var label: String = ""
var texture: Texture2D
## Direção da seta (analógico / direcional). `both_ways`: seta dos dois lados (ex.: ← →).
var direction: Vector2 = Vector2.ZERO
var both_ways: bool = false
var glyph_size: float = 52.0

## Monta o ícone de uma ação para o teclado ou o controle.
static func for_action(action: StringName, gamepad: bool, size: float) -> InputGlyph:
	var glyph := InputGlyph.new()
	glyph.glyph_size = size
	glyph.apply(describe(action, gamepad))
	return glyph

## O que desenhar para a ação: {kind, label, texture, direction}. Ação sem entrada nesse
## aparelho volta como KEY com label "?" (aparece na tela, fácil de notar).
static func describe(action: StringName, gamepad: bool) -> Dictionary:
	var info := {"kind": Kind.KEY, "label": "?", "texture": null, "direction": Vector2.ZERO}
	if not InputMap.has_action(action):
		return info
	for event: InputEvent in InputMap.action_get_events(action):
		if gamepad and event is InputEventJoypadButton:
			var button: int = (event as InputEventJoypadButton).button_index
			if PAD_DPAD.has(button):
				info.kind = Kind.DPAD
				info.label = ""
				info.direction = PAD_DPAD[button]
			elif PAD_BUTTONS.has(button):
				info.label = PAD_BUTTONS[button][0]
				info.kind = PAD_BUTTONS[button][1]
			else:
				info.label = str(button)
				info.kind = Kind.FACE
			return info
		if gamepad and event is InputEventJoypadMotion:
			var motion := event as InputEventJoypadMotion
			if motion.axis == JOY_AXIS_TRIGGER_LEFT or motion.axis == JOY_AXIS_TRIGGER_RIGHT:
				info.kind = Kind.TRIGGER
				info.label = "LT" if motion.axis == JOY_AXIS_TRIGGER_LEFT else "RT"
			else:
				info.kind = Kind.STICK
				info.label = "L" if motion.axis <= JOY_AXIS_LEFT_Y else "R"
				var sign_value := signf(motion.axis_value)
				var horizontal := motion.axis == JOY_AXIS_LEFT_X or motion.axis == JOY_AXIS_RIGHT_X
				info.direction = Vector2(sign_value, 0) if horizontal else Vector2(0, sign_value)
			return info
		if not gamepad and event is InputEventKey:
			var key := event as InputEventKey
			var code: Key = key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode
			var name := OS.get_keycode_string(code)
			var path := KEY_TEXTURES % name.to_lower()
			if ResourceLoader.exists(path):
				info.kind = Kind.TEXTURE
				info.texture = load(path)
			info.label = Lang.t(KEY_NAMES.get(name, name))
			return info
	return info

func apply(info: Dictionary) -> void:
	kind = info.kind
	label = info.label
	texture = info.texture
	direction = info.direction
	custom_minimum_size = Vector2(_width(), glyph_size)
	queue_redraw()

func _width() -> float:
	var s := glyph_size
	match kind:
		Kind.TEXTURE:
			return s * texture.get_width() / float(texture.get_height())
		Kind.KEY:
			return maxf(s, _text_width(label, _font_size()) + s * 0.5)
		Kind.SHOULDER:
			return s * 1.45
		Kind.TRIGGER:
			return s * 1.1
		Kind.MENU:
			return _text_width(label, _font_size(0.42)) + s * 0.6
	return s

func _font_size(ratio: float = 0.62) -> int:
	var ratio_for_kind := ratio
	if label.length() >= 2 and ratio == 0.62:
		ratio_for_kind = 0.5
	return maxi(8, roundi(glyph_size * ratio_for_kind))

func _font() -> Font:
	return get_theme_font("font", "Label")

func _text_width(text: String, font_size: int) -> float:
	var font := _font()
	if font == null:
		font = ThemeDB.fallback_font
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x

func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, Vector2(_width(), glyph_size))
	var s := glyph_size
	match kind:
		Kind.TEXTURE:
			draw_texture_rect(texture, rect, false)
		Kind.KEY:
			_stone_box(rect, s * 0.16, s * 0.16)
			_text(label, rect, _font_size())
		Kind.FACE:
			_stone_circle(rect.get_center(), s * 0.5)
			_text(label, rect, _font_size())
		Kind.SHOULDER:
			var body := Rect2(rect.position + Vector2(0, s * 0.18), Vector2(rect.size.x, s * 0.64))
			_stone_box(body, s * 0.3, s * 0.12)
			_text(label, body, _font_size())
		Kind.TRIGGER:
			_stone_box(rect, s * 0.42, s * 0.12)
			_text(label, Rect2(rect.position + Vector2(0, s * 0.08), rect.size), _font_size())
		Kind.MENU:
			var pill := Rect2(rect.position + Vector2(0, s * 0.22), Vector2(rect.size.x, s * 0.56))
			_stone_box(pill, s * 0.28, s * 0.28)
			_text(label, pill, _font_size(0.42))
		Kind.STICK:
			_draw_stick(rect.get_center(), s * 0.5)
		Kind.DPAD:
			_draw_dpad(rect.get_center(), s * 0.5)

## Caixa de pedra: contorno escuro, aro dourado, pedra com a base mais escura.
func _stone_box(rect: Rect2, top_radius: float, bottom_radius: float) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = STONE
	box.border_color = RIM
	box.set_border_width_all(maxi(2, roundi(glyph_size * 0.06)))
	box.corner_radius_top_left = roundi(top_radius)
	box.corner_radius_top_right = roundi(top_radius)
	box.corner_radius_bottom_left = roundi(bottom_radius)
	box.corner_radius_bottom_right = roundi(bottom_radius)
	box.shadow_color = OUTLINE
	box.shadow_size = maxi(1, roundi(glyph_size * 0.05))
	draw_style_box(box, rect.grow(-glyph_size * 0.05))
	# faixa escura embaixo dá o volume da tecla de pedra
	var shade := box.duplicate() as StyleBoxFlat
	shade.bg_color = STONE_DARK
	shade.border_color = Color(0, 0, 0, 0)
	shade.shadow_size = 0
	var inner := rect.grow(-glyph_size * 0.11)
	var lip := Rect2(inner.position + Vector2(0, inner.size.y * 0.78), Vector2(inner.size.x, inner.size.y * 0.22))
	shade.corner_radius_top_left = 0
	shade.corner_radius_top_right = 0
	draw_style_box(shade, lip)

func _stone_circle(center: Vector2, radius: float) -> void:
	draw_circle(center, radius, OUTLINE)
	draw_circle(center, radius - glyph_size * 0.05, RIM)
	draw_circle(center, radius - glyph_size * 0.11, STONE_DARK)
	draw_circle(center + Vector2(0, -glyph_size * 0.03), radius - glyph_size * 0.13, STONE)

func _text(text: String, rect: Rect2, font_size: int) -> void:
	if text.is_empty():
		return
	var font := _font()
	if font == null:
		font = ThemeDB.fallback_font
	var size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var baseline := rect.get_center().y + (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5
	var pos := Vector2(rect.get_center().x - size.x * 0.5, baseline)
	draw_string(font, pos + Vector2(0, glyph_size * 0.03), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, OUTLINE)
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, LETTER)

## Analógico: base de pedra, topo escuro no meio e setas teal na direção pedida.
func _draw_stick(center: Vector2, radius: float) -> void:
	_stone_circle(center, radius)
	if direction == Vector2.ZERO:
		draw_circle(center, radius * 0.42, OUTLINE)
		draw_circle(center, radius * 0.36, STONE_DARK)
		return
	_arrow(center, direction, radius)
	if both_ways:
		_arrow(center, -direction, radius)

func _arrow(center: Vector2, dir: Vector2, radius: float) -> void:
	# seta grande: a placa no mundo fica pequena na tela, e a direção precisa ser lida de longe
	var tip := center + dir * radius * 0.86
	var back := center + dir * (radius * 0.08 if both_ways else -radius * 0.3)
	var side := Vector2(-dir.y, dir.x) * radius * (0.46 if both_ways else 0.52)
	var points := PackedVector2Array([tip, back + side, back - side])
	draw_colored_polygon(points, LETTER)
	draw_polyline(PackedVector2Array([tip, back + side, back - side, tip]), OUTLINE, maxf(1.0, glyph_size * 0.04), true)

## Direcional: cruz de pedra com o braço pedido aceso em teal.
func _draw_dpad(center: Vector2, radius: float) -> void:
	var arm := radius * 0.38
	var horizontal := Rect2(center - Vector2(radius, arm), Vector2(radius * 2.0, arm * 2.0))
	var vertical := Rect2(center - Vector2(arm, radius), Vector2(arm * 2.0, radius * 2.0))
	for r: Rect2 in [horizontal, vertical]:
		draw_rect(r.grow(glyph_size * 0.05), OUTLINE)
	for r: Rect2 in [horizontal, vertical]:
		draw_rect(r, RIM)
	for r: Rect2 in [horizontal, vertical]:
		draw_rect(r.grow(-glyph_size * 0.05), STONE)
	if direction != Vector2.ZERO:
		var lit_center := center + direction * radius * 0.6
		draw_rect(Rect2(lit_center - Vector2(arm, arm) * 0.7, Vector2(arm, arm) * 1.4), LETTER)
