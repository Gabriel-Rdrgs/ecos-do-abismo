extends Node
class_name PlayerBelt

## Cinto do Eco-Vagante (lojas_santuario.md, seção 10; inventario.md, seção 2.3): MAX_SLOTS espaços que o
## jogador escolhe (tela do inventário, aba Consumíveis). A Lasca de Âmbar começa no 1º espaço e pode sair.
## Comprar um consumível que não está no cinto equipa sozinho se houver espaço vazio.
## Item equipado que acabou fica no espaço (apagado na tela) e o giro pula ele.
## - F / direcional → troca para o próximo (switch_item); direcional ← volta (switch_item_prev);
## - Q / X ("heal") usa o escolhido: âmbar cura (PlayerAmber); consumível faz o efeito dele.
## Acabou o consumível: o cinto passa para o próximo. As quantidades ficam na bolsa (autoload Inventory):
## vão no save e não voltam ao descansar nem somem ao morrer. Usar um consumível trava por um instante
## (o mesmo tempo da magia).
## A HUD escuta `changed`.

signal changed
## Usou um consumível (para som/testes).
signal used(item_id: String)

const AMBER := "lasca_de_ambar"
const MAX_SLOTS := 5
const EMPTY := ""

var player: Player
## Espaços do cinto, na ordem (EMPTY = vazio). Sempre MAX_SLOTS posições.
var equipped: Array[String] = _default_equipped()
var _selected := AMBER

func setup(owner_player: Player) -> void:
	player = owner_player
	player.amber.shards_changed.connect(func(_c: int, _m: int) -> void: changed.emit())
	Inventory.changed.connect(_on_inventory_changed)

func _on_inventory_changed(_item_id: String) -> void:
	changed.emit()

# --- Consultas ---

## O que F alterna agora, na ordem do cinto: o âmbar (se equipado, mesmo sem lascas) e os consumíveis
## equipados que ainda têm.
func slots() -> Array[String]:
	var list: Array[String] = []
	for id in equipped:
		if id == AMBER or (id != EMPTY and count(id) > 0):
			list.append(id)
	return list

## O item escolhido ("" se o cinto não tem nada para usar).
func selected() -> String:
	var list := slots()
	if list.has(_selected):
		return _selected
	return list[0] if not list.is_empty() else EMPTY

func is_equipped(item_id: String) -> bool:
	return equipped.has(item_id)

## Espaço do item (-1 se não está no cinto).
func slot_of(item_id: String) -> int:
	return equipped.find(item_id)

## Primeiro espaço vazio (-1 se o cinto está cheio).
func free_slot() -> int:
	return equipped.find(EMPTY)

func count(item_id: String) -> int:
	if item_id == AMBER:
		return player.amber.current_shards
	return Inventory.count(item_id)

## Quantos ainda cabem (0 = cheio).
func room_for(item_id: String) -> int:
	return Inventory.room_for(item_id) if ConsumableData.find(item_id) != null else 0

# --- Mudanças ---

## Põe consumíveis na bolsa (compra). Se não está no cinto e há espaço vazio, equipa.
func add(item_id: String, amount: int = 1) -> int:
	if ConsumableData.find(item_id) == null:
		return 0
	var added := Inventory.add(item_id, amount)
	if added > 0 and not is_equipped(item_id) and free_slot() >= 0:
		equip(item_id, free_slot())
	return added

## Põe o item no espaço `slot` (se ele já estava em outro espaço, troca de lugar com o que estiver lá).
func equip(item_id: String, slot: int) -> bool:
	if slot < 0 or slot >= MAX_SLOTS or not _can_equip(item_id):
		return false
	var old := slot_of(item_id)
	if old >= 0:
		equipped[old] = equipped[slot]
	equipped[slot] = item_id
	changed.emit()
	return true

## Tira do cinto (o espaço fica vazio; o item continua na bolsa).
func unequip(item_id: String) -> bool:
	var slot := slot_of(item_id)
	if slot < 0:
		return false
	equipped[slot] = EMPTY
	changed.emit()
	return true

func _can_equip(item_id: String) -> bool:
	return item_id == AMBER or ConsumableData.find(item_id) != null

func cycle(step: int = 1) -> void:
	var list := slots()
	if list.size() < 2:
		return
	var i := list.find(selected())
	_selected = list[posmod(i + step, list.size())]
	AudioManager.play(&"ui_move")
	changed.emit()

## Q / X: usa o item escolhido (cinto vazio: nada).
func use_selected() -> void:
	var item := selected()
	if item == AMBER:
		player.amber.try_use()
	elif item != EMPTY:
		use(item)

## Usa um consumível. false se não deu (não tem, ou o player está ocupado).
func use(item_id: String) -> bool:
	var data := ConsumableData.find(item_id)
	if data == null or count(item_id) <= 0:
		return false
	if not player.can_cast_spell or player.is_dashing or player.is_dead:
		return false
	match data.effect:
		ConsumableData.Effect.THROW:
			if not _throw(data):
				return false
		ConsumableData.Effect.ENCHANT:
			player.buffs.start_enchant(data.enchant_type, data.duration, 0.0, data.enchant_flat)
	Inventory.remove(item_id)
	if data.use_sound != &"":
		AudioManager.play(data.use_sound, player.global_position)
	player.can_cast_spell = false # trava curta (o tempo da magia), com a pose de conjurar
	player.spell_cooldown_timer.start()
	used.emit(item_id)
	changed.emit()
	return true

func _throw(data: ConsumableData) -> bool:
	var projectile := data.projectile.instantiate() as EcoProjectile if data.projectile != null else null
	if projectile == null:
		return false
	player.magic.update_spawn_point_direction()
	projectile.caster_stats = player.stats
	projectile.direction = player.facing_direction
	projectile.global_position = player.spell_spawn_point.global_position
	player.get_tree().current_scene.add_child(projectile)
	return true

# --- Save ---

## Só o que é do cinto: as quantidades vão no save do Inventory.
func to_dict() -> Dictionary:
	return { "equipped": equipped.duplicate(), "selected": _selected }

## Save sem "equipped" (antes do cinto equipável): monta como era (âmbar + os consumíveis que tem).
func from_dict(data: Dictionary) -> void:
	_selected = str(data.get("selected", AMBER))
	var saved: Variant = data.get("equipped")
	equipped = _default_equipped()
	if saved is Array:
		for i in mini((saved as Array).size(), MAX_SLOTS):
			var id := str(saved[i])
			equipped[i] = id if _can_equip(id) and not equipped.slice(0, i).has(id) else EMPTY
	else:
		var i := 1
		for id in ConsumableData.ORDER:
			if count(id) > 0 and i < MAX_SLOTS:
				equipped[i] = id
				i += 1
	changed.emit()

static func _default_equipped() -> Array[String]:
	var list: Array[String] = [AMBER]
	for i in MAX_SLOTS - 1:
		list.append(EMPTY)
	return list
