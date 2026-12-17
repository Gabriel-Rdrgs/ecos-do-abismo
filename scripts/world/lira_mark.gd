extends Area2D
class_name LiraMark

## Marca de trilha da Lira, a irmã do Cálamo (roteiro_subtexto.md, 3.8, "As marcas da Lira"): um círculo com
## uma flecha, riscado na pedra. Cada marca fica logo depois de um lugar onde o Cálamo voltou e ela seguiu.
## Existe desde o começo: com o player perto aparece "Olhar"; E marca `flag_id` na história (vai no save) e
## mostra o letreiro. O Cálamo reage quando o arco chega nela (fases em data/talks/calamo.tres).
## O risco é desenhado aqui (pedra arranhada, brilho teal fraco que pulsa), sem arte.
## Origem no chão; o risco fica `mark_height` px acima. Nós: CollisionShape2D, Prompt (WorldPrompt).
## Layer 0 / Mask 1: só detecta o player.

signal read

@export var flag_id: String = "lira_marca_1"
## Para onde a flecha aponta, em graus (0 = direita, -90 = para cima).
@export var arrow_angle: float = -90.0
@export var mark_height: float = 40.0
@export var radius: float = 11.0
## Largura da zona onde aparece "Olhar" (px). Estreita quando há outra coisa perto (a lápide da Fenda).
@export var zone_width: float = 120.0

const SCRATCH := Color(0.86, 0.82, 0.72, 0.85) ## off-white envelhecido (risco na pedra)
const SHADOW := Color(0.12, 0.11, 0.1, 0.55) ## o fundo do risco
const GLOW := Color(0.35, 0.85, 0.8) ## teal espectral (eco)

@onready var prompt: WorldPrompt = $Prompt

var _player: Player = null
## Força do brilho (0..1), animada por um Tween.
var glow: float = 0.3:
	set(value):
		glow = value
		queue_redraw()

func _ready() -> void:
	var shape := ($CollisionShape2D as CollisionShape2D).shape.duplicate() as RectangleShape2D
	shape.size.x = zone_width
	($CollisionShape2D as CollisionShape2D).shape = shape
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	var pulse := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	pulse.tween_property(self, "glow", 0.7, 1.8)
	pulse.tween_property(self, "glow", 0.25, 1.8)

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		look()

## Olhar a marca (também usado pelos testes).
func look() -> void:
	GameManager.set_flag(flag_id)
	get_tree().call_group("rest_menu", "show_banner", "Uma marca riscada na pedra", "Um círculo com uma flecha")
	read.emit()

func _draw() -> void:
	var c := Vector2(0, -mark_height)
	var dir := Vector2.RIGHT.rotated(deg_to_rad(arrow_angle))
	draw_circle(c, radius * 2.2, Color(GLOW, 0.10 * glow))
	draw_circle(c, radius * 1.4, Color(GLOW, 0.12 * glow))
	for pass_i in 2: # sombra do sulco embaixo, risco claro por cima
		var col := SHADOW if pass_i == 0 else SCRATCH
		var o := Vector2(1, 1) if pass_i == 0 else Vector2.ZERO
		draw_arc(c + o, radius, 0.3, TAU - 0.2, 20, col, 2.0) # o círculo não fecha (feito à mão)
		var tail := c + o - dir * radius * 0.6
		var tip := c + o + dir * radius * 2.4
		draw_line(tail, tip, col, 2.0)
		draw_line(tip, tip - dir.rotated(0.55) * 7.0, col, 2.0)
		draw_line(tip, tip - dir.rotated(-0.55) * 7.0, col, 2.0)
	draw_line(c + dir * radius * 1.2, c + dir * radius * 2.4, Color(GLOW, 0.5 * glow), 1.0)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		prompt.show_text("Olhar", true)

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		prompt.visible = false
