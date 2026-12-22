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
## Últimos Ecos absorvidos (ids de LastEchoes; diretrizes HK, 9.2). Troque a lista, não a altere no lugar: a
## cópia dos atributos pode dividir a mesma lista com o original.
@export var last_echoes: Array[String] = []

const HP_PER_ECHO: int = 10

func get_max_hp() -> int:
	return 100 + vigor_hp(vigor) + last_echoes.size() * HP_PER_ECHO

## Vida que o Vigor dá, com retorno menor: +20 por ponto até 20, +10 de 21 a 35, +4 acima.
static func vigor_hp(value: int) -> int:
	return 20 * mini(value, 20) + 10 * clampi(value - 20, 0, 15) + 4 * maxi(value - 35, 0)

func get_max_stamina() -> int:
	return 50 + stamina * 10

func get_max_mana() -> int:
	return 20 + (intelligence + faith) * 4

## Para o save.
func to_dict() -> Dictionary:
	return {
		"level": level, "vigor": vigor, "stamina": stamina, "strength": strength,
		"dexterity": dexterity, "intelligence": intelligence, "faith": faith,
		"last_echoes": last_echoes.duplicate(),
	}

func from_dict(data: Dictionary) -> void:
	for key: String in to_dict():
		if data.has(key) and key != "last_echoes":
			set(key, int(data[key]))
	var ids: Array[String] = []
	if data.get("last_echoes") is Array:
		for id: Variant in data["last_echoes"]:
			ids.append(str(id))
	last_echoes = ids