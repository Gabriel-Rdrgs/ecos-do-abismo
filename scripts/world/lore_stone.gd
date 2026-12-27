extends Area2D
class_name LoreStone

## Lápide com inscrição (a estela de runa azul das Ruínas). Com o player perto aparece "E  Ler";
## apertando "interact" abre a tela de leitura (LorePanel) com o texto de data/lore/<lore_id>.tres.
## A runa pulsa devagar (o Sprite2D "Rune", somado, por cima da arte).
## Nós: Sprite2D, Rune, CollisionShape2D, Prompt (placa + tecla + texto).
## Layer 0 / Mask 1: só detecta o player.

signal read

## Id do texto (arquivo data/lore/<id>.tres).
@export var lore_id: String = ""
## Depois desta marca, a leitura usa `after_lore_id` (o verso da página).
@export var after_flag: String = ""
@export var after_lore_id: String = ""

@onready var prompt: Node2D = $Prompt
@onready var rune: Sprite2D = $Rune

var _player: Player = null
var _panel: LorePanel = null

func _ready() -> void:
	prompt.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	var pulse := rune.create_tween().set_loops()
	pulse.tween_property(rune, "modulate:a", 0.15, 1.6).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(rune, "modulate:a", 0.55, 1.6).set_trans(Tween.TRANS_SINE)

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _panel != null or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		open_text()

## Abre a tela de leitura (também usado pelos testes).
func open_text() -> void:
	var id := lore_id
	if after_flag != "" and after_lore_id != "" and GameManager.has_flag(after_flag):
		id = after_lore_id
	var data := LoreData.find(id)
	if data == null:
		return
	prompt.visible = false
	_panel = LorePanel.open(get_tree(), data)
	_panel.closed.connect(_on_panel_closed)
	read.emit()

func _on_panel_closed() -> void:
	_panel = null
	prompt.visible = _player != null

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		prompt.visible = _panel == null

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		prompt.visible = false
