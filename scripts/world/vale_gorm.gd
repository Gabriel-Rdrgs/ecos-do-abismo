extends Area2D
class_name ValeGorm

## Gorm, o Quebra-Pedra (Vale dos Colossos, C5 Rosto de Pedra; npcs_interativos.md §1.4).
## Trabalha na boca do Colosso e ensina a Técnica Impacto (segurar golpe pesado no chão e soltar),
## sem custo de Eco, com o teste curto nos 3 pisos rachados da garganta atrás dele.
## Visual provisório desenhado em código até chegarem ZG1–ZG2 em prompts_assets_faltantes_vale.md.

signal taught_impact

const TAUGHT_FLAG := "gorm_ensinou_impacto"
const IMPACT_ABILITY: StringName = &"impacto"
const PROMPT_SCENE: PackedScene = preload("res://scenes/world/world_prompt.tscn")

var _player: Player = null
var _prompt: WorldPrompt = null
var _box: DialogBox = null

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(96, 80)
	shape.shape = rect
	shape.position = Vector2(0, -40)
	add_child(shape)

	_prompt = PROMPT_SCENE.instantiate() as WorldPrompt
	_prompt.name = "Prompt"
	_prompt.position = Vector2(0, -96)
	_prompt.visible = false
	add_child(_prompt)
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _box != null or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		talk(_player)

## Inicia a conversa com o Gorm (também chamado pelos testes).
func talk(player: Player) -> void:
	if _box != null or player == null:
		return
	if _prompt != null:
		_prompt.visible = false
	var data := DialogData.new()
	data.speaker = "Gorm, o Quebra-Pedra"
	var knows := player.abilities.has(IMPACT_ABILITY)
	if not knows:
		data.lines = PackedStringArray([
			"Outro que sobe pelo rosto. Não pise no que ainda estou limpando.",
			"Pedra velha não cede a pressa. Segure o golpe pesado no chão até a lâmina responder — e solte.",
			"A garganta atrás de mim tem três pisos rachados. Desça por eles e veja se o golpe firma."
		])
	elif GameManager.has_flag(ValeFootprint.CALM_FLAG):
		data.lines = PackedStringArray([
			"Ele abriu o olho lá em cima... Passei anos batendo cinzel num rosto vivo.",
			"Larguei a ferramenta no chão. Vá falar com ele antes que eu perca a coragem de ficar aqui."
		])
	elif _throat_cleared():
		data.lines = PackedStringArray([
			"Ouvi daqui. A pedra abriu inteira.",
			"Guarde esse peso no braço. Um dia ainda vou entender por que este rosto parece quente de manhã."
		])
	else:
		data.lines = PackedStringArray([
			"Segure o golpe pesado no chão e solte em cima dos pisos rachados da garganta.",
			"Não tem atalho: só o peso certo parte a pedra."
		])
	_box = DialogBox.open(get_tree(), data)
	if _box != null:
		_box.closed.connect(_on_dialog_closed.bind(player, not knows), CONNECT_ONE_SHOT)

## Libera a Técnica Impacto no player e salva (chamado no fim da 1ª fala ou direto por testes).
func teach_impact(player: Player) -> void:
	if player == null:
		return
	if not player.abilities.has(IMPACT_ABILITY):
		player.abilities.unlock(IMPACT_ABILITY)
	GameManager.set_flag(TAUGHT_FLAG)
	GameManager.save_progress()
	AudioManager.play(&"pickup", global_position)
	var menu := get_tree().get_first_node_in_group("rest_menu")
	if menu != null and menu.has_method("show_banner"):
		menu.call("show_banner", "Técnica aprendida: Impacto", "Segure o golpe pesado no chão e solte")
	taught_impact.emit()

func _on_dialog_closed(player: Player, should_teach: bool) -> void:
	_box = null
	if should_teach:
		teach_impact(player)
	if _player != null and _prompt != null:
		_prompt.show_action(&"interact", "Falar")

func _throat_cleared() -> bool:
	for r: int in [10, 14, 18]:
		var f := get_parent().get_node_or_null("PisoRachado%d" % r)
		if f != null and f.has_method("is_broken") and not bool(f.call("is_broken")):
			return false
	return true

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		if _box == null and _prompt != null:
			_prompt.show_action(&"interact", "Falar")

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		if _prompt != null:
			_prompt.visible = false

## Silhueta provisória do Gorm: entalhador robusto com manto cinza-pedra e marreta apoiada no chão.
func _draw() -> void:
	var cloak := Color(0.32, 0.34, 0.32)
	var cloak_edge := Color(0.18, 0.19, 0.18)
	var helm := Color(0.48, 0.49, 0.46)
	var maul_shaft := Color(0.34, 0.28, 0.22)
	var maul_head := Color(0.42, 0.44, 0.43)
	# Manto largo
	draw_colored_polygon(PackedVector2Array([
		Vector2(-20, 0), Vector2(-18, -52), Vector2(16, -54), Vector2(22, 0)
	]), cloak)
	draw_polyline(PackedVector2Array([
		Vector2(-20, 0), Vector2(-18, -52), Vector2(16, -54), Vector2(22, 0)
	]), cloak_edge, 2.0)
	# Elmo com fenda horizontal
	draw_rect(Rect2(-11, -72, 22, 20), helm)
	draw_line(Vector2(-8, -62), Vector2(6, -62), Color(0.08, 0.09, 0.1), 3.0)
	# Marreta pesada apoiada no chão à frente
	draw_line(Vector2(-24, -6), Vector2(-10, -56), maul_shaft, 4.0)
	draw_rect(Rect2(-34, -18, 22, 16), maul_head)
	draw_rect(Rect2(-34, -18, 22, 16), cloak_edge, false, 1.5)
