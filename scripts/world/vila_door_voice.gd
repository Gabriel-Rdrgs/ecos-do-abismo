extends Area2D
class_name VilaDoorVoice

## Voz atrás de uma porta (ou janela, ou grade) da Vila Cerrada. Com o player perto aparece "Escutar"
## (WorldPrompt + ActionPrompt: a tecla troca sozinha para o botão do controle); apertando "interact" abre a
## conversa data/dialog/<dialog_id>.tres na caixa de diálogo (DialogBox). Ninguém abre a porta.
## Fala alternativa (`alt_dialog_id`): quando a marca `alt_flag` existe, ou quando o nó `alt_when_gone` (ex.: o
## portão de V1) já não está na sala (aberto). Layer 0 / Mask 1: só detecta o player.
## Nós: CollisionShape2D (zona) e Prompt (WorldPrompt), criados pelo gerador.

@export var dialog_id: String = ""
@export var alt_dialog_id: String = ""
@export var alt_flag: String = ""
@export var alt_when_gone: NodePath

@onready var prompt: WorldPrompt = $Prompt

var _player: Player = null
var _box: DialogBox = null
var _had_alt_node: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_had_alt_node = not alt_when_gone.is_empty() and get_node_or_null(alt_when_gone) != null

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _box != null or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		listen()

## A conversa que vale agora.
func current_dialog_id() -> String:
	if alt_dialog_id.is_empty():
		return dialog_id
	if not alt_flag.is_empty() and GameManager.has_flag(alt_flag):
		return alt_dialog_id
	if not alt_when_gone.is_empty() and get_node_or_null(alt_when_gone) == null:
		return alt_dialog_id # o portão já foi aberto (nesta visita ou antes)
	return dialog_id

## Escuta (também usado pelos testes).
func listen() -> void:
	var data := DialogData.find(current_dialog_id())
	if data == null:
		return
	prompt.hide()
	_box = DialogBox.open(get_tree(), data)
	_box.closed.connect(_on_box_closed)

func _on_box_closed() -> void:
	_box = null
	if _player != null:
		prompt.show_text("Escutar", true)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		if _box == null:
			prompt.show_text("Escutar", true)

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		prompt.hide()
