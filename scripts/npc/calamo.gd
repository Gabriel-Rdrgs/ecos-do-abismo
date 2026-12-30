extends Node2D
class_name Calamo

## Cálamo, o Cartógrafo (docs/01_game_design/mapa_no_jogo.md, seção 3). Aparece na banca do Santuário
## (NpcSpot "cartografo"). Conversa (DialogBox) com E / Y; a loja vem depois.
## - 1º encontro: sentado desenhando. Quando o player chega perto, leva um susto e fica em pé, abraçado na
##   prancheta, até o fim da visita. Marca a história ("calamo_met", vai para o save).
## - Já conhecido: espera em pé, virado para o player, e gesticula enquanto ele está perto.
## - Falar: a 1ª conversa ("calamo_encontro") dá os mapas do Santuário e das Ruínas (CartographerMaps) e
##   salva; depois, falar abre "Conversar / Comprar / Sair" (NpcMenu): Conversar abre as conversas
##   curtas por fase (NpcTalks, data/talks/calamo.tres: as não ouvidas primeiro, depois em roda); Comprar dá a fala de nada à venda ("calamo_nada_a_venda",
##   lojas_santuario.md seção 5: a loja de mapas de verdade entra com a Vila).
## - Um só no mundo (CalamoRoute): `area` diz onde é este lugar ("" = a banca do Santuário). Fora daqui, some e deixa um
##   bilhete (CalamoPaper + data/dialog/bilhete_*.tres), se já esteve aqui; "Ler" abre o bilhete.
## Folha gerada por tools/art/process_art.py `calamo` (CalamoSheet: célula, âncora no chão, linhas).

signal met
signal talked(dialog_id: String)

const FLAG := "calamo_met"
const FLAG_MAPS := "calamo_mapas"
const FIRST_TALK := "calamo_encontro"
const TALKS_ID := "calamo" # data/talks/calamo.tres
const NOTHING_TO_SELL := "calamo_nada_a_venda"
const KEEPER_NAME := "Cálamo"
const SHEET_SCALE := 0.5 # a folha tem 2x o tamanho do jogo
## Segundos de cada quadro.
const FRAME_TIME := {
	"desenhando": [0.9, 0.7, 1.8, 0.8], # o 3º é a olhada assustada por cima do ombro
	"susto": [0.16, 0.24, 0.4],
	"falando": [0.35, 0.4, 0.6, 0.4],
}
## Lugar no mundo: "" = a banca do Santuário; "vila" ou "cavernas" (CalamoRoute.AREAS).
@export var area: String = ""
@export var unlock_flag: String = "" ## marca gravada ao encontrar Cálamo numa área nova (libera o mapa dela na loja)
@export var shop_id: String = "calamo" ## loja aberta por esta instância ("calamo_vila", "calamo_cavernas" ou "calamo" no Santuário)

@onready var sprite: Sprite2D = $Sprite2D
@onready var frame_timer: Timer = $FrameTimer
@onready var notice_area: Area2D = $NoticeArea
@onready var prompt: WorldPrompt = $Prompt

var anim := ""
var _frame := 0
var _loop := false
var _player: Node2D = null
var _box: CanvasLayer = null # DialogBox ou NpcMenu aberto
var is_present := true ## ele está aqui agora
var _note: CalamoPaper = null
var _fluid_time: float = 0.0
var _pop_x: float = 1.0
var _pop_y: float = 1.0

func _ready() -> void:
	sprite.hframes = 4
	sprite.vframes = 3
	sprite.centered = false
	sprite.scale = Vector2.ONE * SHEET_SCALE
	sprite.offset = -CalamoSheet.ANCHOR
	frame_timer.timeout.connect(_next_frame)
	notice_area.body_entered.connect(_on_body_entered)
	notice_area.body_exited.connect(_on_body_exited)
	frame_timer.timeout.connect(_update_prompt)
	if GameManager.has_flag(FLAG) or not unlock_flag.is_empty():
		play("falando", false)
		_stop_at(0)
	else:
		play("desenhando", true)
	_note = CalamoPaper.new()
	_note.name = "Bilhete"
	_note.pinned = true
	add_child(_note)
	add_to_group(CalamoRoute.GROUP)
	refresh_route()

func _process(delta: float) -> void:
	if not is_present:
		return
	_fluid_time += delta
	_pop_x = lerpf(_pop_x, 1.0, minf(delta * 10.0, 1.0))
	_pop_y = lerpf(_pop_y, 1.0, minf(delta * 10.0, 1.0))
	var rate := 3.2 if _box != null else 2.0
	var amp := 0.019 if _box != null else 0.014
	var b := sin(_fluid_time * rate) * amp
	sprite.scale = Vector2((1.0 - b * 0.55) * _pop_x, (1.0 + b) * _pop_y) * SHEET_SCALE

func _pop(sx: float, sy: float) -> void:
	_pop_x = sx
	_pop_y = sy

## Ele está aqui? (GameManager avisa a cada sala nova e a cada descanso.)
func refresh_route() -> void:
	is_present = CalamoRoute.current_area() == area
	sprite.visible = is_present
	_note.visible = note_id() != ""
	_update_prompt()

## O bilhete deste lugar agora ("" = nenhum: ele está aqui, ou ainda não veio).
func note_id() -> String:
	if is_present:
		return ""
	if area == "":
		return "bilhete_banca_" + CalamoRoute.current_area()
	return "bilhete_" + area if CalamoRoute.has_left(area) else ""

func play(anim_name: String, loop: bool) -> void:
	anim = anim_name
	_loop = loop
	_show(0)

func is_met() -> bool:
	return GameManager.has_flag(FLAG)

## Pode conversar agora? (player perto, o susto já acabou, sem conversa aberta)
func can_talk() -> bool:
	return is_present and _player != null and _box == null and not (anim == "susto" and _frame < 2) and anim != "desenhando"

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact") or _player == null or not (_player as Player).can_rest():
		return
	if can_talk():
		get_viewport().set_input_as_handled()
		talk()
	elif can_read():
		get_viewport().set_input_as_handled()
		open_dialog(note_id())

func can_read() -> bool:
	return _player != null and _box == null and note_id() != ""

## Falar (E / Y): antes dos mapas, o encontro; depois, o menu (também usado pelos testes).
func talk() -> void:
	if not unlock_flag.is_empty():
		GameManager.set_flag(unlock_flag)
		GameManager.set_flag(FLAG)
		open_menu()
		return
	if GameManager.has_flag(FLAG_MAPS):
		open_menu()
	else:
		open_dialog(FIRST_TALK)

## "Conversar / Comprar / Sair", com uma saudação curta em cima (calamo_saudacao).
func open_menu() -> void:
	var menu := NpcMenu.open(get_tree(), KEEPER_NAME, [[&"talk", "Conversar"], [&"shop", "Comprar"]],
		DialogData.next_line_of("calamo_saudacao"))
	_box = menu
	menu.chosen.connect(_on_menu_chosen)
	_hold_while_open()

func _on_menu_chosen(option: StringName) -> void:
	_box = null
	match option:
		&"talk":
			var talks := NpcTalks.find(TALKS_ID)
			open_dialog(talks.next() if talks != null else "")
		&"shop":
			var shop := ShopData.find(shop_id)
			if shop != null and not shop.visible_stock().is_empty():
				var screen := ShopScreen.open(get_tree(), shop, _player as Player)
				_box = screen
				screen.closed.connect(_on_ui_closed)
				_hold_while_open()
			else:
				open_dialog(NOTHING_TO_SELL)
		_:
			_on_ui_closed()

## Abre uma conversa pelo id.
func open_dialog(dialog_id: String) -> void:
	var data := DialogData.find(dialog_id)
	if data == null:
		_on_ui_closed()
		return
	var box := DialogBox.open(get_tree(), data)
	_box = box
	box.closed.connect(_on_talk_closed.bind(dialog_id))
	_hold_while_open()

## Com uma tela aberta (jogo pausado) ele continua animando, virado para o player.
func _hold_while_open() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if anim == "falando":
		_face_player()
		play("falando", true)
	_update_prompt()

func _on_talk_closed(dialog_id: String) -> void:
	if dialog_id == FIRST_TALK:
		for area: String in ["santuario", "ruinas"]:
			CartographerMaps.give(area)
		GameManager.set_flag(FLAG_MAPS)
		GameManager.save_progress()
	var talks := NpcTalks.find(TALKS_ID)
	if talks != null:
		talks.heard(dialog_id)
	_on_ui_closed()
	talked.emit(dialog_id)

func _on_ui_closed() -> void:
	_box = null
	process_mode = Node.PROCESS_MODE_INHERIT
	if anim == "falando" and _player == null:
		_stop_at(0)
	_update_prompt()

func _update_prompt() -> void:
	if can_talk():
		prompt.show_text("Falar", true)
	elif can_read():
		prompt.show_text("Ler", true)
	else:
		prompt.visible = false

func _show(i: int) -> void:
	_frame = i
	sprite.frame = int(CalamoSheet.ROWS[anim][0]) * 4 + i
	frame_timer.start(float(FRAME_TIME[anim][i]))

func _stop_at(i: int) -> void:
	_show(i)
	frame_timer.stop()

func _next_frame() -> void:
	var count: int = CalamoSheet.ROWS[anim][1]
	if _frame + 1 < count:
		_show(_frame + 1)
	elif _loop:
		_show(0)
	else:
		frame_timer.stop() # fica no último quadro

func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	_player = body
	if not is_present:
		_update_prompt()
		return
	if not unlock_flag.is_empty():
		GameManager.set_flag(unlock_flag)
	if anim == "desenhando":
		GameManager.set_flag(FLAG)
		_pop(0.88, 1.15)
		play("susto", false)
		met.emit()
	elif anim == "falando":
		_face_player()
		_pop(0.95, 1.06)
		play("falando", true)
	_update_prompt()

func _on_body_exited(body: Node2D) -> void:
	if body != _player:
		return
	_player = null
	if anim == "falando" and _box == null:
		_stop_at(0)
	_update_prompt()

func _face_player() -> void:
	if _player != null:
		sprite.flip_h = _player.global_position.x < global_position.x
		# virado, a âncora espelha: o ponto do chão continua embaixo das botas
		sprite.offset.x = -(CalamoSheet.CELL.x - CalamoSheet.ANCHOR.x) if sprite.flip_h else -CalamoSheet.ANCHOR.x
