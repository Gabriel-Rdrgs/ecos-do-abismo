extends Area2D
class_name VilaPassage

## Passagem que se usa com "interact" (Vila Cerrada): a porta arrombada da casa do Coletor (V2, "Entrar") e a
## escada no alto do poço do porão (V4, "Subir"). Com o player perto aparece o aviso (WorldPrompt + ActionPrompt:
## a tecla troca sozinha para o botão do controle); apertando, a tela escurece e ele vai para `target_entry`
## de `target_scene` (GameManager.change_room, sem andar para o lado). Layer 0 / Mask 1: só detecta o player.
## Nós: CollisionShape2D (zona) e Prompt (WorldPrompt), criados pelo gerador (build_vila.gd, passage()).

@export_file("*.tscn") var target_scene: String = ""
@export var target_entry: StringName = &""
## Texto do aviso ("Entrar", "Subir"...).
@export var verb: String = "Entrar"

@onready var prompt: WorldPrompt = $Prompt

var _player: Player = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		use()

## Passa (também usado pelos testes).
func use() -> void:
	if target_scene.is_empty():
		push_warning("[VilaPassage] %s sem target_scene." % name)
		return
	prompt.hide()
	GameManager.change_room(target_scene, target_entry, 0)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		prompt.show_text(verb, true)

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		prompt.hide()
