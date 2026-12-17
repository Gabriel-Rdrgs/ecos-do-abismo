extends Node
class_name PlayerBelt

## Cinto do Eco-Vagante (lojas_santuario.md, seção 10). A Lasca de Âmbar é sempre o 1º item;
## depois vêm os consumíveis que o player tem (ConsumableData.ORDER), no máximo MAX_SLOTS no total.
## - F / direcional → troca para o próximo (switch_item); direcional ← volta (switch_item_prev);
## - Q / X ("heal") usa o escolhido: âmbar cura (PlayerAmber); consumível faz o efeito dele.
## Acabou o consumível: o cinto volta para o âmbar. Os consumíveis vão no save e não voltam ao
## descansar nem somem ao morrer. Usar um consumível trava por um instante (o mesmo tempo da magia).
## A HUD escuta `changed`.

signal changed
## Usou um consumível (para som/testes).
signal used(item_id: String)

const AMBER := "lasca_de_ambar"
const MAX_SLOTS := 4

var player: Player
## { id do consumível: quantos tem }.
var counts: Dictionary = {}
var _selected := AMBER

func setup(owner_player: Player) -> void:
	player = owner_player
	player.amber.shards_changed.connect(func(_c: int, _m: int) -> void: changed.emit())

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
	return int(counts.get(item_id, 0))

## Quantos ainda cabem (0 = cheio).
func room_for(item_id: String) -> int:
	var data := ConsumableData.find(item_id)
	return 0 if data == null else maxi(data.max_carry - count(item_id), 0)

# --- Mudanças ---

func add(item_id: String, amount: int = 1) -> int:
	var added := mini(amount, room_for(item_id))
	if added <= 0:
		return 0
	counts[item_id] = count(item_id) + added
	changed.emit()
	return added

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
	counts[item_id] = count(item_id) - 1
	if counts[item_id] <= 0:
		counts.erase(item_id)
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

func to_dict() -> Dictionary:
	return { "counts": counts.duplicate(), "selected": _selected }

func from_dict(data: Dictionary) -> void:
	counts.clear()
	var saved: Variant = data.get("counts", {})
	if saved is Dictionary:
		for id: String in saved:
			if ConsumableData.find(id) != null and int(saved[id]) > 0:
				counts[id] = int(saved[id])
	_selected = str(data.get("selected", AMBER))
	changed.emit()
