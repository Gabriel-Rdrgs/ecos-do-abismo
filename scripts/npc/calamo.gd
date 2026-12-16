extends Node2D
class_name Calamo

## Cálamo, o Cartógrafo (docs/01_game_design/mapa_no_jogo.md, seção 3). Aparece na banca do Santuário
## (NpcSpot "cartografo"). Por enquanto só presença: conversa e loja vêm com o sistema de NPC.
## - 1º encontro: sentado desenhando. Quando o player chega perto, leva um susto e fica em pé, abraçado na
##   prancheta, até o fim da visita. Marca a história ("calamo_met", vai para o save).
## - Já conhecido: espera em pé, virado para o player, e gesticula enquanto ele está perto.
## Folha gerada por tools/art/process_art.py `calamo` (CalamoSheet: célula, âncora no chão, linhas).

signal met

const FLAG := "calamo_met"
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

var anim := ""
var _frame := 0
var _loop := false
var _player: Node2D = null

func _ready() -> void:
	sprite.hframes = 4
	sprite.vframes = 3
	sprite.centered = false
	sprite.scale = Vector2.ONE * SHEET_SCALE
	sprite.offset = -CalamoSheet.ANCHOR
	frame_timer.timeout.connect(_next_frame)
	notice_area.body_entered.connect(_on_body_entered)
	notice_area.body_exited.connect(_on_body_exited)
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

func _on_body_exited(body: Node2D) -> void:
	if body != _player:
		return
	_player = null
	if anim == "falando":
		_stop_at(0)

func _face_player() -> void:
	if _player != null:
		sprite.flip_h = _player.global_position.x < global_position.x
		# virado, a âncora espelha: o ponto do chão continua embaixo das botas
		sprite.offset.x = -(CalamoSheet.CELL.x - CalamoSheet.ANCHOR.x) if sprite.flip_h else -CalamoSheet.ANCHOR.x
