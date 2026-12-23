extends CanvasLayer
class_name TuningScreen

## Tela "Afinar" da Marta (npcs_interativos.md, 1.5). O jogo pausa. Esquerda: as armas que o eco conhece, com o nível.
## Direita: a escolhida: os cinco níveis, o dano de agora e o do próximo nível, e o preço (Lascas de Eco, Lasca Pura, Eco)
## ao lado do que se tem. Confirmar uma vez mostra "Aperte de novo"; a segunda afina. Esc desiste ou fecha.
## As regras ficam em WeaponTuning; esta tela só mostra e chama WeaponTuning.tune.
## Uso: TuningScreen.open(get_tree(), "Marta, a Afinadora", player)

signal tuned(weapon_id: StringName, level: int)
signal closed

const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const PLATE: Texture2D = preload("res://assets/ui/placa_texto.png")
const ECO_ICON: Texture2D = preload("res://assets/ui/hud/icone_eco.png")
const SCREEN := Vector2(1152, 648)
const COLOR_TEXT := Color(0.88, 0.84, 0.74)
const COLOR_NAME := Color(0.92, 0.78, 0.5)
const COLOR_SUB := Color(0.7, 0.64, 0.5)
const COLOR_ECO := Color(0.55, 0.95, 0.88)
const COLOR_WARN := Color(0.9, 0.5, 0.4)
const COLOR_DONE := Color(0.55, 0.55, 0.52)
const CONFIRM_ACTIONS: Array[StringName] = [&"interact", &"attack", &"jump", &"ui_accept"]
const CLOSE_ACTIONS: Array[StringName] = [&"ui_cancel", &"pause"]
const GREETING := "Deixe eu ouvir. Qual delas está pedindo?"
const DONE_LINE := "Pronto. A rachadura continua aí. Agora ela canta junto."

var player: Player
var keeper := ""
var weapons: Array[StringName] = []
var rows: Array[Button] = []
var selected := 0
## Arma esperando a 2ª confirmação (-1 = nenhuma).
var confirming := -1

var _root: Control
var _content: Control # tudo menos o fundo escuro: entra subindo (UiAnim)
var _speech: Label
var _title: Label
var _damage: Label
var _status: Label
var _pips: Array[Panel] = []
var _cost_box: VBoxContainer
var _closing := false

static func open(tree: SceneTree, keeper_name: String, owner_player: Player) -> TuningScreen:
	var screen := TuningScreen.new()
	screen.keeper = keeper_name
	screen.player = owner_player
	screen._build()
	tree.current_scene.add_child(screen)
	return screen

func _build() -> void:
	name = "TuningScreen"
	layer = 86
	process_mode = Node.PROCESS_MODE_ALWAYS
	weapons = player.weapons.known.duplicate()
	selected = maxi(weapons.find(player.weapons.current.id), 0)
	_root = Control.new()
	_root.theme = THEME
	_root.size = SCREEN
	add_child(_root)
	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.02, 0.72)
	shade.size = SCREEN
	_root.add_child(shade)
	_content = Control.new()
	_content.name = "Content"
	_content.size = SCREEN
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_content)

	_put(_label(keeper, 30, COLOR_NAME), Vector2(110, 40))
	_speech = _label(GREETING, 18, COLOR_TEXT)
	_put(_speech, Vector2(110, 84))

	_put(_plate(Vector2(420, 330)), Vector2(100, 150))
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	_put(list, Vector2(120, 172))
	for i in weapons.size():
		var row := _make_row(i)
		list.add_child(row)
		rows.append(row)

	_put(_plate(Vector2(512, 330)), Vector2(540, 150))
	_title = _label("", 24, COLOR_NAME)
	_put(_title, Vector2(566, 172))
	for i in WeaponTuning.MAX_LEVEL:
		var pip := Panel.new()
		pip.size = Vector2(14, 14)
		pip.pivot_offset = pip.size / 2.0
		pip.rotation = PI / 4.0
		_put(pip, Vector2(570 + i * 30, 214))
		_pips.append(pip)
	_damage = _label("", 18, COLOR_TEXT)
	_put(_damage, Vector2(566, 244))
	_cost_box = VBoxContainer.new()
	_cost_box.add_theme_constant_override("separation", 6)
	_put(_cost_box, Vector2(566, 284))
	_status = _label("", 17, COLOR_ECO)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.size = Vector2(460, 50)
	_put(_status, Vector2(566, 414))

	var keys := HBoxContainer.new()
	keys.add_theme_constant_override("separation", 28)
	keys.add_child(ActionPrompt.with_text([&"interact"], Lang.t("Afinar"), 24.0, 17, COLOR_SUB))
	keys.add_child(ActionPrompt.with_text([&"ui_cancel"], Lang.t("Sair"), 24.0, 17, COLOR_SUB, [&"pause"]))
	_put(keys, Vector2(800, 498))

func _ready() -> void:
	get_tree().paused = true
	AudioManager.play(&"ui_open")
	UiAnim.fade_in(_root, 0.2)
	UiAnim.enter(_content, UiAnim.RISE, 0.05)
	UiAnim.cascade(rows, 0.15)
	rows[selected].grab_focus.call_deferred()
	_refresh()

# --- Montagem ---

func _put(control: Control, at: Vector2) -> void:
	control.position = at
	_content.add_child(control)

func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _plate(plate_size: Vector2) -> NinePatchRect:
	var plate := NinePatchRect.new()
	plate.texture = PLATE
	plate.patch_margin_left = 24
	plate.patch_margin_right = 24
	plate.patch_margin_top = 18
	plate.patch_margin_bottom = 18
	plate.size = plate_size
	return plate

func _make_row(i: int) -> Button:
	var button := Button.new()
	button.name = String(weapons[i])
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size = Vector2(380, 46)
	for state in ["normal", "hover", "pressed", "focus"]:
		button.add_theme_stylebox_override(state, MenuButtons.compact_style(_root, "hover" if state != "normal" else "normal"))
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

## Afinar pede dois apertos: o primeiro pergunta, o segundo afina (também usado pelos testes).
func press(i: int) -> void:
	selected = i
	if WeaponTuning.block_reason(player, weapons[i]) != WeaponTuning.Block.OK:
		confirming = -1
		AudioManager.play(&"ui_back")
	elif confirming != i:
		confirming = i
		AudioManager.play(&"ui_move")
	else:
		confirming = -1
		if WeaponTuning.tune(player, weapons[i]):
			AudioManager.play(&"marta_afina")
			_speech.text = DONE_LINE
			_flash()
			tuned.emit(weapons[i], player.weapons.tuning(weapons[i]))
	_refresh()

## O nível recém-ganho acende.
func _flash() -> void:
	var pip := _pips[player.weapons.tuning(weapons[selected]) - 1]
	pip.scale = Vector2.ONE * 2.2
	pip.modulate = Color(2.0, 2.0, 2.0)
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(pip, "scale", Vector2.ONE, 0.45)
	tween.tween_property(pip, "modulate", Color.WHITE, 0.6)

func _unhandled_input(event: InputEvent) -> void:
	if _closing:
		return
	for action in CLOSE_ACTIONS:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			if confirming >= 0: # Esc na confirmação: só desiste
				confirming = -1
				_refresh()
			else:
				close()
			return
	for action in CONFIRM_ACTIONS:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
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
	for i in rows.size():
		rows[i].text = "  " + player.weapons.form(weapons[i]).title()
	var weapon := player.weapons.form(weapons[selected])
	_title.text = weapon.title()
	for i in _pips.size():
		var box := StyleBoxFlat.new()
		box.bg_color = COLOR_ECO if i < weapon.tuning else Color(0.1, 0.12, 0.13)
		box.border_color = COLOR_SUB
		box.set_border_width_all(2)
		_pips[i].add_theme_stylebox_override("panel", box)
	var cost := WeaponTuning.next_cost(weapon.tuning)
	if cost.is_empty():
		_damage.text = Lang.t("Dano %d   Pesado %d") % [_light(weapon), _heavy(weapon)]
	else:
		var next := WeaponData.find(weapon.id).tuned(weapon.tuning + 1)
		_damage.text = Lang.t("Dano %d → %d   Pesado %d → %d") % [_light(weapon), _light(next), _heavy(weapon), _heavy(next)]
	_show_cost(cost)
	_show_status(WeaponTuning.block_reason(player, weapon.id))

func _light(weapon: WeaponData) -> int:
	return player.memories.melee_damage(CombatCalculator.calculate_physical_damage(player.stats, weapon))

func _heavy(weapon: WeaponData) -> int:
	return player.memories.melee_damage(CombatCalculator.calculate_heavy_damage(player.stats, weapon))

func _show_cost(cost: Dictionary) -> void:
	for child in _cost_box.get_children():
		_cost_box.remove_child(child)
		child.queue_free()
	if cost.is_empty():
		return
	for entry: Array in [[WeaponTuning.SHARD, cost["shards"]], [WeaponTuning.PURE, cost["pure"]]]:
		if int(entry[1]) > 0:
			var item := ItemData.find(entry[0])
			_cost_line(item.icon, item.display_name, Inventory.count(entry[0]), entry[1])
	_cost_line(ECO_ICON, "Eco", player.eco, cost["eco"])

## Uma linha do preço: ícone, nome, o que tem / o que pede.
func _cost_line(icon: Texture2D, item_name: String, have: int, need: int) -> void:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	var picture := TextureRect.new()
	picture.texture = icon
	picture.custom_minimum_size = Vector2(30, 30)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	line.add_child(picture)
	var label := _label(Lang.t(item_name), 18, COLOR_TEXT)
	label.custom_minimum_size = Vector2(190, 0)
	line.add_child(label)
	line.add_child(_label("%d / %d" % [have, need], 18, COLOR_ECO if have >= need else COLOR_WARN))
	_cost_box.add_child(line)

func _show_status(reason: WeaponTuning.Block) -> void:
	var color := COLOR_WARN
	match reason:
		WeaponTuning.Block.MAX:
			color = COLOR_DONE
			_status.text = Lang.t("Afinada por inteiro. Não há mais o que preencher.")
		WeaponTuning.Block.NO_SHARDS:
			_status.text = Lang.t("Faltam Lascas de Eco. Procure em lugares altos por onde você já passou.")
		WeaponTuning.Block.NO_PURE:
			_status.text = Lang.t("Falta uma Lasca Pura. Só chefes fora do caminho guardam uma.")
		WeaponTuning.Block.NO_ECO:
			_status.text = Lang.t("Falta Eco.")
		_:
			color = COLOR_ECO
			_status.text = Lang.t("Aperte de novo para afinar.") if confirming == selected else Lang.t("Afinar soma 10% ao dano base da arma.")
	_status.add_theme_color_override("font_color", color)
