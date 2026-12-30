extends Area2D
class_name ElowenSilenceSpot

## Mecânica de Companhia/Silêncio da Elowen (Cavernas K6 — Salão dos Espelhos; sistema_quests.md §3.4 etapa 4).
## O jogador não precisa lutar nem trazer item: basta permanecer em silêncio (IDLE) ao lado da Elowen
## por `still_time` segundos. Névoa calma pintada sobe entre vocês, a música abaixa suavemente e ela
## fala espontaneamente, gravando `DONE_FLAG` no save.

signal silence_completed

const DONE_FLAG := "elowen_espelho_silencio"
const DIALOG_ID := "elowen_espelho_silencio"
const TEX_MIST: Texture2D = preload("res://assets/vfx/vfx_nevoa_rastro.png")

@export var still_time: float = 3.0
@export var radius: float = 128.0

var npc: TalkingNpc = null
var _player: Player = null
var _still_acc: float = 0.0
var _triggered: bool = false
var _motes: CPUParticles2D = null

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(radius * 2.0, 96.0)
	shape.shape = box
	shape.position = Vector2(0, -48)
	add_child(shape)

	_motes = CPUParticles2D.new()
	_motes.texture = TEX_MIST
	_motes.emitting = false
	_motes.amount = 14
	_motes.lifetime = 2.2
	_motes.position = Vector2(0, -28)
	_motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_motes.emission_rect_extents = Vector2(56, 28)
	_motes.direction = Vector2.UP
	_motes.spread = 24.0
	_motes.gravity = Vector2(0, -14)
	_motes.initial_velocity_min = 6.0
	_motes.initial_velocity_max = 18.0
	_motes.angle_max = 360.0
	_motes.scale_amount_min = 0.05
	_motes.scale_amount_max = 0.13
	_motes.color = Color(0.55, 0.92, 0.90, 0.55)
	var fade := Gradient.new()
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.6), Color(1, 1, 1, 0)])
	fade.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	_motes.color_ramp = fade
	add_child(_motes)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	if _triggered or _player == null or GameManager.has_flag(DONE_FLAG):
		_set_motes(false)
		return
	var in_dialog := npc != null and npc._box != null
	if not in_dialog and _player.state == Player.State.IDLE and _player.is_on_floor():
		_still_acc += delta
		_set_motes(true)
		if _still_acc >= still_time:
			complete_silence()
	else:
		_still_acc = maxf(_still_acc - delta * 2.0, 0.0)
		_set_motes(_still_acc > 0.35)

func complete_silence() -> void:
	if _triggered:
		return
	_triggered = true
	_set_motes(false)
	GameManager.set_flag(DONE_FLAG)
	GameManager.save_progress()
	if npc != null:
		npc.custom_dialog_id = DIALOG_ID
		npc.custom_done_flag = DONE_FLAG
		npc.open_dialog(DIALOG_ID)
	silence_completed.emit()

func _set_motes(on: bool) -> void:
	if _motes != null and _motes.emitting != on:
		_motes.emitting = on

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		_still_acc = 0.0
		_set_motes(false)
