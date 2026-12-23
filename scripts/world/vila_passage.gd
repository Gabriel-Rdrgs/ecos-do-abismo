extends Area2D
class_name VilaPassage

## Passagem que se usa com "interact" (Vila Cerrada): a porta arrombada da casa do Coletor (V2, "Entrar") e a
## escada no alto do poço do porão (V4, "Subir"). Com o player perto aparece o aviso (WorldPrompt + ActionPrompt:
## a tecla troca sozinha para o botão do controle); apertando, a tela escurece e ele vai para `target_entry`
## de `target_scene` (GameManager.change_room, sem andar para o lado). Layer 0 / Mask 1: só detecta o player.
## Atalho que se abre de um lado só (o alçapão da ronda, V5): com `open_flag`, a passagem começa fechada (grade deitada no
## chão). No lado de `unlocks`, [interact] a abre para sempre; no outro, só diz `locked_text`. `mouth_art`: a boca aberta.
## Nós: CollisionShape2D (zona) e Prompt (WorldPrompt), criados pelo gerador (build_vila.gd, passage()).

@export_file("*.tscn") var target_scene: String = ""
@export var target_entry: StringName = &""
## Texto do aviso ("Entrar", "Subir"...).
@export var verb: String = "Entrar"
@export_group("Atalho")
@export var open_flag: String = ""
@export var unlocks: bool = false
@export var locked_text: String = "Não abre deste lado"
@export var mouth_art: Texture2D
## Onde fica o chão dentro da arte (px da textura, a partir do topo).
@export var mouth_floor: float = 60.0
@export_group("")

const GRATE_SIZE := Vector2(58, 7)
const IRON := Color(0.2, 0.17, 0.16)
const IRON_LIGHT := Color(0.42, 0.36, 0.32)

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

func is_open() -> bool:
	return open_flag.is_empty() or GameManager.has_flag(open_flag)

## Passa, ou abre o alçapão se ainda está fechado deste lado (também usado pelos testes).
func use() -> void:
	if not is_open():
		if unlocks:
			_unlock()
		return
	if target_scene.is_empty():
		push_warning("[VilaPassage] %s sem target_scene." % name)
		return
	prompt.hide()
	GameManager.change_room(target_scene, target_entry, 0)

func _unlock() -> void:
	GameManager.set_flag(open_flag)
	GameManager.save_progress()
	AudioManager.play(&"door_open", global_position)
	GameFeel.shake(2.0, 0.15)
	queue_redraw()
	_show_prompt()

func _show_prompt() -> void:
	if is_open():
		prompt.show_text(verb, true)
	elif unlocks:
		prompt.show_text("Abrir o alçapão", true)
	else:
		prompt.show_text(locked_text, false)

func _draw() -> void:
	if mouth_art == null:
		return
	if is_open():
		var size := mouth_art.get_size() * 0.5
		draw_texture_rect(mouth_art, Rect2(Vector2(-size.x / 2.0, -mouth_floor * 0.5), size), false, Color(0.82, 0.84, 0.88))
		return
	var frame := Rect2(-GRATE_SIZE.x / 2.0, -3.0, GRATE_SIZE.x, GRATE_SIZE.y)
	draw_rect(frame, IRON)
	for i in 8:
		var x := frame.position.x + 5.0 + i * 7.0
		draw_line(Vector2(x, frame.position.y + 1.0), Vector2(x - 2.0, frame.end.y - 1.0), IRON_LIGHT, 1.5)
	draw_line(frame.position, Vector2(frame.end.x, frame.position.y), IRON_LIGHT, 1.0)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		_show_prompt()

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		prompt.hide()
