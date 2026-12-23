extends Control
class_name InventoryPanel

## Uma aba de itens do inventário (tela InventoryScreen; docs/02_technical/inventario.md, seção 2.4).
## A tela diz qual aba mostrar em open(player, tab): Consumíveis, Memórias, Objetos, Habilidades
## ou Vestígios (os inimigos vencidos: FallenMemories).
## À esquerda, uma grade de ícones (5 colunas, com a quantidade no canto); à direita, o selecionado:
## ícone, nome, tipo · quantidade, o que faz (descrição), o que é (lore, entre aspas) e uma linha de estado.
## Textos: data/items/*.tres e data/consumables/*.tres (ItemCatalog) e data/memories/*.tres (MemoryCatalog).
##
## Aba Consumíveis: a Lasca de Âmbar sempre primeiro (mesmo fora do cinto), depois os consumíveis que o
## jogador tem ou que estão no cinto. Embaixo, a faixa do cinto (PlayerBelt, MAX_SLOTS espaços).
## Confirmar (E, J, Espaço, Enter / A no controle) num item fora do cinto: vai para o primeiro espaço vazio;
## cinto cheio: a faixa acende e ← / → escolhe o espaço a trocar (confirmar troca, voltar cancela).
## Confirmar num item que está no cinto: tira (o espaço fica vazio). Equipa em qualquer lugar.
## Memórias só se equipam na Âncora: aqui só se leem (marca de "equipada").
## Esc / B ou "Voltar" fecham (sinal `closed`). Montado em código.

signal closed

const TAB_CONSUMABLES := 0
const TAB_MEMORIES := 1
const TAB_OBJECTS := 2
const TAB_ABILITIES := 3
const TAB_FALLEN := 4

const COLOR_TEXT := Color(0.86, 0.82, 0.7)
const COLOR_SECTION := Color(0.55, 0.95, 0.9)
const COLOR_SUB := Color(0.7, 0.66, 0.56)
const COLOR_LORE := Color(0.62, 0.78, 0.76)
const COLOR_EMPTY := Color(0.48, 0.45, 0.4)
const COLOR_FRAME := Color(0.32, 0.3, 0.26, 0.9)
const COLOR_CELL := Color(0.07, 0.07, 0.09, 0.88)
const DIM := Color(1, 1, 1, 0.32)
const GRID_RECT := Rect2(126, 100, 420, 340)
const DETAIL_RECT := Rect2(580, 100, 446, 420)
const COLUMNS := 5
const CELL := 74.0
const ICON := 52.0
const FOCUS_SCALE := 1.12
## Ações que confirmam além do ui_accept (que o próprio botão já trata). J só no teclado: RB troca de aba.
const CONFIRM_ACTIONS: Array[StringName] = [&"interact", &"jump", &"attack"]
const EMPTY_TEXT := {
	TAB_MEMORIES: "Nenhuma memória ainda.",
	TAB_OBJECTS: "Nada guardado ainda.",
	TAB_ABILITIES: "Nenhuma habilidade ainda.",
	TAB_FALLEN: "Nenhum vestígio ainda.",
}

var tab: int = TAB_CONSUMABLES
var _player: Player
var _scroll: ScrollContainer
var _grid: GridContainer
var _empty: Label
var _eco: Label
var _icon: TextureRect
var _name: Label
var _kind: Label
var _desc: Label
var _lore: Label
var _status: Label
var _belt_box: Control
var _belt_slots: Array[Panel] = []
var _hint_use: Control
var _hint_pick: Control
var _back: Button
## Células da grade na ordem (Button), para o foco e os testes.
var _rows: Array[Button] = []
## Uma entrada por célula: id, title, icon, badge, kind, desc, lore, status, marked, dim.
var _entries: Array[Dictionary] = []
## Escolhendo o espaço do cinto (cinto cheio): o item que vai entrar ("" = não está escolhendo).
var picking: String = ""
var pick_slot: int = 0
var _pick_return: int = 0
var _quiet := false # trocar o foco sem o tique (ao remontar a grade)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_frame(GRID_RECT.grow(10))
	_add_frame(DETAIL_RECT.grow(10))
	_eco = _label("", 20, COLOR_SECTION)
	_eco.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT # à direita: à esquerda ficam as barras da HUD
	_eco.position = Vector2(GRID_RECT.end.x - 200, 62)
	_eco.size = Vector2(200, 28)
	add_child(_eco)

	_scroll = ScrollContainer.new()
	_scroll.position = GRID_RECT.position
	_scroll.size = GRID_RECT.size
	_scroll.follow_focus = true
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)
	_scroll.add_child(_grid)
	_empty = _label("", 18, COLOR_EMPTY)
	_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty.position = Vector2(GRID_RECT.position.x, GRID_RECT.get_center().y - 14)
	_empty.size = Vector2(GRID_RECT.size.x, 28)
	add_child(_empty)

	_build_detail()
	_build_belt()

	_back = Button.new()
	_back.text = Lang.t("Voltar")
	_back.custom_minimum_size = Vector2(300, 58)
	_back.position = Vector2(426, 572)
	add_child(_back)
	MenuButtons.setup([_back])
	_back.pressed.connect(close)
	visible = false

func _build_detail() -> void:
	var detail := VBoxContainer.new()
	detail.position = DETAIL_RECT.position
	detail.size = DETAIL_RECT.size
	detail.add_theme_constant_override("separation", 12)
	add_child(detail)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	detail.add_child(head)
	_icon = TextureRect.new()
	_icon.custom_minimum_size = Vector2(80, 80)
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
	_desc = _wrapped(18, COLOR_TEXT)
	detail.add_child(_desc)
	_lore = _wrapped(17, COLOR_LORE)
	detail.add_child(_lore)
	_status = _wrapped(17, COLOR_SECTION)
	detail.add_child(_status)

## A faixa do cinto (só na aba Consumíveis) e as dicas de teclas embaixo dela.
func _build_belt() -> void:
	_belt_box = Control.new()
	_belt_box.position = Vector2(GRID_RECT.position.x, 458)
	_belt_box.size = Vector2(GRID_RECT.size.x, 62)
	_belt_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_belt_box)
	var title := _label(Lang.t("Cinto"), 20, COLOR_SUB)
	title.position = Vector2(0, 16)
	_belt_box.add_child(title)
	for i in PlayerBelt.MAX_SLOTS:
		var slot := Panel.new()
		slot.position = Vector2(70 + i * 70, 0)
		slot.size = Vector2(60, 60)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.clip_contents = true
		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.position = Vector2(8, 8)
		icon.size = Vector2(44, 44)
		slot.add_child(icon)
		var badge := _badge()
		badge.position = Vector2(2, 38)
		badge.size = Vector2(54, 20)
		slot.add_child(badge)
		_belt_box.add_child(slot)
		_belt_slots.append(slot)
	_hint_use = ActionPrompt.with_text([&"interact"], Lang.t("Equipar / tirar do cinto"), 24.0, 16, COLOR_SUB, [&"jump"])
	_hint_use.position = Vector2(GRID_RECT.position.x, 530)
	add_child(_hint_use)
	var pick := HBoxContainer.new()
	pick.add_theme_constant_override("separation", 22)
	pick.add_child(ActionPrompt.with_text([&"move_left", &"move_right"], Lang.t("Escolher o espaço"), 24.0, 16, COLOR_SECTION))
	pick.add_child(ActionPrompt.with_text([&"interact"], Lang.t("Trocar"), 24.0, 16, COLOR_SECTION, [&"jump"]))
	pick.add_child(ActionPrompt.with_text([&"ui_cancel"], Lang.t("Cancelar"), 24.0, 16, COLOR_SECTION, [&"pause"]))
	pick.position = Vector2(GRID_RECT.position.x, 530)
	add_child(pick)
	_hint_pick = pick

## Monta a aba com o que o player tem agora e mostra a tela.
func open(player: Player, new_tab: int = TAB_CONSUMABLES) -> void:
	_player = player
	tab = new_tab
	picking = ""
	_build()
	visible = true
	_focus(0)

func close() -> void:
	picking = ""
	visible = false
	closed.emit()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if not picking.is_empty():
		_pick_input(event)
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		close()
	elif _is_confirm(event):
		var index := _rows.find(get_viewport().gui_get_focus_owner())
		if index >= 0:
			get_viewport().set_input_as_handled()
			activate(index)
	else:
		_move_with_wasd(event)

## WASD andam na grade como as setas (ui_* só tem setas e direcional).
func _move_with_wasd(event: InputEvent) -> void:
	var sides := {&"move_left": SIDE_LEFT, &"move_right": SIDE_RIGHT, &"move_up": SIDE_TOP, &"move_down": SIDE_BOTTOM}
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null:
		return
	for action: StringName in sides:
		if event.is_action_pressed(action):
			var next := focused.find_valid_focus_neighbor(sides[action])
			if next != null:
				get_viewport().set_input_as_handled()
				next.grab_focus()
			return

func _is_confirm(event: InputEvent) -> bool:
	for action in CONFIRM_ACTIONS:
		if event.is_action_pressed(action) and not (action == &"attack" and event is InputEventJoypadButton):
			return true
	return false

# --- Equipar (aba Consumíveis) ---

## Confirmar na célula `index` (também usado pelos testes): equipa ou tira do cinto.
func activate(index: int) -> void:
	if tab != TAB_CONSUMABLES or index < 0 or index >= _entries.size():
		return
	var belt := _player.belt
	var id: String = _entries[index]["id"]
	if belt.is_equipped(id):
		belt.unequip(id)
		AudioManager.play(&"ui_back")
	elif belt.free_slot() >= 0:
		belt.equip(id, belt.free_slot())
		AudioManager.play(&"ui_confirm")
	else:
		_start_pick(id, index)
		return
	_refresh(index)

func _start_pick(id: String, index: int) -> void:
	picking = id
	pick_slot = 0
	_pick_return = index
	get_viewport().gui_release_focus()
	AudioManager.play(&"ui_open")
	_update_belt()

func _pick_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		return # a tela fecha tudo
	if event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		move_pick(-1)
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		move_pick(1)
	elif _is_confirm(event) or event.is_action_pressed("ui_accept"):
		finish_pick(true)
	elif event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		finish_pick(false)
	else:
		if event.is_pressed() and not event.is_echo():
			get_viewport().set_input_as_handled() # nada de trocar de aba no meio da escolha
		return
	get_viewport().set_input_as_handled()

func move_pick(step: int) -> void:
	pick_slot = posmod(pick_slot + step, PlayerBelt.MAX_SLOTS)
	AudioManager.play(&"ui_move")
	_update_belt()

## Termina a escolha do espaço: `confirm` põe o item no espaço escolhido; senão cancela.
func finish_pick(confirm: bool) -> void:
	if picking.is_empty():
		return
	if confirm:
		_player.belt.equip(picking, pick_slot)
		AudioManager.play(&"ui_confirm")
	else:
		AudioManager.play(&"ui_back")
	picking = ""
	_refresh(_pick_return)

## Remonta a grade (quantidades e marcas mudaram) e devolve o foco à mesma célula, sem tique.
func _refresh(index: int) -> void:
	_build()
	_quiet = true
	_focus(index)
	_quiet = false

# --- Grade ---

func _build() -> void:
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	_rows.clear()
	_entries = _collect()
	for entry in _entries:
		_add_cell(entry)
	_empty.text = EMPTY_TEXT.get(tab, "")
	_empty.visible = _entries.is_empty()
	_eco.text = Lang.t("Eco  %d") % (_player.eco if _player != null else 0)
	var consumables := tab == TAB_CONSUMABLES
	_belt_box.visible = consumables
	_hint_use.visible = consumables and picking.is_empty()
	_hint_pick.visible = consumables and not picking.is_empty()
	_update_belt()
	if _entries.is_empty():
		_show({})

func _collect() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	if _player == null:
		return list
	match tab:
		TAB_CONSUMABLES:
			for item in ItemCatalog.all([ItemData.Category.CONSUMABLE]):
				if item.id == PlayerBelt.AMBER or Inventory.count(item.id) > 0 or _player.belt.is_equipped(item.id):
					list.append(_consumable_entry(item))
		TAB_MEMORIES:
			for id in _player.memories.known:
				var data := MemoryCatalog.find(id)
				if data != null:
					list.append(_memory_entry(data))
		TAB_OBJECTS:
			for item in Inventory.items([ItemData.Category.KEY, ItemData.Category.MATERIAL]):
				var n := Inventory.count(item.id)
				var is_key := item.category == ItemData.Category.KEY
				list.append(_entry(item, "" if is_key else "×%d" % n, Lang.t("Objeto") if is_key else Lang.t("Material · ×%d") % n))
			if _player.memories.extra_slots > 0:
				var fragment := ItemCatalog.find("fragmento_de_memoria")
				var n: int = _player.memories.extra_slots
				list.append(_entry(fragment, "×%d" % n, Lang.t("Recurso · ×%d") % n))
			# um espaço para cada Último Eco: quem ele foi e a frase dele
			for echo_id in _player.stats.last_echoes:
				var entry := _entry(ItemCatalog.find("ultimo_eco"), "", Lang.t("Último Eco · +%d de vida") % PlayerStats.HP_PER_ECHO)
				entry["id"] = "ultimo_eco:" + echo_id
				entry["title"] = LastEchoes.who(echo_id)
				entry["lore"] = LastEchoes.words(echo_id)
				list.append(entry)
		TAB_ABILITIES:
			for id in _player.abilities.to_list():
				var item := ItemCatalog.find(id)
				# só habilidades de verdade (a Chave do Elevador também é liberada como "habilidade" para o
				# painel do elevador, mas aparece em Objetos)
				if item != null and item.category == ItemData.Category.ABILITY:
					list.append(_entry(item, "", Lang.t("Habilidade")))
		TAB_FALLEN:
			for id: String in FallenMemories.ALL:
				if FallenMemories.is_met(id):
					list.append(_fallen_entry(id))
	return list

func _entry(item: ItemData, badge: String, kind: String) -> Dictionary:
	return {"id": item.id, "title": item.display_name, "icon": item.icon, "badge": badge, "kind": kind,
		"desc": item.description, "lore": item.lore, "status": "", "marked": false, "dim": false}

func _consumable_entry(item: ItemData) -> Dictionary:
	var belt := _player.belt
	var n := belt.count(item.id)
	var entry: Dictionary
	if item.id == PlayerBelt.AMBER:
		var most := _player.amber.max_shards
		entry = _entry(item, "%d/%d" % [n, most], Lang.t("Consumível · %d/%d lascas") % [n, most])
	else:
		entry = _entry(item, str(n), Lang.t("Consumível · %d/%d") % [n, item.max_carry] if item.max_carry > 0 else Lang.t("Consumível · %d") % n)
		entry["dim"] = n <= 0
	var slot := belt.slot_of(item.id)
	entry["marked"] = slot >= 0
	entry["status"] = Lang.t("No cinto (espaço %d).") % (slot + 1) if slot >= 0 else Lang.t("Fora do cinto.")
	return entry

func _memory_entry(data: MemoryData) -> Dictionary:
	var equipped := _player.memories.is_equipped(data.id)
	var kind := Lang.t("Magia") if data.kind == MemoryData.Kind.SPELL else Lang.t("Relíquia")
	return {"id": data.id, "title": data.display_name, "icon": data.icon, "badge": "",
		"kind": kind + (Lang.t(" · equipada") if equipped else ""), "desc": data.description, "lore": data.lore,
		"status": Lang.t("As memórias se trocam numa Âncora."), "marked": equipped, "dim": false}

## Um Vestígio: antes da lembrança, só a figura, o nome, a área e o objetivo. A misericórdia abre a 1ª frase e a
## 1ª dica; o objetivo, as segundas.
func _fallen_entry(id: String) -> Dictionary:
	var info: Dictionary = FallenMemories.ALL[id]
	var heard := FallenMemories.is_heard(id)
	var done := FallenMemories.is_goal_done(id)
	var step := FallenMemories.progress(id)
	var tips := PackedStringArray()
	var words := PackedStringArray()
	var todo := PackedStringArray()
	if heard:
		tips.append(Lang.t(info["tip"]))
		words.append(Lang.t(info["words"]))
	else:
		todo.append(Lang.t("Dê o golpe de misericórdia para ouvir quem ele foi."))
	if done:
		tips.append(Lang.t(info["tip2"]))
		words.append(Lang.t(info["words2"]))
	else:
		todo.append("%s  %d/%d" % [Lang.t(info["goal"]["text"]), step.x, step.y])
	return {"id": id, "title": info["name"], "icon": FallenMemories.portrait(id),
		"badge": "" if done else "%d/%d" % [step.x, step.y], "kind": FallenMemories.area_name(id),
		"desc": "\n".join(tips), "lore": "”\n“".join(words), "status": "\n".join(todo),
		"marked": heard and done, "dim": false}

func _add_cell(entry: Dictionary) -> void:
	var button := Button.new()
	button.custom_minimum_size = Vector2(CELL, CELL)
	button.clip_contents = true
	var normal := _cell_style(COLOR_CELL, COLOR_FRAME, 2)
	for state in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, normal)
	var focus := _cell_style(Color(0, 0, 0, 0), COLOR_SECTION, 3)
	(focus as StyleBoxFlat).draw_center = false
	button.add_theme_stylebox_override("focus", focus)
	var icon := TextureRect.new()
	icon.name = "Icon"
	# expand_mode antes do tamanho: senão o TextureRect fica do tamanho da imagem (ícones grandes vazavam)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = entry["icon"]
	icon.position = Vector2.ONE * (CELL - ICON) / 2.0
	icon.size = Vector2(ICON, ICON)
	icon.pivot_offset = icon.size / 2.0
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if entry["dim"]:
		icon.modulate = DIM
	button.add_child(icon)
	if not str(entry["badge"]).is_empty():
		var badge := _badge()
		badge.text = entry["badge"]
		badge.position = Vector2(4, CELL - 24)
		badge.size = Vector2(CELL - 10, 20)
		button.add_child(badge)
	if entry["marked"]:
		var mark := ColorRect.new()
		mark.color = COLOR_SECTION
		mark.position = Vector2(7, 7)
		mark.size = Vector2(7, 7)
		mark.rotation = PI / 4.0
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(mark)
	var index := _rows.size()
	button.mouse_entered.connect(button.grab_focus)
	button.focus_entered.connect(_on_cell_focus.bind(index))
	button.focus_exited.connect(_scale_icon.bind(icon, 1.0))
	button.pressed.connect(activate.bind(index))
	_grid.add_child(button)
	_rows.append(button)

func _on_cell_focus(index: int) -> void:
	_show(_entries[index])
	_scale_icon(_rows[index].get_node("Icon") as Control, FOCUS_SCALE)
	if not _quiet:
		AudioManager.play(&"ui_move")
	_update_belt()

func _scale_icon(icon: Control, to: float) -> void:
	if not is_instance_valid(icon):
		return
	var tween := icon.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(icon, "scale", Vector2.ONE * to, 0.12)

func _focus(index: int) -> void:
	if _rows.is_empty():
		_back.grab_focus()
	else:
		_rows[clampi(index, 0, _rows.size() - 1)].grab_focus()

func _show(entry: Dictionary) -> void:
	_icon.texture = entry.get("icon")
	_name.text = entry.get("title", "")
	_kind.text = entry.get("kind", "")
	_desc.text = entry.get("desc", "")
	var lore: String = entry.get("lore", "")
	_lore.text = "“%s”" % Lang.t(lore) if not lore.is_empty() else ""
	_status.text = entry.get("status", "")

## A faixa do cinto: ícone e quantidade de cada espaço; acende o espaço do item selecionado ou,
## escolhendo onde pôr um item (cinto cheio), o espaço escolhido.
func _update_belt() -> void:
	if _player == null or not _belt_box.visible:
		return
	_hint_use.visible = picking.is_empty()
	_hint_pick.visible = not picking.is_empty()
	var selected_id := ""
	var focused := _rows.find(get_viewport().gui_get_focus_owner())
	if focused >= 0:
		selected_id = _entries[focused]["id"]
	var belt := _player.belt
	for i in _belt_slots.size():
		var slot := _belt_slots[i]
		var id: String = belt.equipped[i]
		var item := ItemCatalog.find(id) if id != PlayerBelt.EMPTY else null
		var icon := slot.get_node("Icon") as TextureRect
		var badge := slot.get_node("Badge") as Label
		icon.texture = item.icon if item != null else null
		var n := belt.count(id) if item != null else 0
		icon.modulate = DIM if item != null and n <= 0 and id != PlayerBelt.AMBER else Color.WHITE
		badge.text = str(n) if item != null else ""
		var frame := COLOR_FRAME
		var width := 2
		if not picking.is_empty():
			frame = COLOR_SECTION if i == pick_slot else COLOR_FRAME.darkened(0.2)
			width = 3 if i == pick_slot else 2
		elif not selected_id.is_empty() and id == selected_id:
			frame = COLOR_SECTION
		slot.add_theme_stylebox_override("panel", _cell_style(COLOR_CELL, frame, width))
	_belt_box.modulate = Color(1.15, 1.15, 1.15) if not picking.is_empty() else Color.WHITE

# --- Peças ---

func _cell_style(bg: Color, border: Color, width: int) -> StyleBox:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(4)
	return style

func _add_frame(rect: Rect2) -> void:
	var frame := Panel.new()
	frame.position = rect.position
	frame.size = rect.size
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := _cell_style(Color(0.03, 0.03, 0.045, 0.55), Color(0.3, 0.28, 0.24, 0.55), 1) as StyleBoxFlat
	style.set_corner_radius_all(6)
	frame.add_theme_stylebox_override("panel", style)
	add_child(frame)

func _badge() -> Label:
	var badge := _label("", 15, COLOR_TEXT)
	badge.name = "Badge"
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	badge.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.03))
	badge.add_theme_constant_override("outline_size", 5)
	return badge

func _wrapped(font_size: int, color: Color) -> Label:
	var label := _label("", font_size, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(DETAIL_RECT.size.x, 0)
	return label

func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
