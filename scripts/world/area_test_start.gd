extends Node
class_name AreaTestStart

## Só para testar no editor: quando uma sala é aberta sozinha (F6), o Eco-Vagante chega com o que já teria
## nessa altura do jogo. Vindo do jogo de verdade (título, save ou outra sala), não faz nada; na versão exportada, também não.
## Enquanto vale, descansar ou morrer grava num arquivo à parte (SaveManager.sandbox): o save de verdade fica intocado.
## Ponha como ÚLTIMO filho da sala: roda depois do Player e antes do Room.

@export var abilities: Array[StringName] = [&"dash", &"garra"]
@export var vigor: int = 30
@export var strength: int = 22

func _ready() -> void:
	if not opened_alone():
		return
	SaveManager.sandbox = true
	var player := get_node_or_null(^"../Player") as Player
	if player == null:
		return
	for id in abilities:
		player.abilities.unlock(id)
	player.stats.vigor = maxi(player.stats.vigor, vigor)
	player.stats.strength = maxi(player.stats.strength, strength)
	player.apply_stats()

## Nenhuma sala antes desta e nenhum save sendo carregado.
func opened_alone() -> bool:
	return OS.has_feature("editor") and GameManager.visited_rooms.is_empty() and not GameManager.is_loading_save()
