extends CanvasLayer
class_name InventoryScreen

## Tela do inventário: abre com a ação "inventory" (Select no controle; Tab ou I no teclado).
## Pausa o jogo e abafa o som, como o menu de pausa (Start/Esc), que só tem
## Continuar / Som / Voltar ao título / Sair.
## Seis abas (docs/02_technical/inventario.md, seção 2.4): Consumíveis, Memórias, Objetos, Habilidades
## e Quem Eles Foram
## (InventoryPanel, o mesmo painel com outra lista) e Mapa (MapPanel, criado aqui).
## Troca de aba: F avança e R volta (no teclado); RB avança e LB volta (no controle). O direcional e as
## setas ficam para andar na grade. Na aba Mapa o R é o zoom (o mapa pega antes): F dá a volta.
## Abre na última aba usada. Select de novo, Esc/B ou "Voltar" fecham.
## Não abre por cima de outro menu (jogo já pausado).
## Nós: Shade (fundo escuro) e Inventory (InventoryPanel, que monta a lista e o detalhe).
## Fica dentro da cena do PauseMenu, então toda sala que tem o menu de pausa também tem o inventário.
## Animada (UiAnim): ao abrir, o fundo escurece, as abas aparecem e o painel sobe; trocar de aba faz o
## painel novo subir um pouco. Ao fechar, o jogo volta na hora e o painel some descendo (sem teclas
## nem _process, e não conta como aberto em is_open()).

const TAB_CONSUMABLES := InventoryPanel.TAB_CONSUMABLES
const TAB_MAP := 5
const TAB_NAMES := ["Consumíveis", "Memórias", "Objetos", "Habilidades", "Quem Eles Foram", "Mapa"]
const COLOR_ON := Color(0.55, 0.95, 0.9)
const COLOR_OFF := Color(0.5, 0.47, 0.4)

## Aba aberta (fica a mesma entre uma abertura e outra).
static var last_tab: int = TAB_CONSUMABLES

@onready var shade: ColorRect = $Shade
@onready var inventory: InventoryPanel = $Inventory
var map_panel: MapPanel
var tab: int = TAB_CONSUMABLES
var _tab_bar: HBoxContainer
var _tab_labels: Array[Label] = []
var _player: Player
var _leaving: Control = null # painel que está sumindo depois de fechar
var _fade_tween: Tween

func _ready() -> void:
	shade.visible = false
	inventory.closed.connect(_on_closed)
	map_panel = MapPanel.new()
	map_panel.name = "Map"
	map_panel.theme = inventory.theme
	add_child(map_panel)
	map_panel.closed.connect(_on_closed)
	_build_tab_bar()

func _build_tab_bar() -> void:
	_tab_bar = HBoxContainer.new()
	_tab_bar.position = Vector2(0, 14)
	_tab_bar.size = Vector2(1152, 34)
	_tab_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_tab_bar.add_theme_constant_override("separation", 18)
	_tab_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tab_bar.visible = false
	_tab_bar.theme = inventory.theme
	add_child(_tab_bar)
	_tab_bar.add_child(_prompt([&"switch_spell"], [&"parry"])) # R / LB volta
	for i in TAB_NAMES.size():
		var label := Label.new()
		label.text = TAB_NAMES[i]
		label.add_theme_font_size_override("font_size", 20)
		_tab_labels.append(label)
		_tab_bar.add_child(label)
	_tab_bar.add_child(_prompt([&"switch_item"], [&"attack"])) # F / RB avança

## Ícone da tecla/botão de troca de aba.
func _prompt(keys: Array[StringName], pad: Array[StringName]) -> ActionPrompt:
	var p := ActionPrompt.new()
	p.actions = keys
	p.gamepad_actions = pad
	p.glyph_size = 26.0
	return p

func _unhandled_input(event: InputEvent) -> void:
	var step := _tab_step(event) if is_open() else 0
	if step != 0:
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_move")
		set_tab(posmod(tab + step, TAB_NAMES.size()))
		return
	if not event.is_action_pressed("inventory"):
		return
	if is_open():
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		_close_current()
	elif not get_tree().paused:
		var player := get_tree().current_scene.get_node_or_null("Player") as Player
		if player == null or player.is_dead:
			return
		get_viewport().set_input_as_handled()
		open(player)

## +1 (próxima aba), -1 (anterior) ou 0. F e R só fora do controle (lá são o direcional, que anda na
## grade); RB e LB (ataque e parry) só no controle (no teclado J confirma e U não faz nada aqui).
func _tab_step(event: InputEvent) -> int:
	if event is InputEventJoypadMotion:
		return 0 # analógico e gatilhos: não trocam de aba
	if event is InputEventJoypadButton:
		if event.is_action_pressed("attack"):
			return 1
		if event.is_action_pressed("parry"):
			return -1
		return 0
	if event.is_action_pressed("switch_item"):
		return 1
	if event.is_action_pressed("switch_spell"):
		return -1
	return 0

func is_open() -> bool:
	return (inventory.visible or map_panel.visible) and _leaving == null

func open(player: Player, start_tab: int = -1) -> void:
	if _leaving != null:
		_finish_leave()
	_player = player
	shade.visible = true
	_tab_bar.visible = true
	get_tree().paused = true
	AudioManager.set_paused_mix(true)
	AudioManager.play(&"ui_open")
	_fade(1.0, 0.2)
	set_tab(last_tab if start_tab < 0 else start_tab)

## Mostra a aba (sem fechar a tela).
func set_tab(index: int) -> void:
	tab = index
	last_tab = index
	inventory.visible = false
	map_panel.visible = false
	if index == TAB_MAP:
		map_panel.open(_player)
		UiAnim.enter(map_panel, 14.0, 0.0, 0.22)
	else:
		inventory.open(_player, index)
		UiAnim.enter(inventory, 14.0, 0.0, 0.22)
	for i in _tab_labels.size():
		_tab_labels[i].add_theme_color_override("font_color", COLOR_ON if i == index else COLOR_OFF)

func _close_current() -> void:
	if map_panel.visible:
		map_panel.close()
	else:
		inventory.close()

## O painel já fechou (e se escondeu): o jogo volta na hora; ele reaparece desligado só para sumir.
func _on_closed() -> void:
	if _leaving != null:
		return
	get_tree().paused = false
	AudioManager.set_paused_mix(false)
	_leaving = map_panel if tab == TAB_MAP else inventory
	_set_live(_leaving, false) # sem teclas nem _process (não PROCESS_MODE_DISABLED: congelaria o Tween)
	_leaving.visible = true
	get_viewport().gui_release_focus()
	_fade(0.0, UiAnim.OUT_TIME)
	UiAnim.leave(_leaving, _finish_leave)

func _finish_leave() -> void:
	if _leaving == null:
		return
	_leaving.visible = false
	_set_live(_leaving, true)
	_leaving = null
	shade.visible = false
	_tab_bar.visible = false

func _set_live(panel: Control, live: bool) -> void:
	panel.set_process_unhandled_input(live)
	panel.set_process(live)

## Fundo escuro e barra de abas juntos.
func _fade(alpha: float, time: float) -> void:
	if _fade_tween != null:
		_fade_tween.kill()
	if alpha > 0.0:
		shade.modulate.a = 0.0
		_tab_bar.modulate.a = 0.0
	_fade_tween = create_tween().set_parallel()
	_fade_tween.tween_property(shade, "modulate:a", alpha, time)
	_fade_tween.tween_property(_tab_bar, "modulate:a", alpha, time)
