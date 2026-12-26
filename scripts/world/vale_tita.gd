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

var _player: Player = null
var _prompt: WorldPrompt = null
var _box: DialogBox = null
var _awake: bool = false
var _pulse: float = 0.0

func _ready() -> void:
	z_index = -2
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(140, 96)
	shape.shape = rect
	shape.position = Vector2(0, -48)
	add_child(shape)

	_prompt = PROMPT_SCENE.instantiate() as WorldPrompt
	_prompt.name = "Prompt"
	_prompt.position = Vector2(0, -112)
	_prompt.visible = false
	add_child(_prompt)

	_refresh_state()

func _process(delta: float) -> void:
	var now_awake := is_awake()
	if now_awake != _awake:
		_awake = now_awake
		_refresh_prompt()
		queue_redraw()
	if _awake:
		_pulse += delta * 1.4
		queue_redraw()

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
	_refresh_prompt()
	queue_redraw()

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

## Visual provisório do olho colossal esculpido na rocha (fechado → aberto com íris teal).
func _draw() -> void:
	var center := Vector2(0, -64)
	var rim_outer := Color(0.24, 0.27, 0.25, 0.95)
	var rim_stone := Color(0.42, 0.46, 0.42, 0.96)
	var lid_color := Color(0.35, 0.38, 0.35, 0.98)
	var crack_color := Color(0.14, 0.16, 0.15, 0.95)

	# Moldura oval de pedra do olho colossal
	var outer := _almond(center, 74.0, 38.0)
	draw_colored_polygon(outer, rim_outer)
	draw_polyline(outer, crack_color, 2.5, true)

	var inner := _almond(center, 62.0, 28.0)
	if not _awake:
		# Olho fechado: pálpebra de pedra com fenda horizontal selada
		draw_colored_polygon(inner, lid_color)
		draw_polyline(inner, rim_stone, 2.0, true)
		draw_line(center + Vector2(-56, 2), center + Vector2(56, 2), crack_color, 3.0)
		draw_line(center + Vector2(-28, -14), center + Vector2(-18, 2), crack_color, 1.5)
		draw_line(center + Vector2(22, 2), center + Vector2(30, 15), crack_color, 1.5)
	else:
		# Olho aberto: cavidade escura + íris teal espectral que respira devagar
		var breath := 0.85 + 0.15 * sin(_pulse)
		draw_colored_polygon(inner, Color(0.06, 0.11, 0.12, 0.98))
		draw_circle(center + Vector2(0, 3), 24.0, Color(0.20, 0.68, 0.68, 0.22 * breath))
		draw_circle(center + Vector2(0, 3), 17.0, Color(0.36, 0.86, 0.84, 0.82 * breath))
		draw_circle(center + Vector2(0, 3), 8.0, Color(0.78, 0.98, 0.96, 0.95 * breath))
		draw_circle(center + Vector2(0, 4), 4.0, Color(0.08, 0.16, 0.18, 0.95))
		draw_polyline(inner, rim_stone, 2.2, true)

static func _almond(center: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var steps := 12
	for i: int in range(steps + 1):
		var t := float(i) / float(steps)
		var x := lerpf(-rx, rx, t)
		var y := -sin(t * PI) * ry
		pts.append(center + Vector2(x, y))
	for i: int in range(steps - 1, 0, -1):
		var t := float(i) / float(steps)
		var x := lerpf(-rx, rx, t)
		var y := sin(t * PI) * ry
		pts.append(center + Vector2(x, y))
	return pts
