extends Area2D
class_name VaganteHouse

## A casa de um Vagante perdido, na Vila (LostVagantes): o número pintado ao lado da porta e, depois que ele é
## achado, um embrulho na soleira com uma vela. "Pegar" entrega o presente da família (uma vez).
## A janela acesa é da fachada (VilaShutters.keep_lit_flag = "batida_<id>").
## Origem: no chão, na soleira. Layer 0 / Mask 1. Montada pelo gerador da Vila (`vagante_house`).

const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const WOOD := Color(0.2, 0.16, 0.13)
const WOOD_EDGE := Color(0.42, 0.35, 0.27)
const CLOTH := Color(0.55, 0.48, 0.38)
const CLOTH_DARK := Color(0.32, 0.27, 0.22)
const ROPE := Color(0.78, 0.68, 0.48)
const WAX := Color(0.86, 0.8, 0.68)
const LIGHT := Color(1.0, 0.75, 0.4)

@export var lost_id: String = ""
## Onde fica a plaquinha do número, a partir da soleira.
@export var plate_offset: Vector2 = Vector2(26, -52)

var _player: Player
var _time: float = 0.0

@onready var prompt: WorldPrompt = $Prompt

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	var number := Label.new()
	number.name = "Numero"
	number.theme = THEME
	number.text = str(LostVagantes.house(lost_id))
	number.add_theme_font_size_override("font_size", 40)
	number.add_theme_color_override("font_color", Color(0.85, 0.79, 0.66))
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number.size = Vector2(72, 56)
	number.scale = Vector2(0.25, 0.25)
	number.position = plate_offset - Vector2(9, 7)
	add_child(number)
	set_process(has_gift())

func has_gift() -> bool:
	return LostVagantes.gift_waiting(lost_id)

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(plate_offset - Vector2(9, 7), Vector2(18, 14)), WOOD)
	draw_rect(Rect2(plate_offset - Vector2(9, 7), Vector2(18, 14)), WOOD_EDGE, false, 1.0)
	if not has_gift():
		return
	var pulse := 0.85 + 0.15 * sin(_time * 5.0)
	draw_circle(Vector2(11, -13), 22.0 * pulse, Color(LIGHT, 0.1))
	draw_circle(Vector2(11, -13), 11.0 * pulse, Color(LIGHT, 0.16))
	draw_colored_polygon(PackedVector2Array([Vector2(-14, 0), Vector2(-12, -10), Vector2(-5, -12), Vector2(-3, -16),
		Vector2(0, -12), Vector2(5, -9), Vector2(6, 0)]), CLOTH)
	draw_colored_polygon(PackedVector2Array([Vector2(-14, 0), Vector2(-13, -4), Vector2(6, -3), Vector2(6, 0)]), CLOTH_DARK)
	draw_line(Vector2(-7, -11), Vector2(1, -11), ROPE, 1.5)
	draw_rect(Rect2(9, -8, 4, 8), WAX)
	draw_circle(Vector2(11, -11), 1.8, LIGHT)
	draw_colored_polygon(PackedVector2Array([Vector2(9.4, -11), Vector2(11, -11 - 6.0 * pulse), Vector2(12.6, -11)]), LIGHT)

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or not has_gift() or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		take(_player)

## Pega o presente (também usado pelos testes). false se não couber na bolsa.
func take(player: Player) -> bool:
	if not has_gift():
		return false
	if not LostVagantes.give_gift(lost_id, player):
		prompt.show_text("Não cabe na bolsa", false)
		return false
	prompt.hide()
	set_process(false)
	queue_redraw()
	AudioManager.play(&"pickup", global_position)
	get_tree().call_group("rest_menu", "show_banner", "Casa %d" % LostVagantes.house(lost_id), LostVagantes.note(lost_id))
	return true

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		if has_gift():
			prompt.show_text("Pegar", true)

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		prompt.hide()
