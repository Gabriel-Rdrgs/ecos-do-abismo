extends Area2D
class_name StillWater

## Água parada (roteiro_subtexto.md, 3.8, arco da Elowen, etapa 2): a fonte da academia dos Oráculos, no
## Pântano (dev, 17/12). Ainda sem sala: entra quando o Pântano for feito, junto com o pedido da Elowen.
## Com o Frasco de Cristal (marca `needs_flag`) e ainda sem a água (marca `fill_flag`), o player perto vê
## "Encher" e, apertando "interact", marca `fill_flag` na história (vai no save) e vê o letreiro do item.
## Sem o frasco, é só água: não mostra nada. Origem embaixo, no meio da bacia; a água cobre os pés do player.
## Nós: Water (Polygon2D), Surface (Line2D), CollisionShape2D, Prompt (WorldPrompt).
## Na fonte do Pântano a água que se vê é a da pintura (`pantano_fonte.png`). O retângulo e a linha ficam
## desligados: vazavam da bacia (dev, 27/12). A área continua valendo para "Encher".
## Layer 0 / Mask 1: só detecta o player.

signal filled

## Marca que dá o frasco vazio (a conversa do pedido da Elowen).
@export var needs_flag: String = "elowen_pedido_frasco"
## Marca de "frasco cheio": o item Frasco com Água Parada aparece no inventário.
@export var fill_flag: String = "agua_parada"
## Item cujo nome aparece no letreiro.
@export var filled_item_id: String = "frasco_com_agua"
@export var banner_subtitle: String = "Leve para a Sábia Elowen"

@onready var surface: Line2D = $Surface
@onready var prompt: WorldPrompt = $Prompt

var _player: Player = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	var shimmer := surface.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	shimmer.tween_property(surface, "modulate:a", 0.35, 2.2)
	shimmer.tween_property(surface, "modulate:a", 0.9, 2.2)

## Dá para encher agora? (tem o frasco vazio)
func can_fill() -> bool:
	return GameManager.has_flag(needs_flag) and not GameManager.has_flag(fill_flag)

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or not can_fill() or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		fill()

## Enche o frasco (também usado pelos testes).
func fill() -> void:
	if not can_fill():
		return
	GameManager.set_flag(fill_flag)
	_update_prompt()
	var item := ItemData.find(filled_item_id)
	get_tree().call_group("rest_menu", "show_banner", item.display_name if item != null else "", banner_subtitle)
	filled.emit()

func _update_prompt() -> void:
	if _player != null and can_fill():
		prompt.show_text("Encher", true)
	else:
		prompt.visible = false

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		_update_prompt()

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		_update_prompt()
