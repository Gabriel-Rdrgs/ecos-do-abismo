extends Area2D
class_name SecretHush

## Silêncio num segredo (diretrizes HK, 10.4): dentro da câmara atrás de uma parede falsa a música some devagar; ficam só
## o vento e os sons do lugar. Na saída ela volta de onde estava. Mask 1 (o player).
## Quem cria é a BreakableWall com `secret_rect` (toda câmara secreta, de qualquer área): nada a pôr na sala.

const FADE_OUT := 1.4
const FADE_IN := 2.2

## `rect` no espaço de `parent`.
static func add_to(parent: Node, rect: Rect2, node_name: String) -> void:
	var hush := SecretHush.new()
	hush.name = node_name
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	hush.position = rect.get_center()
	hush.add_child(shape)
	parent.add_child.call_deferred(hush) # a parede ainda está no _ready dela

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	body_entered.connect(func(body: Node2D) -> void:
		if body is Player:
			AudioManager.hush_music(true, FADE_OUT))
	body_exited.connect(func(body: Node2D) -> void:
		if body is Player:
			AudioManager.hush_music(false, FADE_IN))

func _exit_tree() -> void:
	AudioManager.hush_music(false, FADE_IN) # saiu da sala (porta, morte) ainda lá dentro
