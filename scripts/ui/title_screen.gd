extends Control
class_name TitleScreen

## Tela de título: logotipo, "Continuar" (último slot), "Selecionar Save" (3 slots), "Novo jogo",
## "Extras" (trilha sonora com capas), "Créditos" e "Sair". Funciona com mouse, teclado e controle.
## A pintura é o TitleCover; `cover` diz qual das duas capas (o logotipo e o menu mudam de lugar com ela).
## Nós: Background (TitleCover), Logo, Menu/ContinueButton, Menu/NewGameButton, Menu/CreditsButton, Menu/QuitButton, Fade.

const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const BOLD_FONT: Font = preload("res://assets/fonts/AlegreyaSC-Bold.ttf")
const GOLD := Color(0.78, 0.66, 0.40)
const TEXT_LIGHT := Color(0.90, 0.87, 0.78)
const TEXT_MUTED := Color(0.68, 0.65, 0.58)
const DANGER := Color(0.84, 0.28, 0.24)
const MENU_FONT_SIZE := 23
const MENU_TEXT := Color(0.86, 0.84, 0.78, 0.82)
const MENU_FOCUS := Color(1.0, 0.93, 0.76)
const LOGOS: Array[Texture2D] = [preload("res://assets/ui/titulo/logo_empilhado.png"), preload("res://assets/ui/titulo/logo.png")]
## Por capa (AGUA, CALICE), em fração da tela: o logotipo e o menu.
const LOGO_RECTS: Array[Rect2] = [Rect2(0.03, 0.05, 0.296, 0.31), Rect2(0.26, 0.775, 0.48, 0.125)]
const MENU_RECTS: Array[Rect2] = [Rect2(0.041, 0.55, 0.26, 0.40), Rect2(0.05, 0.905, 0.90, 0.06)]

## A água abre o jogo; o cálice só para quem já viu o fim (GameEnding).
var cover: TitleCover.Kind = TitleCover.Kind.AGUA

## Primeira cena ao apertar "Novo jogo": a intro, que leva à sala 0.
@export_file("*.tscn") var first_scene: String = "res://scenes/cutscenes/intro.tscn"
@export_file("*.tscn") var credits_scene: String = "res://scenes/ui/credits_screen.tscn"
@export_file("*.tscn") var extras_scene: String = "res://scenes/ui/extras_screen.tscn"
@export var fade_in_time: float = 0.8
@export var fade_out_time: float = 0.5

@onready var background: TitleCover = $Background
@onready var logo: TextureRect = $Logo
@onready var menu_box: BoxContainer = $Menu
@onready var continue_button: Button = $Menu/ContinueButton
@onready var new_game_button: Button = $Menu/NewGameButton
@onready var credits_button: Button = $Menu/CreditsButton
@onready var quit_button: Button = $Menu/QuitButton
@onready var fade: ColorRect = $Fade

var _slots_button: Button
var _extras_button: Button
var _slots_overlay: Control
var _slots_list: VBoxContainer
var _pending_delete_slot: int = 0
var _language_button: Button

func _ready() -> void:
	SaveManager.sandbox = false # saiu de uma sala de teste: daqui em diante, os saves de verdade
	_slots_button = Button.new()
	_slots_button.name = "SlotsButton"
	_slots_button.text = Lang.t("Selecionar Save")
	menu_box.add_child(_slots_button)
	menu_box.move_child(_slots_button, new_game_button.get_index())
	_extras_button = Button.new()
	_extras_button.name = "ExtrasButton"
	_extras_button.text = Lang.t("Extras")
	menu_box.add_child(_extras_button)
	menu_box.move_child(_extras_button, credits_button.get_index())

	if GameEnding.was_seen():
		cover = TitleCover.Kind.CALICE
	_style_menu()
	_apply_cover(GameEnding.just_seen)
	GameEnding.just_seen = false
	_refresh_menu_visibility()
	MenuButtons.setup(_buttons())
	continue_button.pressed.connect(_fade_out_then.bind(_continue_last_slot))
	_slots_button.pressed.connect(_open_slots_panel)
	new_game_button.pressed.connect(_on_new_game_pressed)
	_extras_button.pressed.connect(_fade_out_then.bind(_open_extras))
	credits_button.pressed.connect(_fade_out_then.bind(_open_credits))
	quit_button.pressed.connect(_on_quit_pressed)
	(continue_button if continue_button.visible else new_game_button).grab_focus()
	AudioManager.play_ambience(&"titulo", 3.0) # o vento das Ruínas já sopra no título, com a música dele (M9)

	_build_slots_panel()
	_build_language_button()

	fade.color.a = 1.0
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	create_tween().tween_property(fade, "color:a", 0.0, fade_in_time)

## Canto de baixo, à direita: mostra a OUTRA língua, escrita nela mesma. Trocar recarrega o título já traduzido.
func _build_language_button() -> void:
	_language_button = Button.new()
	_language_button.name = "LanguageButton"
	_language_button.text = Lang.NAMES[Lang.other()]
	_language_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_language_button.flat = true
	_language_button.add_theme_font_size_override("font_size", 18)
	_language_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 20)
	_language_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_language_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_language_button.pressed.connect(_on_language_pressed)
	add_child(_language_button)
	move_child(_language_button, _slots_overlay.get_index())
	quit_button.focus_neighbor_right = quit_button.get_path_to(_language_button)
	_language_button.focus_neighbor_left = _language_button.get_path_to(quit_button)

func _on_language_pressed() -> void:
	Lang.choose(Lang.other())
	get_tree().reload_current_scene()

func _unhandled_input(event: InputEvent) -> void:
	# F2: espiar a outra capa (só ao rodar pelo editor; a versão exportada não tem)
	if OS.is_debug_build() and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
		cover = (int(cover) + 1) % TitleCover.Kind.size() as TitleCover.Kind
		_style_menu()
		_apply_cover(true)
		return
	if _slots_overlay != null and _slots_overlay.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close_slots_panel()

func _refresh_menu_visibility() -> void:
	var any_save := SaveManager.has_any_save()
	continue_button.visible = any_save
	_slots_button.visible = any_save

func _apply_cover(replay: bool = false) -> void:
	background.show_cover(cover, replay)
	logo.texture = LOGOS[cover]
	_place(logo, LOGO_RECTS[cover])
	_place(menu_box, MENU_RECTS[cover])
	logo.modulate.a = 0.0
	create_tween().tween_property(logo, "modulate:a", 1.0, 1.6).set_delay(0.5)

func _place(node: Control, rect: Rect2) -> void:
	node.anchor_left = rect.position.x
	node.anchor_top = rect.position.y
	node.anchor_right = rect.end.x
	node.anchor_bottom = rect.end.y
	node.set_offsets_preset(Control.PRESET_FULL_RECT)
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		node.set_offset(side, 0.0)

## Menu sem placas, só letra sobre a pintura: em coluna na capa da água, em linha no pé do cálice.
## O botão com foco clareia e ganha um risco de luz.
func _style_menu() -> void:
	var column := cover == TitleCover.Kind.AGUA
	menu_box.vertical = column
	menu_box.alignment = BoxContainer.ALIGNMENT_BEGIN if column else BoxContainer.ALIGNMENT_CENTER
	var plain := StyleBoxEmpty.new()
	var lit := StyleBoxTexture.new()
	lit.texture = _light_stroke(column)
	for style: StyleBox in [plain, lit]:
		style.content_margin_left = 16.0 if column else 13.0
		style.content_margin_right = 16.0 if column else 13.0
		style.content_margin_top = 3.0
		style.content_margin_bottom = 5.0
	for button: Button in _buttons():
		for state: String in ["normal", "disabled", "focus"]:
			button.add_theme_stylebox_override(state, plain)
		for state: String in ["hover", "pressed", "hover_pressed"]:
			button.add_theme_stylebox_override(state, lit)
		if button.has_focus():
			button.add_theme_stylebox_override("normal", lit)
		button.remove_meta(&"menu_normal")
		button.set_meta(&"menu_normal", plain)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT if column else HORIZONTAL_ALIGNMENT_CENTER
		button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if column else Control.SIZE_SHRINK_CENTER
		button.custom_minimum_size = Vector2(230.0 if column else 0.0, 0.0)
		button.add_theme_font_size_override("font_size", MENU_FONT_SIZE if column else MENU_FONT_SIZE - 2)
		button.add_theme_color_override("font_color", MENU_TEXT)
		for state: String in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
			button.add_theme_color_override(state, MENU_FOCUS)
		button.add_theme_constant_override("outline_size", 5)
		button.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.04, 0.55))

## Um risco de luz dourada embaixo da palavra, que some nas pontas (na coluna, só para a direita).
func _light_stroke(from_left: bool) -> Texture2D:
	var img := Image.create(128, 32, false, Image.FORMAT_RGBA8)
	for x in 128:
		var u := x / 127.0
		var along := (1.0 - u) if from_left else 1.0 - absf(u * 2.0 - 1.0)
		for y in 32:
			var line := 0.9 if y == 30 else 0.16 * smoothstep(4.0, 30.0, y)
			img.set_pixel(x, y, Color(GOLD.lerp(Color.WHITE, 0.25), line * smoothstep(0.0, 1.0, along)))
	return ImageTexture.create_from_image(img)

func _buttons() -> Array[Button]:
	return [continue_button, _slots_button, new_game_button, _extras_button, credits_button, quit_button]

## Trava os botões, escurece a tela e só então troca de cena.
func _fade_out_then(action: Callable) -> void:
	if _slots_overlay != null:
		_slots_overlay.visible = false
	for button: Button in _buttons():
		button.disabled = true
	fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, fade_out_time)
	tween.finished.connect(action)

func _continue_last_slot() -> void:
	if not GameManager.continue_game():
		_start_new_game_in_slot(SaveManager.first_empty_slot())

func _on_new_game_pressed() -> void:
	if SaveManager.has_any_save():
		_open_slots_panel()
	else:
		_fade_out_then(_start_new_game_in_slot.bind(1))

func _start_new_game_in_slot(slot: int) -> void:
	SaveManager.set_slot(slot)
	GameManager.new_game()
	get_tree().change_scene_to_file(first_scene)

func _continue_slot(slot: int) -> void:
	if not GameManager.continue_game(slot):
		_start_new_game_in_slot(slot)

func _open_extras() -> void:
	get_tree().change_scene_to_file(extras_scene)

func _open_credits() -> void:
	get_tree().change_scene_to_file(credits_scene)

func _on_quit_pressed() -> void:
	get_tree().quit()

# ---------------------------------------------------------------- painel de 3 slots

func _build_slots_panel() -> void:
	_slots_overlay = Control.new()
	_slots_overlay.name = "SaveSlotsOverlay"
	_slots_overlay.theme = THEME
	_slots_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_slots_overlay.visible = false
	add_child(_slots_overlay)
	# Mantém o Fade por cima do painel de slots
	move_child(_slots_overlay, fade.get_index())

	var dimmer := ColorRect.new()
	dimmer.color = Color(0.015, 0.018, 0.025, 0.82)
	dimmer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_slots_overlay.add_child(dimmer)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_slots_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.058, 0.075, 0.96)
	style.border_color = Color(GOLD, 0.6)
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	panel.add_child(col)

	var title := Label.new()
	title.text = Lang.t("ESCOLHER SAVE")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", BOLD_FONT)
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", TEXT_LIGHT)
	col.add_child(title)

	var sep := ColorRect.new()
	sep.color = Color(GOLD, 0.45)
	sep.custom_minimum_size = Vector2(0, 1)
	col.add_child(sep)

	_slots_list = VBoxContainer.new()
	_slots_list.add_theme_constant_override("separation", 10)
	col.add_child(_slots_list)

	var back_btn := Button.new()
	back_btn.text = Lang.t("Voltar")
	back_btn.pressed.connect(_close_slots_panel)
	col.add_child(back_btn)

func _open_slots_panel() -> void:
	_pending_delete_slot = 0
	_rebuild_slot_cards()
	_slots_overlay.visible = true

func _close_slots_panel() -> void:
	_pending_delete_slot = 0
	_slots_overlay.visible = false
	_refresh_menu_visibility()
	(continue_button if continue_button.visible else new_game_button).grab_focus()

func _rebuild_slot_cards() -> void:
	for child in _slots_list.get_children():
		child.queue_free()

	var first_focus: Button = null
	for s in range(1, SaveManager.MAX_SLOTS + 1):
		var info := SaveManager.slot_summary(s)
		var card := PanelContainer.new()
		var cstyle := StyleBoxFlat.new()
		cstyle.bg_color = Color(0.08, 0.09, 0.115, 0.92)
		cstyle.border_color = Color(GOLD, 0.7 if s == SaveManager.current_slot and info["exists"] else 0.28)
		cstyle.set_border_width_all(1)
		cstyle.set_corner_radius_all(3)
		cstyle.content_margin_left = 16
		cstyle.content_margin_right = 16
		cstyle.content_margin_top = 12
		cstyle.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", cstyle)
		_slots_list.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		var info_col := VBoxContainer.new()
		info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_col.add_theme_constant_override("separation", 2)
		row.add_child(info_col)

		var header := Label.new()
		header.add_theme_font_override("font", BOLD_FONT)
		header.add_theme_font_size_override("font_size", 19)
		info_col.add_child(header)

		var sub := Label.new()
		sub.add_theme_font_size_override("font_size", 14)
		sub.add_theme_color_override("font_color", TEXT_MUTED)
		info_col.add_child(sub)

		var play_btn := Button.new()
		play_btn.custom_minimum_size = Vector2(110, 36)
		if first_focus == null:
			first_focus = play_btn

		if info["exists"]:
			header.text = Lang.t("Slot %d — %s") % [s, Lang.t(str(info["area"]))]
			header.add_theme_color_override("font_color", TEXT_LIGHT)
			var dt := _format_time(int(info["saved_at"]))
			var played := float(info["play_time"])
			sub.text = Lang.t("Nível %d  ·  %d Eco%s%s") % [int(info["level"]), int(info["eco"]),
				("  ·  " + PlayLog.short_clock(played)) if played > 0.0 else "", ("  ·  " + dt) if not dt.is_empty() else ""]
			play_btn.text = Lang.t("Jogar")
			play_btn.pressed.connect(_fade_out_then.bind(_continue_slot.bind(s)))
			row.add_child(play_btn)

			var del_btn := Button.new()
			del_btn.custom_minimum_size = Vector2(96, 36)
			del_btn.text = Lang.t("Confirmar?") if _pending_delete_slot == s else Lang.t("Apagar")
			if _pending_delete_slot == s:
				del_btn.add_theme_color_override("font_color", DANGER)
			del_btn.pressed.connect(_on_delete_slot_pressed.bind(s))
			row.add_child(del_btn)
		else:
			header.text = Lang.t("Slot %d — Espaço Vazio") % s
			header.add_theme_color_override("font_color", TEXT_MUTED)
			sub.text = Lang.t("Iniciar nova jornada neste espaço")
			play_btn.text = Lang.t("Novo Jogo")
			play_btn.pressed.connect(_fade_out_then.bind(_start_new_game_in_slot.bind(s)))
			row.add_child(play_btn)

	if first_focus != null:
		first_focus.grab_focus.call_deferred()

func _on_delete_slot_pressed(slot: int) -> void:
	if _pending_delete_slot != slot:
		_pending_delete_slot = slot
		_rebuild_slot_cards()
		return
	SaveManager.delete_save(slot)
	_pending_delete_slot = 0
	_rebuild_slot_cards()

func _format_time(unix_ts: int) -> String:
	if unix_ts <= 0:
		return ""
	var d := Time.get_datetime_dict_from_unix_time(unix_ts)
	return "%02d/%02d %02d:%02d" % [int(d["day"]), int(d["month"]), int(d["hour"]), int(d["minute"])]
