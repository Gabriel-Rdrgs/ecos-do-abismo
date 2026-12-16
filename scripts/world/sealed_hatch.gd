extends Area2D
class_name SealedHatch

## Alçapão selado no teto: atalho que só abre do OUTRO lado (de cima), como a porta de um lado só.
## Os tiles do teto continuam sólidos; aqui fica só o desenho do alçapão (na origem, a face de baixo do
## teto) e a zona no chão embaixo dele (Mask 1), que mostra "Não abre deste lado".
## A abertura por cima entra quando a sala de cima existir (no Santuário: a Biblioteca Queimada, F4).

@export var width_tiles: int = 4
## Distância do teto até o chão embaixo (px): onde fica a zona e a placa.
@export var floor_depth: float = 320.0

const PROMPT_SCENE: PackedScene = preload("res://scenes/world/world_prompt.tscn")
## Arte (A5): laje com o selo da Lótus e luz vazando pelas frestas, esticada na largura do alçapão.
const ART: Texture2D = preload("res://assets/sprites/world/santuario/alcapao.png")

var prompt: WorldPrompt

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width_tiles * 32.0 + 48.0, 96.0)
	shape.shape = rect
	shape.position = Vector2(0, floor_depth - 48.0)
	add_child(shape)
	prompt = PROMPT_SCENE.instantiate()
	prompt.position = Vector2(0, floor_depth - 84.0)
	add_child(prompt)
	body_entered.connect(func(body: Node2D) -> void:
		if body is Player:
			prompt.show_text("Não abre deste lado", false))
	body_exited.connect(func(body: Node2D) -> void:
		if body is Player:
			prompt.visible = false)

func _draw() -> void:
	var w := width_tiles * 32.0
	var h := w * ART.get_height() / ART.get_width()
	draw_texture_rect(ART, Rect2(-w / 2.0, 6.0 - h, w, h), false) # embutido no teto, sobra um pouco embaixo
