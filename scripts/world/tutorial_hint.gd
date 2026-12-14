extends Node2D
class_name TutorialHint

## Placa de tutorial no mundo: teclas desenhadas + texto curto (ex.: [A][D] Andar).
## Aparece aos poucos quando o player entra na área "Zone" e some quando ele sai.
## Mesma montagem do aviso da Âncora: tudo 4× maior dentro de "Sign" (escala 0,25)
## para o texto ficar nítido com o zoom da câmera.
## Tecla sem desenho (ex.: Q, R): use key_labels; ela vira uma letra numa placa pequena.

const PLATE: Texture2D = preload("res://assets/ui/placa_texto.png")
const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const KEY_SIZE: float = 52.0
const PAD: float = 14.0
const TEXT_COLOR := Color(0.87, 0.84, 0.74, 1)

## Ícones das teclas (assets/ui/teclas/pequenas/tecla_*.png), na ordem.
@export var keys: Array[Texture2D] = []
## Teclas sem desenho, escritas como letra depois dos ícones (ex.: "Q").
@export var key_labels: PackedStringArray = []
@export var text: String = ""
@export var fade_time: float = 0.3

@onready var zone: Area2D = $Zone
@onready var sign_root: Node2D = $Sign

var _tween: Tween

func _ready() -> void:
	_build_sign()
	sign_root.modulate.a = 0.0
	zone.body_entered.connect(_on_body_entered)
	zone.body_exited.connect(_on_body_exited)

func _build_sign() -> void:
	var row := HBoxContainer.new()
	row.theme = THEME
	row.add_theme_constant_override("separation", 6)
	for texture: Texture2D in keys:
		var icon := TextureRect.new()
		icon.texture = texture
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(KEY_SIZE, KEY_SIZE)
		row.add_child(icon)
	for letter: String in key_labels:
		row.add_child(_letter_key(letter))
	if not text.is_empty():
		var label := Label.new()
		label.text = text
		label.add_theme_color_override("font_color", TEXT_COLOR)
		label.add_theme_font_size_override("font_size", 36)
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.custom_minimum_size.y = KEY_SIZE
		row.add_child(label)

	var plate := NinePatchRect.new()
	plate.texture = PLATE
	plate.patch_margin_left = 24
	plate.patch_margin_right = 24
	plate.patch_margin_top = 18
	plate.patch_margin_bottom = 18
	sign_root.add_child(plate)
	sign_root.add_child(row)
	var size := row.get_combined_minimum_size()
	row.size = size
	row.position = -size / 2.0
	plate.size = size + Vector2(PAD * 2.0 + 12.0, PAD * 2.0)
	plate.position = -plate.size / 2.0

## Tecla sem ícone: letra dentro de uma plaquinha.
func _letter_key(letter: String) -> Control:
	var box := NinePatchRect.new()
	box.texture = PLATE
	box.patch_margin_left = 10
	box.patch_margin_right = 10
	box.patch_margin_top = 8
	box.patch_margin_bottom = 8
	box.custom_minimum_size = Vector2(KEY_SIZE, KEY_SIZE)
	var label := Label.new()
	label.text = letter
	label.add_theme_color_override("font_color", TEXT_COLOR)
	label.add_theme_font_size_override("font_size", 34)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_child(label)
	return box

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_fade_to(1.0)

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		_fade_to(0.0)

func _fade_to(alpha: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(sign_root, "modulate:a", alpha, fade_time)
