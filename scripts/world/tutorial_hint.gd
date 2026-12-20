extends Node2D
class_name TutorialHint

## Placa de tutorial no mundo: teclas desenhadas + texto curto (ex.: [A][D] Andar).
## Aparece aos poucos quando o player entra na área "Zone" e some quando ele sai.
## Mesma montagem do aviso da Âncora: tudo 4× maior dentro de "Sign" (escala 0,25)
## para o texto ficar nítido com o zoom da câmera.
## Use `actions` (ações do InputMap): a placa mostra a tecla no teclado e o botão no controle,
## e troca sozinha quando o jogador troca de aparelho (ActionPrompt + autoload InputDevice).
## `keys`/`key_labels` ficam como reserva para placas antigas (ícone fixo, só teclado).

const PLATE: Texture2D = preload("res://assets/ui/placa_texto.png")
const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const KEY_SIZE: float = 52.0
const PAD: float = 14.0
const TEXT_COLOR := Color(0.87, 0.84, 0.74, 1)

## Ações mostradas (ex.: [&"attack"]); no controle, move_left + move_right viram um analógico ← →.
@export var actions: Array[StringName] = []
## Reserva (placas antigas): ícones das teclas (assets/ui/teclas/pequenas/tecla_*.png), na ordem.
@export var keys: Array[Texture2D] = []
## Teclas sem desenho, escritas como letra depois dos ícones (ex.: "Q").
@export var key_labels: PackedStringArray = []
@export var text: String = ""
@export var fade_time: float = 0.3
## Se true, aguarda o fim da cena Awakening (Sala 00) antes de exibir a placa.
@export var wait_for_awakening: bool = false

@onready var zone: Area2D = $Zone
@onready var sign_root: Node2D = $Sign

var _tween: Tween
var _row: HBoxContainer
var _plate: NinePatchRect
var _player_inside: bool = false
var _awakening_done: bool = true

func _ready() -> void:
	_build_sign()
	sign_root.modulate.a = 0.0
	zone.body_entered.connect(_on_body_entered)
	zone.body_exited.connect(_on_body_exited)
	InputDevice.device_changed.connect(_on_device_changed)
	if wait_for_awakening:
		_connect_awakening.call_deferred()

func _connect_awakening() -> void:
	var parent := get_parent()
	var wake: Node = parent.get_node_or_null("Despertar") if parent != null else null
	if wake != null and wake.has_method("is_running") and wake.call("is_running"):
		_awakening_done = false
		wake.connect("finished", _on_awakening_finished, CONNECT_ONE_SHOT)

func _on_awakening_finished() -> void:
	_awakening_done = true
	if _player_inside:
		_fade_to(1.0)

func _build_sign() -> void:
	var row := HBoxContainer.new()
	row.theme = THEME
	row.add_theme_constant_override("separation", 6)
	if not actions.is_empty():
		var prompt := ActionPrompt.new()
		prompt.actions = actions
		prompt.glyph_size = KEY_SIZE
		row.add_child(prompt)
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
	_row = row
	_plate = plate
	_layout()

## Centraliza a fileira e ajusta a placa ao tamanho dela (muda quando troca teclado/controle).
func _layout() -> void:
	var size := _row.get_combined_minimum_size()
	_row.size = size
	_row.position = -size / 2.0
	_plate.size = size + Vector2(PAD * 2.0 + 12.0, PAD * 2.0)
	_plate.position = -_plate.size / 2.0

func _on_device_changed(_using_gamepad: bool) -> void:
	_layout.call_deferred()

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
		_player_inside = true
		if _awakening_done:
			_fade_to(1.0)

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		_player_inside = false
		_fade_to(0.0)

func _fade_to(alpha: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(sign_root, "modulate:a", alpha, fade_time)
