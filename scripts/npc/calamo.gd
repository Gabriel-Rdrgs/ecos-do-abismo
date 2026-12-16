extends Node2D
class_name Calamo

## Cálamo, o Cartógrafo (docs/01_game_design/mapa_no_jogo.md, seção 3). Aparece na banca do Santuário
## (NpcSpot "cartografo"). Conversa (DialogBox) com E / Y; a loja vem depois.
## - 1º encontro: sentado desenhando. Quando o player chega perto, leva um susto e fica em pé, abraçado na
##   prancheta, até o fim da visita. Marca a história ("calamo_met", vai para o save).
## - Já conhecido: espera em pé, virado para o player, e gesticula enquanto ele está perto.
## - Falar: a 1ª conversa ("calamo_encontro") dá os mapas do Santuário e das Ruínas (CartographerMaps) e
##   salva; depois ele repete, em roda, as conversas curtas "calamo_conversa_1..3".
## Folha gerada por tools/art/process_art.py `calamo` (CalamoSheet: célula, âncora no chão, linhas).

signal met
signal talked(dialog_id: String)

const FLAG := "calamo_met"
const FLAG_MAPS := "calamo_mapas"
const FIRST_TALK := "calamo_encontro"
const TALKS: Array[String] = ["calamo_conversa_1", "calamo_conversa_2", "calamo_conversa_3"]
const SHEET_SCALE := 0.5 # a folha tem 2x o tamanho do jogo
## Segundos de cada quadro.
const FRAME_TIME := {
	"desenhando": [0.9, 0.7, 1.8, 0.8], # o 3º é a olhada assustada por cima do ombro
	"susto": [0.16, 0.24, 0.4],
	"falando": [0.35, 0.4, 0.6, 0.4],
}
@onready var sprite: Sprite2D = $Sprite2D
@onready var frame_timer: Timer = $FrameTimer
@onready var notice_area: Area2D = $NoticeArea
@onready var prompt: WorldPrompt = $Prompt

var anim := ""
var _frame := 0
var _loop := false
var _player: Node2D = null
var _box: DialogBox = null
static var _talk_index := 0 # roda entre as conversas curtas (não vai para o save)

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
	if GameManager.has_flag(FLAG):
		play("falando", false)
		_stop_at(0)
	else:
		play("desenhando", true)

func play(anim_name: String, loop: bool) -> void:
	anim = anim_name
	_loop = loop
	_show(0)

func is_met() -> bool:
	return GameManager.has_flag(FLAG)

## Pode conversar agora? (player perto, o susto já acabou, sem conversa aberta)
func can_talk() -> bool:
	return _player != null and _box == null and not (anim == "susto" and _frame < 2) and anim != "desenhando"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and can_talk() and (_player as Player).can_rest():
		get_viewport().set_input_as_handled()
		talk()

## Abre a conversa certa (também usado pelos testes).
func talk() -> void:
	var dialog_id := FIRST_TALK
	if GameManager.has_flag(FLAG_MAPS):
		dialog_id = TALKS[_talk_index % TALKS.size()]
		_talk_index += 1
	var data := DialogData.find(dialog_id)
	if data == null:
		return
	_box = DialogBox.open(get_tree(), data)
	_box.closed.connect(_on_talk_closed.bind(dialog_id))
	process_mode = Node.PROCESS_MODE_ALWAYS # continua animando com o jogo pausado
	if anim == "falando":
		_face_player()
		play("falando", true)
	_update_prompt()

func _on_talk_closed(dialog_id: String) -> void:
	_box = null
	process_mode = Node.PROCESS_MODE_INHERIT
	if dialog_id == FIRST_TALK:
		for area: String in ["santuario", "ruinas"]:
			CartographerMaps.give(area)
		GameManager.set_flag(FLAG_MAPS)
		GameManager.save_progress()
	if anim == "falando" and _player == null:
		_stop_at(0)
	_update_prompt()
	talked.emit(dialog_id)

func _update_prompt() -> void:
	if can_talk():
		prompt.show_text("Falar", true)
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
	if anim == "desenhando":
		GameManager.set_flag(FLAG)
		play("susto", false)
		met.emit()
	elif anim == "falando":
		_face_player()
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
