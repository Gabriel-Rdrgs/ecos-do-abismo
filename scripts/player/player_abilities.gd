extends Node
class_name PlayerAbilities

## Habilidades de movimento ganhas no mundo (como o Dash, na Galeria das Ruínas).
## Até ganhar, a tecla não faz nada. Vão no save (GameManager._player_data).

signal ability_unlocked(id: StringName)

const DASH: StringName = &"dash"

## Habilidades que o player já tem ao começar (vazio no jogo; a cena de teste dá o Dash).
@export var starting_abilities: Array[StringName] = []

var _unlocked: Array[StringName] = []

func _ready() -> void:
	_unlocked = starting_abilities.duplicate()

func has(id: StringName) -> bool:
	return _unlocked.has(id)

func unlock(id: StringName) -> void:
	if has(id):
		return
	_unlocked.append(id)
	ability_unlocked.emit(id)

## Para o save.
func to_list() -> Array[String]:
	var list: Array[String] = []
	for id in _unlocked:
		list.append(String(id))
	return list

func from_list(list: Array) -> void:
	_unlocked.clear()
	for id: Variant in list:
		_unlocked.append(StringName(str(id)))
