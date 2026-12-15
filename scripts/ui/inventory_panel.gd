extends Control
class_name InventoryPanel

## Inventário (Select no controle, Tab/I no teclado; tela InventoryScreen): só para ler, não equipa nada (isso é na Âncora).
## À esquerda, a lista em seções: Itens (Eco, Lascas de Âmbar, Âmbar de Colosso, Fragmentos de
## Memória), Habilidades (as ganhas) e Memórias (magias e relíquias conhecidas). À direita, a
## selecionada: ícone, nome, tipo/quantidade, o que faz (descrição) e o que é (lore, entre aspas).
## Textos: data/items/*.tres (ItemData) e data/memories/*.tres (MemoryData).
## ↑/↓ escolhe; Esc ou "Voltar" fecha (sinal `closed`). Montado em código.

signal closed

const COLOR_TEXT := Color(0.86, 0.82, 0.7)
const COLOR_SECTION := Color(0.55, 0.95, 0.9)
const COLOR_SUB := Color(0.7, 0.66, 0.56)
const COLOR_LORE := Color(0.62, 0.78, 0.76)
const COLOR_EMPTY := Color(0.4, 0.38, 0.34)
const LIST_RECT := Rect2(126, 128, 400, 404)
const DETAIL_RECT := Rect2(556, 128, 470, 404)

var _list: VBoxContainer
var _scroll: ScrollContainer
var _icon: TextureRect
var _name: Label
var _kind: Label
var _desc: Label
var _lore: Label
var _back: Button
## Linhas na ordem da lista (Button), para o foco inicial e os testes.
var _rows: Array[Button] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := _label("Inventário", 40, COLOR_TEXT)
	title.add_theme_color_override("font_outline_color", Color(0.04, 0.04, 0.06))
	title.add_theme_constant_override("outline_size", 6)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 52)
	title.size = Vector2(1152, 56)
	add_child(title)

	_scroll = ScrollContainer.new()
	_scroll.position = LIST_RECT.position
	_scroll.size = LIST_RECT.size
	_scroll.follow_focus = true
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 6)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_list)

	var detail := VBoxContainer.new()
	detail.position = DETAIL_RECT.position
	detail.size = DETAIL_RECT.size
	detail.add_theme_constant_override("separation", 12)
	add_child(detail)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	detail.add_child(head)
	_icon = TextureRect.new()
	_icon.custom_minimum_size = Vector2(64, 64)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	head.add_child(_icon)
	var titles := VBoxContainer.new()
	titles.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(titles)
	_name = _label("", 26, COLOR_TEXT)
	titles.add_child(_name)
	_kind = _label("", 18, COLOR_SUB)
	titles.add_child(_kind)
	_desc = _label("", 18, COLOR_TEXT)
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc.custom_minimum_size = Vector2(DETAIL_RECT.size.x, 0)
	detail.add_child(_desc)
	_lore = _label("", 17, COLOR_LORE)
	_lore.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lore.custom_minimum_size = Vector2(DETAIL_RECT.size.x, 0)
	detail.add_child(_lore)

	_back = Button.new()
	_back.text = "Voltar"
	_back.custom_minimum_size = Vector2(300, 58)
	_back.position = Vector2(426, 556)
	add_child(_back)
	MenuButtons.setup([_back])
	_back.pressed.connect(close)
	visible = false

## Monta a lista com o que o player tem agora e mostra a tela.
func open(player: Player) -> void:
	_build(player)
	visible = true
	if _rows.is_empty():
		_back.grab_focus()
	else:
		_rows[0].grab_focus()

func close() -> void:
	visible = false
	closed.emit()

func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		close()

# --- Lista ---

func _build(player: Player) -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_rows.clear()
	if player == null:
		return
	_section("Itens")
	_add_item("eco", str(player.eco))
	_add_item("lasca_de_ambar", "%d/%d" % [player.amber.current_shards, player.amber.max_shards])
	if player.amber.raw > 0:
		_add_item("ambar_de_colosso", "×%d" % player.amber.raw)
	if player.memories.extra_slots > 0:
		_add_item("fragmento_de_memoria", "×%d" % player.memories.extra_slots)
	_section("Habilidades")
	var abilities := player.abilities.to_list()
	for id in abilities:
		_add_item(id, "")
	if abilities.is_empty():
		_list.add_child(_label("   (nenhuma)", 18, COLOR_EMPTY))
	_section("Memórias")
	for id in player.memories.known:
		var data := MemoryCatalog.find(id)
		if data == null:
			continue
		var kind := "Magia" if data.kind == MemoryData.Kind.SPELL else "Relíquia"
		if player.memories.is_equipped(id):
			kind += " · equipada"
		_add_row(data.display_name, data.icon, "", kind, data.description, data.lore)

func _section(title: String) -> void:
	_list.add_child(_label(title, 20, COLOR_SECTION))

func _add_item(id: String, amount: String) -> void:
	var info := ItemData.find(id)
	if info == null:
		return
	var kind := "Habilidade" if amount.is_empty() else "Item · %s" % amount
	_add_row(info.display_name, info.icon, amount, kind, info.description, info.lore)

func _add_row(title: String, icon: Texture2D, amount: String, kind: String, desc: String, lore: String) -> void:
	var button := Button.new()
	button.custom_minimum_size = Vector2(LIST_RECT.size.x - 12, 40)
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, MenuButtons.compact_style(self, "hover" if state == "pressed" else state))
	var inner := HBoxContainer.new()
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = 14
	inner.offset_right = -14
	inner.add_theme_constant_override("separation", 10)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(inner)
	var icon_rect := TextureRect.new()
	icon_rect.texture = icon
	icon_rect.custom_minimum_size = Vector2(30, 30)
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(icon_rect)
	var name_label := _label(title, 20, COLOR_TEXT)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_child(name_label)
	if not amount.is_empty():
		inner.add_child(_label(amount, 18, COLOR_SUB))
	button.mouse_entered.connect(button.grab_focus)
	button.focus_entered.connect(_show.bind(title, icon, kind, desc, lore))
	button.focus_entered.connect(AudioManager.play.bind(&"ui_move"))
	_list.add_child(button)
	_rows.append(button)

func _show(title: String, icon: Texture2D, kind: String, desc: String, lore: String) -> void:
	_icon.texture = icon
	_name.text = title
	_kind.text = kind
	_desc.text = desc
	_lore.text = "“%s”" % lore if not lore.is_empty() else ""

func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
