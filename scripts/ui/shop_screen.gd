extends CanvasLayer
class_name ShopScreen

## Tela de compra de uma loja de NPC (lojas_santuario.md, seção 2). O jogo pausa.
## Esquerda: a lista (ícone, nome, preço). Direita: o item escolhido (ícone grande, custo, requisito,
## descrição, lore) e o aviso do que acontece ao comprar. Embaixo: o Eco carregado e as teclas.
## Memória: comprar pede confirmação (E / J / Espaço uma vez mostra "Confirmar?", de novo compra).
## Consumível: cada aperto compra um (até encher a bolsa), sem confirmação.
## Esc (ou Start) fecha. As regras ficam em Shop; esta tela só mostra e chama Shop.buy.
## Uso: ShopScreen.open(get_tree(), ShopData.find("liriel"), player)

signal bought(item_id: String)
signal closed

const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const PLATE: Texture2D = preload("res://assets/ui/placa_texto.png")
const SCREEN := Vector2(1152, 648)
const COLOR_TEXT := Color(0.88, 0.84, 0.74)
const COLOR_NAME := Color(0.92, 0.78, 0.5)
const COLOR_SUB := Color(0.7, 0.64, 0.5)
const COLOR_LORE := Color(0.62, 0.7, 0.72)
const COLOR_ECO := Color(0.55, 0.95, 0.88)
const COLOR_WARN := Color(0.9, 0.5, 0.4)
const COLOR_DONE := Color(0.55, 0.55, 0.52)
const CONFIRM_ACTIONS: Array[StringName] = [&"interact", &"attack", &"jump", &"ui_accept"]
const CLOSE_ACTIONS: Array[StringName] = [&"ui_cancel", &"pause"]

var shop: ShopData
var player: Player
var items: Array[ShopItem] = []
var rows: Array[Button] = []
var selected := 0
## Item esperando a 2ª confirmação (-1 = nenhum).
var confirming := -1

var _root: Control
var _speech: Label
var _eco: Label
var _icon: TextureRect
var _title: Label
var _meta: Label
var _desc: Label
var _lore: Label
var _status: Label
var _closing := false
var _content: Control # tudo menos o fundo escuro: entra subindo (UiAnim)

static func open(tree: SceneTree, shop_data: ShopData, buyer: Player) -> ShopScreen:
	var screen := ShopScreen.new()
	screen.shop = shop_data
	screen.player = buyer
	screen._build()
	tree.current_scene.add_child(screen)
	return screen

func _build() -> void:
	name = "ShopScreen"
	layer = 86
	process_mode = Node.PROCESS_MODE_ALWAYS
	items = shop.visible_stock()
	_root = Control.new()
	_root.theme = THEME
	_root.size = SCREEN
	add_child(_root)

	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.02, 0.72)
	shade.size = SCREEN
	_root.add_child(shade)

	var keeper := _label(shop.keeper_name, 30, COLOR_NAME)
	keeper.position = Vector2(110, 40)
	_root.add_child(keeper)
	_speech = _label(shop.greeting, 18, COLOR_TEXT)
	_speech.position = Vector2(110, 84)
	_speech.size = Vector2(930, 50)
	_speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_root.add_child(_speech)

	var list_plate := _plate(Vector2(100, 150), Vector2(420, 390))
	_root.add_child(list_plate)
	var list := VBoxContainer.new()
	list.position = list_plate.position + Vector2(20, 22)
	list.add_theme_constant_override("separation", 6)
	_root.add_child(list)
	for i in items.size():
		var row := _make_row(i)
		list.add_child(row)
		rows.append(row)
	if items.is_empty():
		list.add_child(_label(Lang.t("(nada à venda)"), 18, COLOR_DONE))

	var detail := _plate(Vector2(540, 150), Vector2(512, 390))
	_root.add_child(detail)
	_icon = TextureRect.new()
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.position = detail.position + Vector2(24, 22)
	_icon.size = Vector2(80, 80)
	_root.add_child(_icon)
	_title = _label("", 24, COLOR_NAME)
	_title.position = detail.position + Vector2(120, 26)
	_root.add_child(_title)
	_meta = _label("", 16, COLOR_SUB)
	_meta.position = detail.position + Vector2(120, 62)
	_root.add_child(_meta)
	_desc = _wrapped(detail.position + Vector2(26, 118), 17, COLOR_TEXT)
	_lore = _wrapped(detail.position + Vector2(26, 222), 16, COLOR_LORE)
	_status = _wrapped(detail.position + Vector2(26, 330), 17, COLOR_ECO)

	_eco = _label("", 22, COLOR_ECO)
	_eco.position = Vector2(110, 556)
	_root.add_child(_eco)
	var keys := HBoxContainer.new()
	keys.add_theme_constant_override("separation", 28)
	keys.add_child(ActionPrompt.with_text([&"interact"], Lang.t("Comprar"), 24.0, 17, COLOR_SUB))
	keys.add_child(ActionPrompt.with_text([&"ui_cancel"], Lang.t("Sair"), 24.0, 17, COLOR_SUB, [&"pause"]))
	keys.position = Vector2(780, 558)
	_root.add_child(keys)

	_content = Control.new()
	_content.name = "Content"
	_content.size = SCREEN
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in _root.get_children():
		if child != shade:
			_root.remove_child(child)
			_content.add_child(child)
	_root.add_child(_content)

func _ready() -> void:
	get_tree().paused = true
	AudioManager.play(&"ui_open")
	UiAnim.fade_in(_root, 0.2)
	UiAnim.enter(_content, UiAnim.RISE, 0.05)
	UiAnim.cascade(rows, 0.15)
	if not rows.is_empty():
		rows[0].grab_focus.call_deferred()
	_refresh()

# --- Montagem ---

func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _wrapped(at: Vector2, size: int, color: Color) -> Label:
	var label := _label("", size, color)
	label.position = at
	label.size = Vector2(460, 90)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_root.add_child(label)
	return label

func _plate(at: Vector2, size: Vector2) -> NinePatchRect:
	var plate := NinePatchRect.new()
	plate.texture = PLATE
	plate.patch_margin_left = 24
	plate.patch_margin_right = 24
	plate.patch_margin_top = 18
	plate.patch_margin_bottom = 18
	plate.position = at
	plate.size = size
	return plate

## Linha: ícone · nome · preço (ou "Aprendida").
func _make_row(i: int) -> Button:
	var button := Button.new()
	button.name = items[i].item_id
	button.custom_minimum_size = Vector2(380, 46)
	for state in ["normal", "hover", "pressed", "focus"]:
		button.add_theme_stylebox_override(state, MenuButtons.compact_style(_root, "hover" if state != "normal" else "normal"))
	var inner := HBoxContainer.new()
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = 12
	inner.offset_right = -22
	inner.add_theme_constant_override("separation", 10)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(inner)
	var icon := TextureRect.new()
	icon.texture = items[i].icon()
	icon.custom_minimum_size = Vector2(34, 34)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(icon)
	var name_label := _label(items[i].display_name(), 19, COLOR_TEXT)
	name_label.name = "Name"
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	inner.add_child(name_label)
	var price := _label("", 19, COLOR_ECO)
	price.name = "Price"
	price.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	inner.add_child(price)
	button.mouse_entered.connect(button.grab_focus)
	button.focus_entered.connect(_select.bind(i))
	button.pressed.connect(press.bind(i))
	return button

# --- Ações ---

func _select(i: int) -> void:
	if i != selected:
		AudioManager.play(&"ui_move")
	selected = i
	confirming = -1
	_refresh()

## Comprar: Memória pede confirmação (2 apertos); consumível compra um por aperto (também nos testes).
func press(i: int) -> void:
	selected = i
	var reason := Shop.block_reason(items[i], player)
	if reason != Shop.OK:
		confirming = -1
		AudioManager.play(&"ui_back")
		if reason == Shop.NO_ECO and shop.poor_line != "":
			_speech.text = shop.poor_line
		_refresh()
		return
	if confirming != i and not items[i].is_consumable():
		confirming = i
		AudioManager.play(&"ui_move")
		_refresh()
		return
	confirming = -1
	if Shop.buy(items[i], player):
		AudioManager.play(&"loja_compra")
		if shop.bought_line != "":
			_speech.text = shop.bought_line
		bought.emit(items[i].item_id)
	_refresh()

func _unhandled_input(event: InputEvent) -> void:
	if _closing:
		return
	for action in CLOSE_ACTIONS:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			if confirming >= 0: # Esc na confirmação: só desiste da compra
				confirming = -1
				_refresh()
			else:
				close()
			return
	for action in CONFIRM_ACTIONS:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			if not items.is_empty():
				press(selected)
			return

func close() -> void:
	if _closing:
		return
	_closing = true
	AudioManager.play(&"ui_back")
	var tween := create_tween()
	tween.tween_property(_root, "modulate:a", 0.0, 0.2)
	tween.tween_callback(_finish)
	UiAnim.leave(_content)

func _finish() -> void:
	get_tree().paused = false
	closed.emit()
	queue_free()

# --- Tela ---

func _refresh() -> void:
	_eco.text = Lang.t("Eco: %d") % player.eco
	for i in rows.size():
		var reason := Shop.block_reason(items[i], player)
		var owned := reason == Shop.OWNED or reason == Shop.FULL
		var price := rows[i].find_child("Price", true, false) as Label
		var owned_label := Lang.t("Adquirido") if items[i].is_map() else (Lang.t("Com você") if items[i].is_last_echo() else Lang.t("Aprendida"))
		price.text = (owned_label if reason == Shop.OWNED else Lang.t("Cheia")) if owned else "%d" % items[i].price
		price.add_theme_color_override("font_color", COLOR_DONE if owned else
			(COLOR_ECO if player.eco >= items[i].price else COLOR_WARN))
		(rows[i].find_child("Name", true, false) as Label).add_theme_color_override("font_color",
			COLOR_DONE if owned else COLOR_TEXT)
	if items.is_empty():
		return
	var item := items[selected]
	var data := item.data()
	if data == null:
		return
	_icon.texture = item.icon()
	_title.text = item.display_name()
	var meta: Array[String] = []
	if item.is_consumable():
		var max_carry: int = data.get("max_carry")
		meta.append(Lang.t("Consumível do cinto"))
		meta.append(Lang.t("você tem %d de %d") % [max_carry - player.belt.room_for(item.item_id), max_carry])
	elif item.is_map():
		meta.append(Lang.t("Mapa de área"))
		meta.append(Lang.t("aba Mapa no inventário"))
	elif item.is_last_echo():
		meta.append(Lang.t("Vida"))
		meta.append(Lang.t("+%d de vida máxima") % PlayerStats.HP_PER_ECHO)
	else:
		var memory := data as MemoryData
		var spell := memory.kind == MemoryData.Kind.SPELL
		meta.append(Lang.t("%d de mana") % player.memories.mana_cost(memory) if spell else Lang.t("Relíquia"))
		meta.append(Lang.t("%d espaço%s") % [memory.slot_cost, "" if memory.slot_cost == 1 else "s"])
		if memory.requirement_text() != "":
			meta.append(Lang.t("requer ") + memory.requirement_text())
	_meta.text = " · ".join(meta)
	_desc.text = str(data.get("description"))
	var lore := item.shop_lore if item.shop_lore != "" else str(data.get("lore"))
	if item.is_last_echo() and Shop.block_reason(item, player) == Shop.OWNED:
		lore = LastEchoes.words(item.echo_id) # recebido: a frase de quem ele foi
	_lore.text = "\"%s\"" % Lang.t(lore) if lore != "" else ""
	_status.text = _status_text(item, data)

func _status_text(item: ShopItem, data: Resource) -> String:
	var reason := Shop.block_reason(item, player)
	_status.add_theme_color_override("font_color", COLOR_ECO)
	if reason == Shop.OWNED:
		_status.add_theme_color_override("font_color", COLOR_DONE)
		if item.is_map():
			return Lang.t("Mapa adquirido. Abra o inventário (aba Mapa) para consultar.")
		if item.is_last_echo():
			return Lang.t("Ele segue com você: +%d de vida máxima.") % PlayerStats.HP_PER_ECHO
		return Lang.t("Aprendida. Equipe numa Âncora de Eco (Memórias).")
	if reason == Shop.FULL:
		_status.add_theme_color_override("font_color", COLOR_DONE)
		return Lang.t("Bolsa cheia. Use no cinto (Q) e volte para comprar mais.")
	if reason == Shop.NO_ECO:
		_status.add_theme_color_override("font_color", COLOR_WARN)
		return Lang.t("Faltam %d de Eco.") % (item.price - player.eco)
	if confirming == selected:
		if item.is_last_echo():
			return Lang.t("Levá-lo por %d de Eco? Aperte de novo para confirmar.") % item.price
		return Lang.t("Comprar por %d de Eco? Aperte de novo para confirmar.") % item.price
	if item.is_consumable():
		return Lang.t("%d de Eco cada. Cada aperto compra um.") % item.price
	if item.is_map() or item.is_last_echo():
		return Lang.t("%d de Eco.") % item.price
	var memory := data as MemoryData
	if not memory.meets_requirements(player.stats):
		_status.add_theme_color_override("font_color", COLOR_WARN)
		return Lang.t("Você pode comprar, mas só equipa com %s.") % memory.requirement_text()
	return Lang.t("%d de Eco.") % item.price
