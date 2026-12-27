extends Node

## A cova da M6 avisa quando a névoa some (o Rei caiu). Um som no lugar, uma vez por save.
## O som grande da reserva fica para o dev escolher; por agora usa o fôlego que acabou de parar.

const FLAG := "pantano_cova_avisada"

func _ready() -> void:
	if not GameManager.has_flag("pantano_respiracao_parada") or GameManager.has_flag(FLAG):
		return
	GameManager.set_flag(FLAG)
	var pit := get_parent().get_node_or_null("NevoaDaCova") as Node2D
	var at := pit.global_position if pit != null else Vector2.ZERO
	AudioManager.play(&"pantano_expira", at, -4.0)
