extends Control
class_name MemoryPanel

## Tela de Memórias, dentro do menu da Âncora de Eco (GDD 7.5).
## Lista as magias e relíquias conhecidas; Enter/clique equipa ou desequipa (se couber nos
## espaços e o requisito de atributo for atendido). À direita, os detalhes da selecionada.
## Se faltar só 1 espaço, um segundo aperto força (Sobrecarga: PlayerMemories.OVERLOAD_*), sem o jogo ensinar antes.
## A troca vale na hora e o jogo salva. "Voltar" (ou Esc, tratado pelo RestMenu) emite back.

signal back

const COLOR_TEXT: Color = Color(0.86, 0.82, 0.7)
const COLOR_FOCUS: Color = Color(1.0, 0.97, 0.88)
const COLOR_SECTION: Color = Color(0.55, 0.95, 0.9)
const COLOR_EQUIPPED: Color = Color(0.45, 0.9, 0.85)
const COLOR_EMPTY: Color = Color(0.4, 0.38, 0.34)
const COLOR_WARN: Color = Color(0.9, 0.5, 0.4)
const COLOR_OVERLOAD: Color = Color(1.0, 0.52, 0.2)

@onready var pips: HBoxContainer = $Header/Pips
@onready var slots_label: Label = $Header/SlotsLabel
@onready var list: VBoxContainer = $Columns/Scroll/List # rola com o foco quando há muitas memórias
@onready var icon_rect: TextureRect = $Columns/Detail/Head/Icon
@onready var name_label: Label = $Columns/Detail/Head/Titles/Name
@onready var kind_label: Label = $Columns/Detail/Head/Titles/Kind
@onready var numbers_label: Label = $Columns/Detail/Numbers
@onready var description_label: Label = $Columns/Detail/Description
@onready var lore_label: Label = $Columns/Detail/Lore
@onready var status_label: Label = $Columns/Detail/Status
@onready var hint_label: Label = $Hint
@onready var back_button: Button = $BackButton

var _player: Player = null
## id -> Button da linha.
var _rows: Dictionary = {}
var _selected: String = ""
## Mostrando um aviso (ex.: "Sem espaço de memória") até mudar de linha.
var _warning: bool = false
## Memória que espera o segundo aperto da Sobrecarga ("" = nenhuma).
var _forcing: String = ""

func _ready() -> void:
	MenuButtons.setup([back_button])
	back_button.pressed.connect(back.emit)

func open(player: Player) -> void:
	_player = player
	_build_rows()
	_refresh()
	var first: Button = _rows[_player.memories.known[0]] if not _player.memories.known.is_empty() else back_button
	first.grab_focus()

# --- Lista ---

func _build_rows() -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	_rows.clear()
	_add_section(Lang.t("Magias"), MemoryData.Kind.SPELL)
	_add_section(Lang.t("Relíquias"), MemoryData.Kind.RELIC)

func _add_section(title: String, kind: MemoryData.Kind) -> void:
	var header := _label(title, 20, COLOR_SECTION)
	list.add_child(header)
	var any := false
	for id in _player.memories.known:
		var data := MemoryCatalog.find(id)
		if data == null or data.kind != kind:
			continue
		any = true
		list.add_child(_make_row(data))
	if not any:
		list.add_child(_label("   (nenhuma)", 18, COLOR_EMPTY))

## Linha: ícone · marca de equipada · nome · espaços que ocupa (losangos).
func _make_row(data: MemoryData) -> Button:
	var button := Button.new()
	button.name = data.id
	button.custom_minimum_size = Vector2(380, 40)
	button.add_theme_stylebox_override("normal", MenuButtons.compact_style(self, "normal"))
	button.add_theme_stylebox_override("hover", MenuButtons.compact_style(self, "hover"))
	button.add_theme_stylebox_override("pressed", MenuButtons.compact_style(self, "hover"))
	var inner := HBoxContainer.new()
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = 14
	inner.offset_right = -14
	inner.add_theme_constant_override("separation", 10)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(inner)
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = data.icon
	icon.custom_minimum_size = Vector2(30, 30)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(icon)
	var mark := _pip(true)
	mark.name = "Mark"
	inner.add_child(mark)
	var name_text := _label(data.display_name, 20, COLOR_TEXT)
	name_text.name = "Name"
	name_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_child(name_text)
	var cost := HBoxContainer.new()
	cost.name = "Cost"
	cost.add_theme_constant_override("separation", 3)
	cost.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in data.slot_cost:
		cost.add_child(_pip(false, 8))
	inner.add_child(cost)

	button.pressed.connect(_toggle.bind(data.id))
	button.mouse_entered.connect(button.grab_focus)
	button.focus_entered.connect(_select.bind(data.id))
	button.focus_exited.connect(_refresh)
	_rows[data.id] = button
	return button

# --- Ações ---

func _select(id: String) -> void:
	_selected = id
	_warning = false
	_forcing = ""
	_refresh()

func _toggle(id: String) -> void:
	var memories := _player.memories
	if memories.is_equipped(id):
		memories.unequip(id)
	else:
		var reason := memories.equip_block_reason(id)
		if reason != "" and not memories.can_overload(id):
			_warn(reason)
			return
		if reason != "" and _forcing != id:
			_forcing = id
			_warn(Lang.t("O eco não cabe em você. Todo golpe vai doer mais. Aperte de novo para forçar."))
			return
		memories.equip(id, true)
		if memories.is_overloaded():
			AudioManager.play(&"abertura_rachadura")
	_warning = false
	_forcing = ""
	GameManager.save_progress()
	_refresh()
	_pulse(_rows[id])

func _warn(text: String) -> void:
	_warning = true
	status_label.text = text
	status_label.add_theme_color_override("font_color", COLOR_WARN)
	status_label.modulate.a = 1.0
	var shake := create_tween()
	var x := status_label.position.x
	for offset in [6.0, -5.0, 3.0, 0.0]:
		shake.tween_property(status_label, "position:x", x + offset, 0.04)

func _pulse(button: Button) -> void:
	button.modulate = Color(1.5, 1.6, 1.6)
	create_tween().tween_property(button, "modulate", Color.WHITE, 0.25)

# --- Mostrar ---

func _refresh() -> void:
	if _player == null:
		return
	var memories := _player.memories
	var used := memories.used_slots()
	var total := memories.capacity()
	for child in pips.get_children():
		pips.remove_child(child)
		child.queue_free()
	for i in total:
		pips.add_child(_pip(i < used, 14))
	for i in used - total: # Sobrecarga: o espaço que não existe, rachado
		pips.add_child(_cracked_pip(14))
	slots_label.text = "%d/%d" % [used, total]
	if memories.is_overloaded():
		slots_label.text += "  ·  " + Lang.t("+50% de dano recebido")
		slots_label.add_theme_color_override("font_color", COLOR_OVERLOAD)
	else:
		slots_label.remove_theme_color_override("font_color")

	for id: String in _rows:
		var button := _rows[id] as Button
		var equipped := memories.is_equipped(id)
		var focused := button.has_focus()
		var mark := button.find_child("Mark", true, false) as Panel
		mark.modulate.a = 1.0 if equipped else 0.0
		(button.find_child("Icon", true, false) as TextureRect).modulate = \
			Color.WHITE if equipped else Color(0.6, 0.6, 0.6)
		# losangos do custo cheios quando equipada
		for pip: Panel in button.find_child("Cost", true, false).get_children():
			_set_pip_filled(pip, equipped)
		var data := MemoryCatalog.find(id)
		var color := COLOR_EQUIPPED if equipped else COLOR_TEXT
		if not data.meets_requirements(_player.stats):
			color = COLOR_EMPTY # requisito de atributo não atendido
		if focused:
			color = COLOR_FOCUS
		(button.find_child("Name", true, false) as Label).add_theme_color_override("font_color", color)

	_show_detail(MemoryCatalog.find(_selected) if _selected != "" else null)
	var spells := memories.equipped_spells()
	var names: Array[String] = []
	for spell in spells:
		names.append(Lang.t(spell.display_name))
	hint_label.text = Lang.t("Magias prontas: %s%s") % [
		" → ".join(names) if not names.is_empty() else Lang.t("nenhuma"),
		Lang.t("  (R troca em combate)") if spells.size() > 1 else ""]

func _show_detail(data: MemoryData) -> void:
	icon_rect.texture = data.icon if data != null else null
	if data == null:
		name_label.text = ""
		kind_label.text = ""
		numbers_label.text = ""
		description_label.text = ""
		lore_label.text = ""
		lore_label.visible = false
		return
	name_label.text = data.display_name
	var slots := Lang.t("1 espaço") if data.slot_cost == 1 else Lang.t("%d espaços") % data.slot_cost
	kind_label.text = "%s · %s" % [Lang.t("Magia") if data.kind == MemoryData.Kind.SPELL else Lang.t("Relíquia"), slots]
	var numbers: Array[String] = []
	if data.kind == MemoryData.Kind.SPELL:
		numbers.append(Lang.t("Mana %d · Stamina %d") % [_player.memories.mana_cost(data), roundi(_player.memories.stamina_cost(data))])
		var damage := _spell_damage(data)
		if damage > 0:
			numbers.append(Lang.t("Dano %d") % damage)
		elif data.self_effect == &"regen":
			numbers.append(Lang.t("Cura %d em %d s") % [roundi(data.self_amount), roundi(data.self_duration)])
		elif data.self_effect == &"enchant":
			var sword := CombatCalculator.calculate_physical_damage(_player.stats, _player.weapons.current)
			var bonus := CombatCalculator.calculate_enchant_bonus(_player.stats, sword, data.self_amount, 0,
				data.self_damage_type)
			numbers.append(Lang.t("+%d %s por golpe · %d s") % [bonus,
				Lang.t("sagrado") if data.self_damage_type == Damage.Type.SACRED else Lang.t("mágico"), roundi(data.self_duration)])
	var requirement := data.requirement_text()
	if requirement != "":
		numbers.append(Lang.t("Requer %s") % requirement)
	numbers_label.text = " · ".join(numbers)
	numbers_label.visible = not numbers.is_empty()
	numbers_label.add_theme_color_override("font_color",
		COLOR_TEXT if data.meets_requirements(_player.stats) else COLOR_WARN)
	description_label.text = data.description
	lore_label.text = "“%s”" % Lang.t(data.lore) if not data.lore.is_empty() else ""
	lore_label.visible = not data.lore.is_empty()
	if not _warning:
		status_label.add_theme_color_override("font_color", COLOR_EQUIPPED)
		status_label.text = Lang.t("Equipada  ·  Enter: tirar") if _player.memories.is_equipped(data.id) \
			else Lang.t("Enter: equipar")

## Dano com os atributos atuais (lê os exports da cena do projétil).
func _spell_damage(data: MemoryData) -> int:
	if data.spell_scene == null:
		return 0
	var projectile := data.spell_scene.instantiate() as EcoProjectile
	if projectile == null:
		return 0
	var damage := CombatCalculator.calculate_spell_damage(_player.stats, projectile.base_damage,
		projectile.intelligence_scaling, projectile.faith_scaling)
	projectile.free()
	return _player.memories.spell_damage(damage)

# --- Peças ---

func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

## Losango (quadrado girado 45°): cheio = ocupado/equipado, vazio = só a borda.
func _pip(filled: bool, size: float = 10.0) -> Panel:
	var holder := Panel.new()
	holder.custom_minimum_size = Vector2(size, size) * 1.42
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var diamond := Panel.new()
	diamond.size = Vector2(size, size)
	diamond.position = (holder.custom_minimum_size - diamond.size) / 2.0
	diamond.pivot_offset = diamond.size / 2.0
	diamond.rotation = PI / 4.0
	diamond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_EQUIPPED if filled else Color(0, 0, 0, 0.3)
	style.border_color = Color(0.75, 0.66, 0.42)
	style.set_border_width_all(1)
	diamond.add_theme_stylebox_override("panel", style)
	diamond.name = "Diamond"
	holder.add_child(diamond)
	return holder

## Losango laranja partido ao meio: o espaço além do limite.
func _cracked_pip(size: float) -> Panel:
	var holder := _pip(true, size)
	holder.name = "Overload"
	var diamond := holder.get_node("Diamond") as Panel
	var style := diamond.get_theme_stylebox("panel") as StyleBoxFlat
	style.bg_color = COLOR_OVERLOAD
	style.border_color = COLOR_OVERLOAD.lightened(0.3)
	var crack := Line2D.new()
	crack.width = 2.0
	crack.default_color = Color(0.08, 0.05, 0.04)
	for point: Vector2 in [Vector2(0.0, 0.15), Vector2(0.4, 0.35), Vector2(0.35, 0.6), Vector2(0.75, 0.7), Vector2(1.0, 1.0)]:
		crack.add_point(point * size)
	diamond.add_child(crack)
	return holder

func _set_pip_filled(holder: Panel, filled: bool) -> void:
	var style := holder.get_node("Diamond").get_theme_stylebox("panel") as StyleBoxFlat
	style.bg_color = COLOR_EQUIPPED if filled else Color(0, 0, 0, 0.3)
