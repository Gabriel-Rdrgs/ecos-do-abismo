extends Area2D
class_name ValeTita

## O Titã Remanescente (Vale dos Colossos, C5 Rosto de Pedra; proposta_vale.md §7 e §8).
## O olho do Colosso começa fechado; quando o Eco do Colosso Veloz para de correr
## (marca `veloz_mao_dada`), o olho desperta com brilho teal, o Titã fala devagar e
## concede +2 de Força permanente (salvo em PlayerStats e protegido pela flag `tita_bencao_str`).
## Visual provisório em _draw() até chegar ZT1 (tita_olho_tira.png) em prompts_assets_faltantes_vale.md.

signal blessing_granted

const WAKE_FLAG := ValeFootprint.CALM_FLAG
const BLESSING_FLAG := "tita_bencao_str"
const STR_BONUS: int = 2
const PROMPT_SCENE: PackedScene = preload("res://scenes/world/world_prompt.tscn")
const EYE_SHEET: Texture2D = preload("res://assets/sprites/world/vale/tita_olho_sheet.png")

var _player: Player = null
var _prompt: WorldPrompt = null
var _box: DialogBox = null
var _sprite: Sprite2D = null
var _awake: bool = false
var _open_t: float = 0.0
var _pulse: float = 0.0

func _ready() -> void:
	z_index = -2
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	_sprite = Sprite2D.new()
	_sprite.name = "Sprite2D"
	_sprite.texture = EYE_SHEET
	_sprite.hframes = 4
	_sprite.vframes = 1
	_sprite.frame = 0
	_sprite.scale = Vector2(0.46, 0.46)
	_sprite.position = Vector2(0, -68)
	add_child(_sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(140, 96)
	shape.shape = rect
	shape.position = Vector2(0, -48)
	add_child(shape)

	_prompt = PROMPT_SCENE.instantiate() as WorldPrompt
	_prompt.name = "Prompt"
	_prompt.position = Vector2(0, -138)
	_prompt.visible = false
	add_child(_prompt)

	_refresh_state()

func _process(delta: float) -> void:
	var now_awake := is_awake()
	if now_awake != _awake:
		_awake = now_awake
		_open_t = 0.0
		_refresh_prompt()
	if _sprite == null:
		return
	if not _awake:
		_sprite.frame = 0
		_sprite.modulate = Color.WHITE
	else:
		_open_t += delta
		var frame := mini(3, 1 + int(_open_t / 0.28))
		_sprite.frame = frame
		if frame == 3:
			_pulse += delta * 1.4
			var glow := 1.0 + 0.07 * sin(_pulse)
			_sprite.modulate = Color(glow * 0.98, glow, glow)
		else:
			_sprite.modulate = Color.WHITE

## Retorna true depois que o jogador deu a mão ao Eco do Colosso Veloz.
func is_awake() -> bool:
	return GameManager.has_flag(WAKE_FLAG)

## Retorna true depois que o Titã já entregou o bônus permanente de +2 Força.
func has_blessed() -> bool:
	return GameManager.has_flag(BLESSING_FLAG)

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _box != null or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		interact(_player)

## Interage com o olho do Titã (também chamado pelos testes).
func interact(player: Player) -> void:
	if _box != null or player == null:
		return
	_refresh_state()
	if _prompt != null:
		_prompt.visible = false

	var data := DialogData.new()
	var should_bless := false
	if not _awake:
		data.speaker = ""
		data.lines = PackedStringArray([
			"A pálpebra de pedra está fechada e coberta de poeira antiga.",
			"Mas a rocha aqui é morna — e lá no fundo, alguma coisa ainda escuta."
		])
	elif not has_blessed():
		should_bless = true
		data.speaker = "O Titã Remanescente"
		data.lines = PackedStringArray([
			"...Parou.",
			"Ele correu tanto tempo em volta de mim que eu quase esqueci o silêncio.",
			"Nós tentamos guardar o que os outros não podiam carregar. Caímos de olhos abertos... mas ainda consigo ver quem chega.",
			"Tome o que resta do meu peso, pequeno Eco. A estrada adiante ainda é longa."
		])
	else:
		data.speaker = "O Titã Remanescente"
		data.lines = PackedStringArray([
			"Descanse lá dentro, onde o vento não entra, sempre que precisar.",
			"Eu ainda fico acordado um pouco mais."
		])

	_box = DialogBox.open(get_tree(), data)
	if _box != null:
		_box.closed.connect(_on_dialog_closed.bind(player, should_bless), CONNECT_ONE_SHOT)

## Entrega o bônus permanente de +2 Força (STR) e salva (chamado no fim da 1ª fala desperta ou por testes).
func grant_blessing(player: Player) -> void:
	if player == null or has_blessed():
		return
	player.stats.strength += STR_BONUS
	player.apply_stats()
	GameManager.set_flag(BLESSING_FLAG)
	GameManager.save_progress()
	AudioManager.play(&"ability_get", global_position)
	var menu := get_tree().get_first_node_in_group("rest_menu")
	if menu != null and menu.has_method("show_banner"):
		menu.call("show_banner", "Bênção do Titã", "+%d de Força permanente" % STR_BONUS)
	blessing_granted.emit()

func _on_dialog_closed(player: Player, should_bless: bool) -> void:
	_box = null
	if should_bless:
		grant_blessing(player)
	_refresh_prompt()

func _refresh_state() -> void:
	_awake = is_awake()
	if _sprite != null:
		_sprite.frame = 3 if (_awake and has_blessed()) else (1 if _awake else 0)
	_refresh_prompt()

func _refresh_prompt() -> void:
	if _prompt == null:
		return
	if _player == null or _box != null:
		_prompt.visible = false
		return
	_prompt.show_action(&"interact", "Falar" if _awake else "Olhar")

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		_refresh_state()

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		if _prompt != null:
			_prompt.visible = false
