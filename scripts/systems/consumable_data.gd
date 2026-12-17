extends ItemData
class_name ConsumableData

## Um consumível do cinto (lojas_santuario.md, seção 10): comprado numa loja, gasto ao usar,
## não volta ao descansar (só a Lasca de Âmbar volta). Arquivos em data/consumables/<id>.tres.
## Usar: Q / X com ele escolhido no cinto (F / direcional ← → troca). Ver PlayerBelt.
## Herda de ItemData (id, nome, ícone, descrição, lore, max_carry, categoria CONSUMABLE).

## &"throw": arremessa `projectile` (o dano fica nos exports da cena).
## &"enchant": encanta a espada com `enchant_flat` de dano `enchant_type` por `duration` segundos.
enum Effect { THROW, ENCHANT }

@export var effect: Effect = Effect.THROW
@export var projectile: PackedScene
@export var enchant_type: Damage.Type = Damage.Type.MAGIC
@export var enchant_flat: int = 12
@export var duration: float = 30.0
## Som ao usar (AudioManager).
@export var use_sound: StringName = &""

const CONSUMABLE_FOLDER := "res://data/consumables/"

func _init() -> void:
	category = Category.CONSUMABLE
	max_carry = 3 # a loja não vende além disso

static func find(item_id: String) -> ConsumableData:
	var path := CONSUMABLE_FOLDER + item_id + ".tres"
	if not ResourceLoader.exists(path):
		return null
	return load(path) as ConsumableData

## Todos, na ordem do cinto (a ordem da lista abaixo).
const ORDER: Array[String] = ["agulhas_de_cristal", "sebo_consagrado", "sebo_de_lampadario"]
