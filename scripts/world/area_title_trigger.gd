extends Area2D
class_name AreaTitleTrigger

## Mostra o letreiro da área (AreaTitle) na primeira vez que o player passa por aqui. Depois vira
## "coletado" (vai no próximo save): ao voltar, não aparece de novo. Area2D Mask 1.

@export var title: String = ""
@export var subtitle: String = ""

var _shown: bool = false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if _shown or not body is Player:
		return
	_shown = true
	AreaTitle.show_title(get_parent(), title, subtitle)
	GameManager.mark_collected(self)

func has_shown() -> bool:
	return _shown
