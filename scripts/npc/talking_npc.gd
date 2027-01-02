extends Node2D
class_name TalkingNpc

## NPC do Santuário que conversa e pode ter loja: Irmã Liriel (Capela) e Sábia Elowen (Leitoril).
## O Cálamo tem script próprio (dá os mapas, leva susto).
## - Longe: animação de parado em loop (Liriel reza ajoelhada, Elowen lê).
## - Player chega perto: "notou" (Liriel levanta, Elowen fecha o livro) e fica em pé falando enquanto ele
##   estiver perto. Player se afasta: a mesma animação de trás para frente e volta a ficar parado.
## - Falar (E / Y): a 1ª vez é o encontro "<npc>_encontro"; depois, as conversas curtas por fase
##   (NpcTalks, data/talks/<npc>.tres): as não ouvidas primeiro, depois em roda.
##   Marca "<npc>_encontro" na história (vai para o save).
## - Com loja (shop_id): depois do encontro, falar abre "Conversar / Comprar / Sair" (NpcMenu);
##   Comprar abre a ShopScreen com data/shops/<shop_id>.tres.
## Folha gerada por tools/art/process_art.py `npcs`: scripts/npc/<npc>_sheet.gd (célula, âncora, linhas).

signal talked(dialog_id: String)
## Abriu a tela de compra (para os testes e para quem quiser reagir).
signal shop_opened(screen: ShopScreen)
signal tuning_opened(screen: TuningScreen)
## Um golpe de trabalho caiu (Marta na bigorna).
signal worked(at: Vector2)

const SHEET_SCALE := 0.5 # a folha tem 2x o tamanho do jogo
## O que a Liriel diz ao oferecer o rito pelo menu (a fala longa é "liriel_rito_oferta").
const RITE_TEXT := "Feche os olhos. Na próxima queda, nada fica para trás."

## "liriel", "elowen" ou "marta": acha a folha, a tabela da folha e as conversas.
@export var npc_id: String = "liriel"
## Parado, olha para a esquerda (a arte olha para a direita).
@export var face_left := false
## Loja (data/shops/<id>.tres). Vazio = só conversa.
@export var shop_id: String = ""
## Afina armas (Marta): marca da história que abre "Afinar" no menu. Vazio = não afina.
@export var tuning_flag: String = ""
## Marcas da história que o NPC comenta uma vez: com a marca e sem ter comentado, falar abre
## "<npc>_<marca>" antes de tudo (ex.: Elowen e o pergaminho da Fenda). Marca "<npc>_<marca>" depois.
@export var reaction_flags: PackedStringArray = []
## Segundos de cada quadro: parado (loop), notou, falando (loop).
@export var idle_times: Array[float] = [0.8, 0.8, 0.8, 0.8]
@export var notice_times: Array[float] = [0.22, 0.3, 0.3]
@export var talk_times: Array[float] = [0.45, 0.5, 0.6, 0.45]
## Trabalha parado (Marta): neste quadro o golpe cai, com este som e uma faísca em `work_point` (olhando para a
## direita). Ao voltar ao trabalho, vira de novo para a bancada. -1 = não trabalha.
@export var work_frame: int = -1
@export var work_sound: StringName = &""
@export var work_point := Vector2.ZERO
## Se esta marca já existe ao entrar na sala, o NPC mudou de lugar e não aparece aqui.
@export var gone_flag: String = ""
## Para encontros de NPC viajante fora do hub: abre este diálogo direto (sem loja) e opcionalmente marca custom_done_flag.
@export var custom_dialog_id: String = ""
@export var custom_done_flag: String = ""
## Marca extra gravada quando um diálogo específico termina (ex.: convite do Ivo -> ivo_no_santuario).
@export var extra_flag_on_dialog: Dictionary = {}

@onready var sprite: Sprite2D = $Sprite2D
@onready var frame_timer: Timer = $FrameTimer
@onready var notice_area: Area2D = $NoticeArea
@onready var prompt: WorldPrompt = $Prompt

var anim := ""
var _frame := 0
var _step := 1 # 1 para frente, -1 de trás para frente (voltando a ficar parado)
var _loop := false
var _player: Node2D = null
## Tela aberta por este NPC (conversa, menu ou loja); null = nenhuma.
var _box: Node = null
var _sheet: Dictionary = {} # constantes da folha (CELL, ANCHOR, ROWS, IDLE, NOTICE, TALK)
var _fluid_time: float = 0.0
var _pop_x: float = 1.0
var _pop_y: float = 1.0

func _ready() -> void:
	if gone_flag != "" and GameManager.has_flag(gone_flag):
		queue_free()
		return
	_sheet = (load("res://scripts/npc/%s_sheet.gd" % npc_id) as GDScript).get_script_constant_map()
	sprite.texture = load("res://assets/sprites/npc/%s.png" % npc_id)
	sprite.hframes = _cols()
	sprite.vframes = 3
	sprite.centered = false
	GroundShadow.attach(self, 48.0, 10.0, 0.0, 0.44)
	sprite.scale = Vector2.ONE * SHEET_SCALE
	sprite.offset = -(_sheet["ANCHOR"] as Vector2)
	frame_timer.timeout.connect(_next_frame)
	frame_timer.timeout.connect(_update_prompt)
	notice_area.body_entered.connect(_on_body_entered)
	notice_area.body_exited.connect(_on_body_exited)
	sprite.flip_h = face_left
	_apply_flip()
	play(_sheet["IDLE"], true)
	_update_prompt()

func _process(delta: float) -> void:
	_fluid_time += delta
	_pop_x = lerpf(_pop_x, 1.0, minf(delta * 10.0, 1.0))
	_pop_y = lerpf(_pop_y, 1.0, minf(delta * 10.0, 1.0))
	var rate := 3.0 if _box != null else 1.9
	var amp := 0.018 if _box != null else 0.013
	var b := sin(_fluid_time * rate) * amp
	sprite.scale = Vector2((1.0 - b * 0.55) * _pop_x, (1.0 + b) * _pop_y) * SHEET_SCALE

func _pop(sx: float, sy: float) -> void:
	_pop_x = sx
	_pop_y = sy

func first_talk_id() -> String:
	# O Ivo, se o caderno chega antes da primeira fala, reconhece a letra na hora.
	if npc_id == "ivo" and GameManager.has_flag("caderno_do_ivo"):
		return "ivo_caderno_do_ivo"
	return npc_id + "_encontro"

func play(anim_name: String, loop: bool, backwards: bool = false) -> void:
	anim = anim_name
	_loop = loop
	_step = -1 if backwards else 1
	_show(_count() - 1 if backwards else 0)

## Pode conversar agora? (player perto, já em pé, sem conversa aberta)
func can_talk() -> bool:
	return _player != null and _box == null and anim == _sheet["TALK"]

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and can_talk() and (_player as Player).can_rest():
		get_viewport().set_input_as_handled()
		talk()

## Falar (E / Y): com loja e depois do encontro, abre o menu; senão, a conversa (também nos testes).
func talk() -> void:
	_pop(0.95, 1.06)
	if custom_dialog_id != "":
		open_dialog(custom_dialog_id)
		return
	var reaction := pending_reaction()
	if reaction != "" and GameManager.has_flag(first_talk_id()):
		open_dialog(reaction)
	elif (shop_id != "" or can_tune()) and GameManager.has_flag(first_talk_id()):
		open_menu()
	else:
		open_dialog()

## "Conversar / Comprar / Sair", com uma saudação curta em cima (data/dialog/<npc>_saudacao.tres).
func open_menu() -> void:
	var options: Array = [[&"talk", "Conversar"]]
	if shop_id != "":
		options.append([&"shop", "Comprar"])
	if can_tune():
		options.append([&"tune", "Afinar"])
	if npc_id == RiteOfRelief.NPC and RiteOfRelief.can_offer():
		options.append([&"rite", "Rito do Alívio"])
	var menu := NpcMenu.open(get_tree(), _keeper_name(), options, DialogData.next_line_of("%s_saudacao" % npc_id))
	_box = menu
	menu.chosen.connect(_on_menu_chosen)
	_hold_while_open()

func _on_menu_chosen(option: StringName) -> void:
	_box = null
	match option:
		&"talk":
			open_dialog()
		&"shop":
			open_shop()
		&"tune":
			open_tuning()
		&"rite":
			open_rite()
		_:
			_on_ui_closed()

func _keeper_name() -> String:
	if shop_id == "":
		return DialogData.find(first_talk_id()).speaker
	return ShopData.find(shop_id).keeper_name

func can_tune() -> bool:
	return tuning_flag != "" and GameManager.has_flag(tuning_flag)

func open_tuning() -> void:
	if _player == null:
		_on_ui_closed()
		return
	var screen := TuningScreen.open(get_tree(), _keeper_name(), _player as Player)
	_box = screen
	screen.closed.connect(_on_ui_closed)
	_hold_while_open()
	tuning_opened.emit(screen)

## Rito do Alívio (só a Liriel; RiteOfRelief): receber ou sair. Ninguém diz que é errado.
func open_rite() -> void:
	var menu := NpcMenu.open(get_tree(), _keeper_name(), [[&"accept", "Receber o rito"]], RITE_TEXT)
	_box = menu
	menu.chosen.connect(_on_rite_chosen)
	_hold_while_open()

func _on_rite_chosen(option: StringName) -> void:
	_box = null
	if option == &"accept":
		RiteOfRelief.accept()
		get_tree().call_group("rest_menu", "show_banner", "Rito do Alívio", "Na próxima queda, o Eco não cai")
	_on_ui_closed()

func open_shop() -> void:
	var shop := ShopData.find(shop_id)
	if shop == null or _player == null:
		_on_ui_closed()
		return
	var screen := ShopScreen.open(get_tree(), shop, _player as Player)
	_box = screen
	screen.closed.connect(_on_ui_closed)
	_hold_while_open()
	shop_opened.emit(screen)

## Conversa de reação ainda não vista ("" = nenhuma).
func pending_reaction() -> String:
	for flag in reaction_flags:
		var dialog_id := "%s_%s" % [npc_id, flag]
		if GameManager.has_flag(flag) and not GameManager.has_flag(dialog_id):
			return dialog_id
	return ""

## Abre a conversa certa (ou a pedida).
func open_dialog(forced_id: String = "") -> void:
	var dialog_id := first_talk_id()
	if forced_id != "":
		dialog_id = forced_id
	elif GameManager.has_flag(first_talk_id()):
		var talks := NpcTalks.find(npc_id)
		dialog_id = talks.next() if talks != null else ""
	var data := DialogData.find(dialog_id)
	if data == null:
		return
	var box := DialogBox.open(get_tree(), data)
	_box = box
	box.closed.connect(_on_talk_closed.bind(dialog_id))
	_hold_while_open()

## Com uma tela aberta (jogo pausado) o NPC continua animando, virado para o player.
func _hold_while_open() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_face_player()
	_update_prompt()

func _on_talk_closed(dialog_id: String) -> void:
	if dialog_id == first_talk_id() or (dialog_id != "" and dialog_id == pending_reaction()):
		GameManager.set_flag(dialog_id)
	if custom_done_flag != "" and dialog_id == custom_dialog_id:
		GameManager.set_flag(custom_done_flag)
		GameManager.save_progress()
	if extra_flag_on_dialog.has(dialog_id):
		var extra := str(extra_flag_on_dialog[dialog_id])
		if extra != "":
			GameManager.set_flag(extra)
			GameManager.save_progress()
	var talks := NpcTalks.find(npc_id)
	if talks != null:
		talks.heard(dialog_id)
	_on_ui_closed()
	talked.emit(dialog_id)

func _on_ui_closed() -> void:
	_box = null
	process_mode = Node.PROCESS_MODE_INHERIT
	if _player == null:
		_sit_back()
	_update_prompt()

func _update_prompt() -> void:
	if can_talk():
		prompt.show_text("Falar", true)
	else:
		prompt.visible = false

func _cols() -> int:
	return int(_sheet.get("COLS", 4))

func _strike() -> void:
	var at := to_global(Vector2(-work_point.x if sprite.flip_h else work_point.x, work_point.y))
	AudioManager.play(work_sound, at)
	_pop(1.07, 0.94)
	worked.emit(at)

func _count() -> int:
	return int(_sheet["ROWS"][anim][1])

func _times() -> Array[float]:
	if anim == _sheet["IDLE"]:
		return idle_times
	if anim == _sheet["NOTICE"]:
		return notice_times
	return talk_times

func _show(i: int) -> void:
	_frame = i
	sprite.frame = int(_sheet["ROWS"][anim][0]) * _cols() + i
	if i == work_frame and anim == _sheet["IDLE"]:
		_strike()
	var times := _times()
	frame_timer.start(times[i % times.size()])

func _next_frame() -> void:
	var nxt := _frame + _step
	if nxt >= 0 and nxt < _count():
		_show(nxt)
	elif _loop:
		_show(0)
	elif anim == _sheet["NOTICE"]:
		if _step > 0:
			play(_sheet["TALK"], true) # terminou de levantar: em pé, gesticulando
		else:
			if work_frame >= 0:
				sprite.flip_h = face_left
				_apply_flip()
			play(_sheet["IDLE"], true) # voltou a rezar / ler / trabalhar
	else:
		frame_timer.stop()

func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	_player = body
	_face_player()
	if anim == _sheet["IDLE"] or (anim == _sheet["NOTICE"] and _step < 0):
		_pop(0.94, 1.07)
		play(_sheet["NOTICE"], false)
	_update_prompt()

func _on_body_exited(body: Node2D) -> void:
	if body != _player:
		return
	_player = null
	if _box == null:
		_sit_back()
	_update_prompt()

## Volta a ficar parado: a animação de "notou" de trás para frente.
func _sit_back() -> void:
	if anim == _sheet["TALK"] or anim == _sheet["NOTICE"]:
		play(_sheet["NOTICE"], false, true)

func _face_player() -> void:
	if _player != null:
		sprite.flip_h = _player.global_position.x < global_position.x
		_apply_flip()

## Virado, a âncora espelha: o ponto do chão continua embaixo da cabeça.
func _apply_flip() -> void:
	var cell: Vector2 = _sheet["CELL"]
	var anchor: Vector2 = _sheet["ANCHOR"]
	sprite.offset.x = -(cell.x - anchor.x) if sprite.flip_h else -anchor.x
