extends Node
class_name PlayerBelt

## Cinto do Eco-Vagante (lojas_santuario.md, seção 10). A Lasca de Âmbar é sempre o 1º item;
## depois vêm os consumíveis que o player tem (ConsumableData.ORDER), no máximo MAX_SLOTS no total.
## - F / direcional → troca para o próximo (switch_item); direcional ← volta (switch_item_prev);
## - Q / X ("heal") usa o escolhido: âmbar cura (PlayerAmber); consumível faz o efeito dele.
## Acabou o consumível: o cinto volta para o âmbar. As quantidades ficam na bolsa (autoload Inventory):
## vão no save e não voltam ao descansar nem somem ao morrer. Usar um consumível trava por um instante
## (o mesmo tempo da magia).
## A HUD escuta `changed`.

signal changed
## Usou um consumível (para som/testes).
signal used(item_id: String)

const AMBER := "lasca_de_ambar"
const MAX_SLOTS := 4

var player: Player
var _selected := AMBER

func setup(owner_player: Player) -> void:
	player = owner_player
	player.amber.shards_changed.connect(func(_c: int, _m: int) -> void: changed.emit())
	Inventory.changed.connect(_on_inventory_changed)

func _on_inventory_changed(_item_id: String) -> void:
	changed.emit()

# --- Consultas ---

## O que está no cinto agora, na ordem: âmbar e os consumíveis que tem (até MAX_SLOTS).
func slots() -> Array[String]:
	var list: Array[String] = [AMBER]
	for id in ConsumableData.ORDER:
		if count(id) > 0 and list.size() < MAX_SLOTS:
			list.append(id)
	return list

func selected() -> String:
	return _selected if slots().has(_selected) else AMBER

func count(item_id: String) -> int:
	if item_id == AMBER:
		return player.amber.current_shards
	return Inventory.count(item_id)

## Quantos ainda cabem (0 = cheio).
func room_for(item_id: String) -> int:
	return Inventory.room_for(item_id) if ConsumableData.find(item_id) != null else 0

# --- Mudanças ---

func add(item_id: String, amount: int = 1) -> int:
	if ConsumableData.find(item_id) == null:
		return 0
	return Inventory.add(item_id, amount)

func cycle(step: int = 1) -> void:
	var list := slots()
	if list.size() < 2:
		return
	var i := list.find(selected())
	_selected = list[posmod(i + step, list.size())]
	AudioManager.play(&"ui_move")
	changed.emit()

## Q / X: usa o item escolhido.
func use_selected() -> void:
	var item := selected()
	if item == AMBER:
		player.amber.try_use()
	else:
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
	return { "selected": _selected }

func from_dict(data: Dictionary) -> void:
	_selected = str(data.get("selected", AMBER))
	changed.emit()
