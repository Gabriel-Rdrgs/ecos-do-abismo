extends Node
class_name PlayerMemories

## Memórias do Eco-Vagante (GDD 7.5): magias e relíquias conhecidas e equipadas.
## Equipar/desequipar só no menu da Âncora de Eco. A soma dos espaços das equipadas
## não passa da capacidade:
##   capacidade = 3 + 1 a cada 4 pontos de INT+FTH acima de 19 (o inicial) + Fragmentos de Memória
## Sobrecarga (diretrizes HK 1.7): dá para passar do limite em 1 espaço; enquanto passa, todo dano recebido é ×1,5.
## Em combate, R / direcional ↑ (ação "switch_spell") e direcional ↓ ("switch_spell_prev") trocam a magia ativa.

signal memories_changed
signal active_spell_changed(spell: MemoryData)

const BASE_CAPACITY: int = 3
const BASE_INT_FTH: int = 19
const POINTS_PER_SLOT: int = 4
## Quantos espaços além do limite o eco aguenta, e o preço disso.
const OVERLOAD_SLOTS: int = 1
const OVERLOAD_DAMAGE: float = 1.5

## Começa sabendo o Dardo de Eco, já equipado.
@export var starting_memories: Array[String] = ["dardo_de_eco"]

var player: Player
## ids, na ordem em que foram aprendidas.
var known: Array[String] = []
## ids equipados, na ordem em que foram equipados (é a ordem da troca de magia).
var equipped: Array[String] = []
## Espaços ganhos com Fragmentos de Memória.
var extra_slots: int = 0

var _active_index: int = 0
## Multiplicadores das relíquias equipadas: { &"eco_gain": 1.25, ... }.
var _modifiers: Dictionary = {}

func setup(owner_player: Player) -> void:
	player = owner_player
	known = starting_memories.duplicate()
	equipped = starting_memories.duplicate()
	_on_changed()

# --- Consultas ---

func capacity() -> int:
	var int_fth := player.stats.intelligence + player.stats.faith
	@warning_ignore("integer_division")
	return BASE_CAPACITY + maxi(0, int_fth - BASE_INT_FTH) / POINTS_PER_SLOT + extra_slots

func used_slots() -> int:
	var total := 0
	for id in equipped:
		var data := MemoryCatalog.find(id)
		if data != null:
			total += data.slot_cost
	return total

## Está acima do limite (Sobrecarga).
func is_overloaded() -> bool:
	return used_slots() > capacity()

## Dano que o player recebe de verdade.
func damage_taken(amount: int) -> int:
	return ceili(amount * OVERLOAD_DAMAGE) if is_overloaded() else amount

## Só falta espaço, e a Sobrecarga cobre a falta.
func can_overload(id: String) -> bool:
	var data := MemoryCatalog.find(id)
	if data == null or not data.meets_requirements(player.stats):
		return false
	var total := used_slots() + data.slot_cost
	return total > capacity() and total <= capacity() + OVERLOAD_SLOTS

func is_equipped(id: String) -> bool:
	return equipped.has(id)

## Motivo de não poder equipar ("" = pode).
func equip_block_reason(id: String) -> String:
	var data := MemoryCatalog.find(id)
	if data == null:
		return Lang.t("Memória desconhecida.")
	if not data.meets_requirements(player.stats):
		return Lang.t("Requer %s.") % data.requirement_text()
	if used_slots() + data.slot_cost > capacity():
		return Lang.t("Sem espaço de memória.")
	return ""

## Multiplicador de um efeito de relíquia (1.0 se nenhuma equipada o tem).
func modifier(effect: StringName) -> float:
	return float(_modifiers.get(effect, 1.0))

## Quanto a magia custa de mana agora (a Prece Breve barateia todas).
func mana_cost(spell: MemoryData) -> int:
	return roundi(spell.mana_cost * modifier(&"mana_cost"))

## Quanto a magia custa de stamina agora (com o Fôlego Arcano, nada).
func stamina_cost(spell: MemoryData) -> float:
	return spell.stamina_cost * modifier(&"spell_stamina")

## Dano de um golpe de arma com as relíquias (o Coração de Eco enfraquece).
func melee_damage(damage: int) -> int:
	return maxi(roundi(damage * modifier(&"melee_damage")), 1)

## Dano de um projétil de magia com as relíquias.
func spell_damage(damage: int) -> int:
	return maxi(roundi(damage * modifier(&"spell_damage")), 1)

## Maior valor de um efeito que não acumula entre relíquias (0.0 se nenhuma equipada o tem). Ex.: melee_mana.
func strongest(effect: StringName) -> float:
	var best := 0.0
	for id in equipped:
		var data := MemoryCatalog.find(id)
		if data != null:
			best = maxf(best, float(data.effects().get(effect, 0.0)))
	return best

## Magias equipadas, na ordem da troca.
func equipped_spells() -> Array[MemoryData]:
	var spells: Array[MemoryData] = []
	for id in equipped:
		var data := MemoryCatalog.find(id)
		if data != null and data.kind == MemoryData.Kind.SPELL:
			spells.append(data)
	return spells

## Magia que a tecla de magia conjura (null se nenhuma equipada).
func active_spell() -> MemoryData:
	var spells := equipped_spells()
	if spells.is_empty():
		return null
	return spells[_active_index % spells.size()]

# --- Mudanças ---

func learn(id: String) -> void:
	if known.has(id) or MemoryCatalog.find(id) == null:
		return
	known.append(id)
	memories_changed.emit()

func add_slot() -> void:
	extra_slots += 1
	memories_changed.emit()

## `overload`: aceita passar do limite, se couber na Sobrecarga.
func equip(id: String, overload: bool = false) -> bool:
	if not known.has(id) or is_equipped(id):
		return false
	if equip_block_reason(id) != "" and not (overload and can_overload(id)):
		return false
	equipped.append(id)
	_on_changed()
	return true

func unequip(id: String) -> void:
	if not is_equipped(id):
		return
	equipped.erase(id)
	_on_changed()

## Próxima magia equipada (R ou direcional ↑); step = -1 volta uma (direcional ↓).
func cycle_spell(step: int = 1) -> void:
	var spells := equipped_spells()
	if spells.size() < 2:
		return
	_active_index = posmod(_active_index + step, spells.size())
	active_spell_changed.emit(active_spell())

# --- Save ---

func to_dict() -> Dictionary:
	return {"known": known.duplicate(), "equipped": equipped.duplicate(), "extra_slots": extra_slots}

func from_dict(data: Dictionary) -> void:
	extra_slots = int(data.get("extra_slots", 0))
	known.clear()
	for id in data.get("known", starting_memories):
		if MemoryCatalog.find(str(id)) != null:
			known.append(str(id))
	equipped.clear()
	for id in data.get("equipped", []):
		if known.has(str(id)):
			equipped.append(str(id))
	_on_changed()

func _on_changed() -> void:
	_modifiers.clear()
	for id in equipped:
		var data := MemoryCatalog.find(id)
		if data != null and data.kind == MemoryData.Kind.RELIC:
			var all := data.effects()
			for effect: StringName in all:
				_modifiers[effect] = modifier(effect) * all[effect]
	var spells := equipped_spells()
	_active_index = 0 if spells.is_empty() else _active_index % spells.size()
	memories_changed.emit()
	active_spell_changed.emit(active_spell())
