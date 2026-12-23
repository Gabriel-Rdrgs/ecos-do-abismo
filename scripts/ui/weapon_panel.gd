extends Control
class_name WeaponPanel

## Tela "Arma", dentro do menu da Âncora de Eco (o RestMenu cria em código, ao lado do MemoryPanel).
## Lista as armas que o eco conhece (PlayerWeapons.known); confirmar/clique equipa. À direita, os detalhes da
## selecionada: números comparados com a espada, descrição e lore. A troca vale na hora e o jogo salva.
## A troca é só aqui: o eco "lembra" na Âncora a forma que quer usar (planejamento_futuro.md, 3.3).
## "Voltar" (ou Esc, tratado pelo RestMenu) emite back.

signal back

const COLOR_TEXT: Color = Color(0.86, 0.82, 0.7)
const COLOR_FOCUS: Color = Color(1.0, 0.97, 0.88)
const COLOR_SECTION: Color = Color(0.55, 0.95, 0.9)
const COLOR_EQUIPPED: Color = Color(0.45, 0.9, 0.85)
const COLOR_DIM: Color = Color(0.62, 0.6, 0.55)
const LORE_LINE := "O eco não carrega armas: aprende a forma delas. Todas brilham com a mesma luz."

var _player: Player = null
## id -> Button da linha.
var _rows: Dictionary = {}
var _selected: StringName = &""
var _list: VBoxContainer
var _name_label: Label
var _numbers_label: Label
var _description_label: Label
var _lore_label: Label
var _status_label: Label
var _back_button: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()


func open(player: Player) -> void:
	_player = player
	_build_rows()
	_selected = _player.weapons.current.id
	_refresh()
	(_rows[_selected] as Button).grab_focus()


func _build() -> void:
	var header := _label(LORE_LINE, 18, COLOR_DIM)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(header, Rect2(-420, 128, 840, 30))
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 40)
	_place(columns, Rect2(-420, 176, 840, 330))
	_list = VBoxContainer.new()
	_list.name = "List"
	_list.custom_minimum_size = Vector2(340, 0)
	_list.add_theme_constant_override("separation", 6)
	columns.add_child(_list)
	var detail := VBoxContainer.new()
	detail.add_theme_constant_override("separation", 10)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(detail)
	_name_label = _label("", 26, COLOR_FOCUS)
	detail.add_child(_name_label)
	_numbers_label = _label("", 18, COLOR_TEXT)
	detail.add_child(_numbers_label)
	_description_label = _label("", 18, COLOR_TEXT, true)
	detail.add_child(_description_label)
	_lore_label = _label("", 16, COLOR_DIM, true)
	detail.add_child(_lore_label)
	_status_label = _label("", 18, COLOR_EQUIPPED)
	detail.add_child(_status_label)
	_back_button = Button.new()
	_back_button.name = "BackButton"
	_back_button.text = Lang.t("Voltar")
	_back_button.custom_minimum_size = Vector2(280, 58)
	_place(_back_button, Rect2(-140, 534, 280, 58))
	MenuButtons.setup([_back_button])
	_back_button.pressed.connect(back.emit)


## Põe `control` centrado no alto da tela (offsets a partir do meio, como no MemoryPanel).
func _place(control: Control, rect: Rect2) -> void:
	control.anchor_left = 0.5
	control.anchor_right = 0.5
	control.offset_left = rect.position.x
	control.offset_top = rect.position.y
	control.offset_right = rect.position.x + rect.size.x
	control.offset_bottom = rect.position.y + rect.size.y
	add_child(control)


func _label(text: String, font_size: int, color: Color, wrap: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size = Vector2(420, 0)
	return label


func _build_rows() -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_rows.clear()
	_list.add_child(_label(Lang.t("Formas lembradas"), 20, COLOR_SECTION))
	for weapon_id in _player.weapons.known:
		var weapon := WeaponData.find(weapon_id)
		if weapon == null:
			continue
		var button := Button.new()
		button.name = String(weapon_id)
		button.text = weapon.display_name
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(340, 44)
		button.add_theme_stylebox_override("normal", MenuButtons.compact_style(self, "normal"))
		button.add_theme_stylebox_override("hover", MenuButtons.compact_style(self, "hover"))
		button.add_theme_stylebox_override("pressed", MenuButtons.compact_style(self, "hover"))
		button.pressed.connect(_equip.bind(weapon_id))
		button.mouse_entered.connect(button.grab_focus)
		button.focus_entered.connect(_select.bind(weapon_id))
		_list.add_child(button)
		_rows[weapon_id] = button


func _select(weapon_id: StringName) -> void:
	_selected = weapon_id
	AudioManager.play(&"ui_move")
	_refresh()


func _equip(weapon_id: StringName) -> void:
	if _player.weapons.current.id == weapon_id:
		return
	if _player.weapons.equip(weapon_id):
		AudioManager.play(&"ui_confirm")
		GameManager.save_progress()
		var button := _rows[weapon_id] as Button
		button.modulate = Color(1.5, 1.6, 1.6)
		create_tween().tween_property(button, "modulate", Color.WHITE, 0.25)
	_refresh()


func _refresh() -> void:
	if _player == null:
		return
	var equipped_id := _player.weapons.current.id
	for weapon_id: StringName in _rows:
		var button := _rows[weapon_id] as Button
		var color := COLOR_EQUIPPED if weapon_id == equipped_id else COLOR_TEXT
		button.add_theme_color_override("font_color", color)
		button.add_theme_color_override("font_focus_color", COLOR_FOCUS)
		button.add_theme_color_override("font_hover_color", COLOR_FOCUS)
		button.text = ("◆ " if weapon_id == equipped_id else "   ") + Lang.t(WeaponData.find(weapon_id).display_name)
	var weapon := WeaponData.find(_selected)
	if weapon == null:
		return
	_name_label.text = weapon.display_name
	_numbers_label.text = _numbers(weapon)
	_description_label.text = weapon.description
	_lore_label.text = weapon.lore
	_status_label.text = Lang.t("Empunhada") if weapon.id == equipped_id else Lang.t("Escolha para empunhar")


## Dano com os atributos de agora, postura e stamina do golpe leve (os números do CombatCalculator).
func _numbers(weapon: WeaponData) -> String:
	var light := _player.memories.melee_damage(CombatCalculator.calculate_physical_damage(_player.stats, weapon))
	var heavy := _player.memories.melee_damage(CombatCalculator.calculate_heavy_damage(_player.stats, weapon))
	return Lang.t("Dano %d (pesado %d)   Postura %d   Stamina %d") % [light, heavy,
		roundi(CombatCalculator.calculate_posture_damage(false, weapon)), roundi(weapon.stamina_cost)]
