extends Area2D
class_name WeaponStone

## A pedra com uma arma cravada (Vila Cerrada, V4: o Machado de Ásper, atrás do Carrasco). Com o player perto
## aparece o aviso (WorldPrompt + ActionPrompt: a tecla troca sozinha para o botão do controle):
## - antes de `unlock_flag` (o Carrasco vencido): "Olhar" (a conversa `look_dialog`);
## - depois: "Puxar": a pedra treme, o machado sai e faz a cerimônia de item (ItemGetSequence) e abre a tela
##   de "Nova arma" (a AbilityGetScreen com o letreiro trocado). O eco aprende a forma (PlayerWeapons.learn:
##   não equipa; a troca é na Âncora), marca `taken_flag` na história e salva;
## - pega: a pedra fica vazia (na volta também) e "Olhar" mostra `empty_dialog`.
## Layer 0 / Mask 1: só detecta o player. Nós: CollisionShape2D, Stone (Sprite2D), AxeVisual (Node2D com o
## Sprite2D do machado, escondido até puxar), Prompt (WorldPrompt).

const PICKUP_VFX: PackedScene = preload("res://scenes/vfx/vfx_eco_impact.tscn")
const ART_FULL: Texture2D = preload("res://assets/sprites/world/vila/pedra_machado.png")
const ART_EMPTY: Texture2D = preload("res://assets/sprites/world/vila/pedra_vazia.png")
const TEAL := Color(0.45, 0.95, 0.9)
## Quanto tempo a pedra treme antes de o machado sair (o som `weapon_get` tem a batida forte em 0,8 s).
const TREMOR_TIME := 0.8
## A base da arte afunda um pouco no chão (px da imagem: o tufo de mato embaixo).
const SINK := 6.0

@export var weapon_id: StringName = &"machado_de_asper"
@export var taken_flag: String = "machado_de_asper"
@export var unlock_flag: String = "carrasco_vencido"
@export var look_dialog: String = "vila_pedra_olhar"
@export var empty_dialog: String = "vila_pedra_vazia"
## Texto da tela de "Nova arma" (funcional: o que é e onde se troca).
@export_multiline var screen_text: String = "Lento e pesado: quebra postura e parede rachada num golpe. Equipe na Âncora, em Arma."

@onready var stone: Sprite2D = $Stone
@onready var axe_visual: Node2D = $AxeVisual
@onready var prompt: WorldPrompt = $Prompt

var _player: Player = null
var _box: DialogBox = null
var _pulling: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	axe_visual.hide()
	_heal()
	_show_stone()


func is_taken() -> bool:
	return GameManager.has_flag(taken_flag)


func can_pull() -> bool:
	return not is_taken() and GameManager.has_flag(unlock_flag)


func verb() -> String:
	return "Puxar" if can_pull() else "Olhar"


func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _box != null or _pulling or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		use()


## Olha ou puxa (também usado pelos testes).
func use() -> void:
	if _player == null:
		_player = GameManager.current_player()
	if can_pull():
		pull()
	else:
		look()


func look() -> void:
	var data := DialogData.find(empty_dialog if is_taken() else look_dialog)
	if data == null:
		return
	prompt.hide()
	_box = DialogBox.open(get_tree(), data)
	_box.closed.connect(_on_box_closed)


## A cerimônia: a pedra treme, racha e o machado sai.
func pull() -> void:
	if _pulling or not can_pull() or _player == null:
		return
	_pulling = true
	prompt.hide()
	AudioManager.play(&"weapon_get", global_position) # estalo, raspagem e, em 0,8 s, a lâmina solta e o anel
	GameFeel.shake(3.0, TREMOR_TIME)
	var tween := create_tween()
	for i in 7:
		tween.tween_property(stone, "position:x", 1.5 if i % 2 == 0 else -1.5, TREMOR_TIME / 7.0)
	tween.tween_property(stone, "position:x", 0.0, 0.03)
	tween.tween_callback(_release)


func _release() -> void:
	_player.weapons.learn(weapon_id)
	GameManager.set_flag(taken_flag)
	GameManager.save_progress()
	GameFeel.shake(8.0, 0.35) # o som da saída já está no weapon_get (tocado no pull)
	_set_art(ART_EMPTY)
	axe_visual.show()
	var seq := ItemGetSequence.play(self, axe_visual, _player, TEAL, PICKUP_VFX)
	seq.finished.connect(_on_absorbed)


## O machado entrou no eco: a tela de "Nova arma".
func _on_absorbed() -> void:
	var weapon := WeaponData.find(weapon_id)
	if weapon != null:
		var screen := AbilityGetScreen.open(get_tree(), weapon.display_name, screen_text,
			weapon.emblem if weapon.emblem != null else weapon.icon, [], weapon.lore)
		screen._kicker.text = "NOVA ARMA"
		screen.closed.connect(_on_screen_closed)
	else:
		_on_screen_closed()


func _on_screen_closed() -> void:
	_pulling = false
	if _player != null:
		prompt.show_text(verb(), true)


## Save com a marca mas sem a arma (ou o contrário): acerta os dois.
func _heal() -> void:
	var player := GameManager.current_player()
	if player == null:
		return
	if is_taken() and not player.weapons.knows(weapon_id):
		player.weapons.learn(weapon_id)
	elif not is_taken() and player.weapons.knows(weapon_id):
		GameManager.set_flag(taken_flag)


func _show_stone() -> void:
	_set_art(ART_EMPTY if is_taken() else ART_FULL)


## As duas artes têm tamanhos diferentes: as duas com a base no chão (origem do nó) e centradas.
func _set_art(art: Texture2D) -> void:
	stone.texture = art
	stone.centered = false
	stone.offset = Vector2(-art.get_width() / 2.0, -art.get_height() + SINK)


func _on_box_closed() -> void:
	_box = null
	if _player != null:
		prompt.show_text(verb(), true)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		if _box == null and not _pulling:
			prompt.show_text(verb(), true)


func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		prompt.hide()
