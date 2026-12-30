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
const SHEET: Texture2D = preload("res://assets/sprites/npc/vale_gorm_sheet.png")
const IDLE_SEQ: Array[int] = [0, 1, 2, 3, 2, 1]
const DEMO_SEQ: Array[int] = [4, 5, 6, 7]

var _player: Player = null
var _prompt: WorldPrompt = null
var _box: DialogBox = null
var _sprite: Sprite2D = null
var _anim_t: float = 0.0
var _breath_t: float = 0.0
var _demo_index: int = -1
var _base_scale := Vector2(1.0 / 3.0, 1.0 / 3.0)
var _base_pos := Vector2(0, -50)

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	_sprite = Sprite2D.new()
	_sprite.name = "Sprite2D"
	_sprite.texture = SHEET
	_sprite.hframes = 4
	_sprite.vframes = 2
	_sprite.frame = 0
	_sprite.scale = _base_scale
	_sprite.position = _base_pos
	add_child(_sprite)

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

func _process(delta: float) -> void:
	if _sprite == null:
		return
	_anim_t += delta
	_breath_t += delta * (2.6 if _box != null else 1.7)
	var b := sin(_breath_t) * (0.022 if _box != null else 0.014)
	_sprite.scale = Vector2(_base_scale.x * (1.0 - b * 0.45), _base_scale.y * (1.0 + b))
	_sprite.position.y = _base_pos.y - b * 48.0
	if _demo_index >= 0:
		var step := int(_anim_t / 0.22)
		if step >= DEMO_SEQ.size():
			_demo_index = -1
			_anim_t = 0.0
			_sprite.frame = 0
		else:
			if step == 2 and _demo_index < 2:
				AudioManager.play(&"vale_pedra_quebra", global_position)
				ValeRollingStone.dust(get_parent(), global_position + Vector2(18, -6), 14, 0.0)
			_demo_index = step
			_sprite.frame = DEMO_SEQ[step]
	else:
		_sprite.frame = IDLE_SEQ[int(_anim_t / 0.28) % IDLE_SEQ.size()]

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
	_demo_index = 0
	_anim_t = 0.0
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
