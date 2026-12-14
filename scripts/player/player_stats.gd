extends Resource
class_name PlayerStats

@export var vigor: int = 12
@export var stamina: int = 11
@export var strength: int = 12
@export var dexterity: int = 11
@export var intelligence: int = 10
@export var faith: int = 9
## Começa em 1 (Vagante Cinzento, GDD 4.2); cada ponto comprado na Âncora de Eco soma 1.
@export var level: int = 1

func get_max_hp() -> int:
	return 100 + vigor * 20

func get_max_stamina() -> int:
	return 50 + stamina * 10

func get_max_mana() -> int:
	return 20 + (intelligence + faith) * 4

## Para o save.
func to_dict() -> Dictionary:
	return {
		"level": level, "vigor": vigor, "stamina": stamina, "strength": strength,
		"dexterity": dexterity, "intelligence": intelligence, "faith": faith,
	}

func from_dict(data: Dictionary) -> void:
	for key: String in to_dict():
		if data.has(key):
			set(key, int(data[key]))