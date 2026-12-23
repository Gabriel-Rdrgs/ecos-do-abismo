extends CanvasLayer
class_name RestMenu

## Menu da Âncora de Eco. Abre quando o player descansa com E (o Checkpoint chama
## o grupo "rest_menu"). Pausa o jogo enquanto está aberto.
## Tela principal: Subir de nível · Memórias · Arma · Queimar âmbar (só com Âmbar de Colosso na bolsa) · Levantar.
## Queimar âmbar: o menu some, o âmbar voa do player para a chama da Âncora e queima (AmberOffering);
## vira +1 Lasca de Âmbar máxima, o letreiro aparece e o menu volta.
## Memórias: equipar magias e relíquias (MemoryPanel, cena própria).
## Arma: trocar a forma da arma (WeaponPanel; botão e tela criados em código, a cena não muda). A troca de
## arma só acontece aqui.
## Painel de nível: escolha os pontos (↑↓ escolhe o atributo, ←→ ou −/+ muda),
## veja o custo e os efeitos, e Confirme. Só ao confirmar o Eco é gasto.
## Esc volta do painel para a tela principal; na tela principal, levanta.
## Entradas e saídas são animadas (Tweens; rodam com o jogo pausado porque este nó é Always).
## show_banner(texto, subtítulo): letreiro grande no meio da tela (ex.: "Âncora de Eco desperta",
## "Nova memória: …"). Fica neste nó porque já está em toda fase (grupo "rest_menu").

## Fechou (depois da animação de saída): a Âncora manda o player levantar.
signal closed

const MAX_STAT: int = 99
const SPELL_BASE_DAMAGE: int = 35 # mesmo base_damage do eco_projectile
const SPELL_INT_SCALING: float = 0.7
const COLOR_TEXT: Color = Color(0.86, 0.82, 0.7)
const COLOR_FOCUS: Color = Color(0.55, 0.95, 0.9)
const COLOR_UP: Color = Color(0.55, 0.95, 0.9)
const COLOR_WARN: Color = Color(0.9, 0.5, 0.4)
const OPEN_TIME: float = 0.45
const CLOSE_TIME: float = 0.25
const BANNER_FADE: float = 0.4
const BANNER_HOLD: float = 0.8
const OFFERING: Script = preload("res://scripts/vfx/amber_offering.gd")

@onready var root: Control = $Root
@onready var title: Label = $Root/Title
@onready var banner: Control = $Banner
@onready var banner_text: Label = $Banner/Text
@onready var banner_sub: Label = $Banner/Sub
@onready var memory_panel: MemoryPanel = $Root/MemoryPanel
@onready var main_menu: VBoxContainer = $Root/Main
@onready var level_button: Button = $Root/Main/LevelButton
@onready var memory_button: Button = $Root/Main/MemoryButton
@onready var offer_button: Button = $Root/Main/OfferButton
@onready var leave_button: Button = $Root/Main/LeaveButton
@onready var level_panel: Control = $Root/LevelPanel
@onready var level_label: Label = $Root/LevelPanel/Header/LevelLabel
@onready var eco_label: Label = $Root/LevelPanel/Header/EcoLabel
@onready var cost_label: Label = $Root/LevelPanel/Header/CostLabel
@onready var stats_box: VBoxContainer = $Root/LevelPanel/Columns/Stats
@onready var effects_grid: GridContainer = $Root/LevelPanel/Columns/Effects/EffectsGrid
@onready var hint_label: Label = $Root/LevelPanel/Hint
@onready var confirm_button: Button = $Root/LevelPanel/Buttons/ConfirmButton
@onready var back_button: Button = $Root/LevelPanel/Buttons/BackButton

var _player: Player = null
## Pontos escolhidos mas ainda não confirmados: { "vigor": 2, ... }.
var _pending: Dictionary = {}
## Por atributo: { "button", "value", "minus", "plus" }.
var _rows: Dictionary = {}
## Por efeito: o Label do valor.
var _effect_values: Dictionary = {}
var _closing: bool = false
## Onde fica a chama da Âncora aberta (o âmbar queima ali).
var _flame_point: Vector2 = Vector2.INF
## Posições originais (as animações partem de um deslocamento e voltam para elas).
var _title_y: float
var _main_y: float
## "Arma" (logo abaixo de Memórias) e a tela dela.
var weapon_button: Button
var weapon_panel: WeaponPanel

func _ready() -> void:
	root.visible = false
	banner.visible = false
	_title_y = title.position.y
	_main_y = main_menu.position.y
	_use_lining_numbers()
	_build_stat_rows()
	_build_effect_rows()
	_build_weapon_entry()
	MenuButtons.setup([level_button, memory_button, weapon_button, offer_button, leave_button, confirm_button,
		back_button])
	offer_button.pressed.connect(_on_offer_pressed)
	level_button.pressed.connect(_show_level_panel)
	memory_button.pressed.connect(_show_memory_panel)
	memory_panel.back.connect(_show_main)
	weapon_button.pressed.connect(_show_weapon_panel)
	weapon_panel.back.connect(_show_main)
	leave_button.pressed.connect(close)
	confirm_button.pressed.connect(_on_confirm_pressed)
	back_button.pressed.connect(_show_main)

func _unhandled_input(event: InputEvent) -> void:
	if not root.visible or _closing:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		if level_panel.visible or memory_panel.visible or weapon_panel.visible:
			_show_main()
		else:
			close()

## flame_point: posição (no mundo) da chama da Âncora, para o âmbar queimar ali.
func open(player: Player, flame_point := Vector2.INF) -> void:
	_player = player
	_flame_point = flame_point
	_closing = false
	root.visible = true
	get_tree().paused = true
	_show_main()
	_animate_open()

## Sai com a tela sumindo; só no fim despausa e emite closed.
func close() -> void:
	if not root.visible or _closing:
		return
	_closing = true
	var tween := create_tween()
	tween.tween_property(root, "modulate:a", 0.0, CLOSE_TIME)
	tween.tween_callback(_finish_close)

func _finish_close() -> void:
	_closing = false
	root.visible = false
	level_panel.visible = false
	memory_panel.visible = false
	weapon_panel.visible = false
	get_tree().paused = false
	closed.emit()

## Aberto ou fechando (ainda na tela).
func is_open() -> bool:
	return root.visible

## Letreiro no meio da tela: surge, fica um pouco e some. Não pausa o jogo.
func show_banner(text: String, subtitle: String = "") -> void:
	banner_text.text = text
	banner_sub.text = subtitle
	banner.visible = true
	banner.modulate.a = 0.0
	banner_text.pivot_offset = banner_text.size / 2.0
	banner_text.scale = Vector2.ONE * 1.12
	var tween := create_tween()
	tween.set_parallel()
	tween.tween_property(banner, "modulate:a", 1.0, BANNER_FADE)
	tween.tween_property(banner_text, "scale", Vector2.ONE, BANNER_FADE + BANNER_HOLD) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	# O passo paralelo dura o mais longo (o encolher: surgir + segurar); depois some.
	tween.set_parallel(false)
	tween.tween_property(banner, "modulate:a", 0.0, BANNER_FADE)
	tween.tween_callback(banner.hide)

## Entrada: a tela escurece, o título desce e os botões sobem um a um.
func _animate_open() -> void:
	root.modulate.a = 0.0
	title.position.y = _title_y - 18.0
	main_menu.position.y = _main_y + 24.0
	var buttons := [level_button, memory_button, weapon_button, leave_button]
	for button: Button in buttons:
		button.modulate.a = 0.0
	var tween := create_tween().set_parallel()
	tween.tween_property(root, "modulate:a", 1.0, OPEN_TIME * 0.7)
	tween.tween_property(title, "position:y", _title_y, OPEN_TIME) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(main_menu, "position:y", _main_y, OPEN_TIME) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_delay(0.1)
	for i in buttons.size():
		tween.tween_property(buttons[i], "modulate:a", 1.0, 0.25).set_delay(0.15 + i * 0.08)

## Troca de tela (principal <-> nível) com um fade curto.
func _fade_in(control: Control) -> void:
	control.modulate.a = 0.0
	create_tween().tween_property(control, "modulate:a", 1.0, 0.2)

# --- Telas ---

func _show_main() -> void:
	var from := level_button
	if memory_panel.visible:
		from = memory_button
	elif weapon_panel.visible:
		from = weapon_button
	_pending.clear()
	level_panel.visible = false
	memory_panel.visible = false
	weapon_panel.visible = false
	main_menu.visible = true
	_update_offer_button()
	_fade_in(main_menu)
	from.grab_focus()

## Botão "Arma" (cópia do de Memórias, logo abaixo dele) e a tela, criados aqui para não mexer na cena.
func _build_weapon_entry() -> void:
	weapon_button = memory_button.duplicate() as Button
	weapon_button.name = "WeaponButton"
	weapon_button.text = Lang.t("Arma")
	main_menu.add_child(weapon_button)
	main_menu.move_child(weapon_button, memory_button.get_index() + 1)
	weapon_panel = WeaponPanel.new()
	weapon_panel.name = "WeaponPanel"
	weapon_panel.visible = false
	root.add_child(weapon_panel)
	root.move_child(weapon_panel, memory_panel.get_index() + 1)

func _show_weapon_panel() -> void:
	main_menu.visible = false
	weapon_panel.visible = true
	_fade_in(weapon_panel)
	weapon_panel.open(_player)

## "Queimar âmbar (2)": só aparece com Âmbar de Colosso na bolsa.
func _update_offer_button() -> void:
	var raw := _player.amber.raw if _player != null else 0
	offer_button.visible = raw > 0
	offer_button.text = Lang.t("Queimar âmbar") if raw <= 1 else Lang.t("Queimar âmbar (%d)") % raw

func _on_offer_pressed() -> void:
	if _player == null or _player.amber.raw <= 0 or _closing:
		return
	_closing = true # sem outros botões enquanto queima
	var hide_menu := create_tween()
	hide_menu.tween_property(root, "modulate:a", 0.0, 0.25)
	var flame := _flame_point if _flame_point != Vector2.INF else _player.global_position + Vector2(40, -40)
	var offering: Node2D = OFFERING.new()
	_player.get_parent().add_child(offering)
	offering.call("play", _player.global_position + Vector2(0, -20), flame)
	offering.connect("burned", _on_amber_burned)
	offering.connect("finished", _on_offering_finished)

## O âmbar pegou fogo na chama: aqui ele vira a lasca (a HUD pulsa).
func _on_amber_burned() -> void:
	_player.amber.offer()
	_player.amber.refill()
	show_banner(Lang.t("O âmbar queima na Âncora"), Lang.t("+1 Lasca de Âmbar"))

func _on_offering_finished() -> void:
	_closing = false
	GameManager.save_progress()
	_update_offer_button()
	var show_menu := create_tween()
	show_menu.tween_property(root, "modulate:a", 1.0, 0.3)
	(offer_button if offer_button.visible else level_button).grab_focus()

func _show_memory_panel() -> void:
	main_menu.visible = false
	memory_panel.visible = true
	_fade_in(memory_panel)
	memory_panel.open(_player)

func _show_level_panel() -> void:
	_pending.clear()
	main_menu.visible = false
	level_panel.visible = true
	_fade_in(level_panel)
	_refresh()
	(_rows[Leveling.STAT_KEYS[0]]["button"] as Button).grab_focus()

## Gasta o Eco, aplica os pontos e salva (subir de nível é progresso permanente).
func _on_confirm_pressed() -> void:
	if Leveling.apply(_player, _pending):
		GameManager.save_progress()
	_pending.clear()
	_refresh()

# --- Pontos ---

func _points() -> int:
	return Leveling.points_in(_pending)

func _change(key: String, delta: int) -> void:
	if delta > 0 and not _can_add(key):
		return
	if delta < 0 and int(_pending.get(key, 0)) <= 0:
		return
	_pending[key] = int(_pending.get(key, 0)) + delta
	_refresh()

func _can_add(key: String) -> bool:
	if int(_player.stats.get(key)) + int(_pending.get(key, 0)) >= MAX_STAT:
		return false
	return _player.eco >= Leveling.total_cost(_player.stats.level, _points() + 1)

## Atributos como ficarão se confirmar (cópia: o player só muda no Confirmar).
func _preview_stats() -> PlayerStats:
	var preview := _player.stats.duplicate() as PlayerStats
	for key: String in _pending:
		preview.set(key, int(preview.get(key)) + int(_pending[key]))
	return preview

func _refresh() -> void:
	if _player == null:
		return
	var stats := _player.stats
	var points := _points()
	var price := Leveling.total_cost(stats.level, points)
	var next_cost := Leveling.cost(stats.level + points + 1)

	level_label.text = _arrow(Lang.t("Nível"), stats.level, stats.level + points)
	eco_label.text = _arrow(Lang.t("Eco"), _player.eco, _player.eco - price)
	cost_label.text = Lang.t("Próximo nível: %d") % next_cost
	cost_label.add_theme_color_override("font_color",
		COLOR_TEXT if _player.eco - price >= next_cost else COLOR_WARN)

	for key: String in Leveling.STAT_KEYS:
		var row: Dictionary = _rows[key]
		var added := int(_pending.get(key, 0))
		var value_label := row["value"] as Label
		value_label.text = str(int(stats.get(key)) + added)
		value_label.add_theme_color_override("font_color", COLOR_UP if added > 0 else COLOR_TEXT)
		(row["minus"] as Button).disabled = added <= 0
		(row["plus"] as Button).disabled = not _can_add(key)

	var after := _preview_stats()
	_set_effect("hp", stats.get_max_hp(), after.get_max_hp())
	_set_effect("stamina", stats.get_max_stamina(), after.get_max_stamina())
	_set_effect("mana", stats.get_max_mana(), after.get_max_mana())
	_set_effect("sword", CombatCalculator.calculate_physical_damage(stats, _player.weapons.current),
		CombatCalculator.calculate_physical_damage(after, _player.weapons.current))
	_set_effect("spell",
		CombatCalculator.calculate_spell_damage(stats, SPELL_BASE_DAMAGE, SPELL_INT_SCALING),
		CombatCalculator.calculate_spell_damage(after, SPELL_BASE_DAMAGE, SPELL_INT_SCALING))
	confirm_button.disabled = points == 0

func _arrow(label: String, before: int, after: int) -> String:
	if before == after:
		return "%s %d" % [label, before]
	return "%s %d → %d" % [label, before, after]

func _set_effect(key: String, before: int, after: int) -> void:
	var value_label := _effect_values[key] as Label
	value_label.text = str(before) if before == after else "%d → %d" % [before, after]
	value_label.add_theme_color_override("font_color", COLOR_UP if after > before else COLOR_TEXT)

# --- Montagem das linhas (feita em código para não repetir 6 vezes na cena) ---

func _build_stat_rows() -> void:
	var row_style := MenuButtons.compact_style(root, "normal")
	var row_focus_style := MenuButtons.compact_style(root, "hover")
	for key: String in Leveling.STAT_KEYS:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		stats_box.add_child(line)

		# O botão da linha: recebe o foco (↑↓) e ←→ mudam o valor. Clicar soma 1.
		var button := Button.new()
		button.name = "%sRow" % key.capitalize()
		button.custom_minimum_size = Vector2(300, 40)
		button.add_theme_stylebox_override("normal", row_style)
		button.add_theme_stylebox_override("hover", row_focus_style)
		button.add_theme_stylebox_override("pressed", row_focus_style)
		line.add_child(button)

		var inner := HBoxContainer.new()
		inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inner.offset_left = 18
		inner.offset_right = -18
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(inner)
		var name_label := _label(Leveling.STAT_NAMES[key], 20)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		inner.add_child(name_label)
		var value_label := _label("0", 20)
		value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		inner.add_child(value_label)

		var minus := _small_button("−")
		var plus := _small_button("+")
		line.add_child(minus)
		line.add_child(plus)

		button.pressed.connect(_change.bind(key, 1))
		minus.pressed.connect(_change.bind(key, -1))
		plus.pressed.connect(_change.bind(key, 1))
		button.gui_input.connect(_on_row_input.bind(key, button))
		button.mouse_entered.connect(button.grab_focus)
		button.focus_entered.connect(_on_row_focus.bind(key, name_label, true))
		button.focus_exited.connect(_on_row_focus.bind(key, name_label, false))
		_rows[key] = {"button": button, "value": value_label, "minus": minus, "plus": plus}

func _build_effect_rows() -> void:
	var names := {
		"hp": Lang.t("Vida"), "stamina": Lang.t("Stamina"), "mana": Lang.t("Mana"),
		"sword": Lang.t("Dano da arma"), "spell": Lang.t("Dano do Dardo de Eco"),
	}
	for key: String in names:
		effects_grid.add_child(_label(names[key], 20))
		var value_label := _label("0", 20)
		effects_grid.add_child(value_label)
		_effect_values[key] = value_label

func _on_row_input(event: InputEvent, key: String, button: Button) -> void:
	if event.is_action_pressed("ui_right"):
		_change(key, 1)
		button.accept_event()
	elif event.is_action_pressed("ui_left"):
		_change(key, -1)
		button.accept_event()

func _on_row_focus(key: String, name_label: Label, focused: bool) -> void:
	name_label.add_theme_color_override("font_color", COLOR_FOCUS if focused else COLOR_TEXT)
	if focused:
		hint_label.text = Leveling.STAT_HINTS[key]

func _label(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", COLOR_TEXT)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

## Botão −/+ só para mouse (o teclado usa ←→ na linha).
func _small_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(48, 40)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 22)
	# A placa ornamentada não cabe em 48 px: aqui vai uma caixa simples com borda.
	button.add_theme_stylebox_override("normal", _box(Color(0.55, 0.48, 0.33), 0.85))
	button.add_theme_stylebox_override("hover", _box(COLOR_FOCUS, 0.85))
	button.add_theme_stylebox_override("pressed", _box(COLOR_FOCUS, 1.0))
	button.add_theme_stylebox_override("disabled", _box(Color(0.35, 0.35, 0.35), 0.3))
	return button

func _box(border: Color, alpha: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.09, 0.11, alpha)
	style.border_color = Color(border, alpha)
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	return style

## Mesma correção da HUD: números alinhados na Alegreya SC (o 0 não vira "o").
func _use_lining_numbers() -> void:
	var text_server := TextServerManager.get_primary_interface()
	var font := FontVariation.new()
	font.base_font = root.theme.default_font
	font.opentype_features = {
		text_server.name_to_tag("lnum"): 1,
		text_server.name_to_tag("tnum"): 1,
	}
	var theme := root.theme.duplicate() as Theme
	theme.default_font = font
	root.theme = theme
