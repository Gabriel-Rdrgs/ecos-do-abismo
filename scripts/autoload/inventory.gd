extends Node

## Bolsa do Eco-Vagante (autoload "Inventory"; docs/02_technical/inventario.md, seção 2.2).
## Dono das QUANTIDADES do que se junta e se gasta: consumíveis (Agulhas, sebos) e materiais (Âmbar de Colosso).
## Não guarda: Eco (é do player e cai na morte), Lascas de Âmbar (são vida: PlayerAmber), Memórias e
## Habilidades (componentes do player) nem itens de marca da história (mapas, pergaminho: ItemData.owned_flag).
## Por ser autoload, atravessa a troca de sala sozinho. Vai no save (GameManager: "inventory").
## Quem mostra quantidades escuta `changed`.

signal changed(item_id: String)

const AMBER_RAW := "ambar_de_colosso"
const UNLIMITED := 9999

## { id: quantidade } (só ids com quantidade > 0).
var _counts: Dictionary = {}

func count(item_id: String) -> int:
	return int(_counts.get(item_id, 0))

## Quantos ainda cabem (max_carry 0 = sem limite).
func room_for(item_id: String) -> int:
	var item := ItemCatalog.find(item_id)
	if item == null:
		return 0
	if item.max_carry <= 0:
		return UNLIMITED
	return maxi(item.max_carry - count(item_id), 0)

## Põe até `amount` (o que couber). Devolve quantos entraram.
func add(item_id: String, amount: int = 1) -> int:
	var added := mini(amount, room_for(item_id))
	if added <= 0:
		return 0
	_counts[item_id] = count(item_id) + added
	changed.emit(item_id)
	return added

## Tira `amount`. false (e não tira nada) se não tiver tudo isso.
func remove(item_id: String, amount: int = 1) -> bool:
	if amount <= 0 or count(item_id) < amount:
		return false
	set_count(item_id, count(item_id) - amount)
	return true

func set_count(item_id: String, amount: int) -> void:
	if amount > 0:
		_counts[item_id] = amount
	else:
		_counts.erase(item_id)
	changed.emit(item_id)

## Tem o item? (quantidade > 0 ou, para itens de marca, a marca da história).
func owns(item_id: String) -> bool:
	if count(item_id) > 0:
		return true
	var item := ItemCatalog.find(item_id)
	return item != null and item.owned_by_flags()

## O que o jogador tem nas categorias pedidas, na ordem da tela (ItemCatalog.ORDER).
func items(categories: Array[ItemData.Category]) -> Array[ItemData]:
	var list: Array[ItemData] = []
	for item in ItemCatalog.all(categories):
		if owns(item.id):
			list.append(item)
	return list

# --- Save ---

func reset() -> void:
	_counts.clear()
	changed.emit("")

func to_dict() -> Dictionary:
	return {"counts": _counts.duplicate()}

func from_dict(data: Dictionary) -> void:
	_counts.clear()
	var saved: Variant = data.get("counts", {})
	if saved is Dictionary:
		for id: Variant in saved:
			if int(saved[id]) > 0 and ItemCatalog.find(str(id)) != null:
				_counts[str(id)] = int(saved[id])
	changed.emit("")

## Save versão 2: as quantidades ficavam no player ("belt".counts e "amber_raw").
func migrate_v2(player_data: Dictionary) -> void:
	_counts.clear()
	var belt: Variant = player_data.get("belt", {})
	if belt is Dictionary and (belt as Dictionary).get("counts") is Dictionary:
		var counts: Dictionary = (belt as Dictionary)["counts"]
		for id: Variant in counts:
			if int(counts[id]) > 0 and ItemCatalog.find(str(id)) != null:
				_counts[str(id)] = int(counts[id])
	var raw := int(player_data.get("amber_raw", 0))
	if raw > 0:
		_counts[AMBER_RAW] = raw
	changed.emit("")
