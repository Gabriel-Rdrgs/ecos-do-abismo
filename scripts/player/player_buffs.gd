extends Node
class_name PlayerBuffs

## Efeitos temporários no Eco-Vagante (lojas_santuario.md, seção 10):
## - regen: cura aos poucos (Luz Reconfortante: 60 de vida em 6 s, um pedaço a cada REGEN_TICK);
## - enchant: a espada ganha dano extra de outro tipo (Lâmina Sagrada, Gume de Eco, Sebos).
##   Só um encantamento por vez: um novo troca o anterior.
## Os dois acabam ao morrer; descansar não apaga (a vida enche de qualquer jeito).
## Passam de uma sala para a outra (to_dict / from_dict, pelo GameManager).
## Quem mostra: BuffAura (brilho em volta do player), que escuta os sinais.

signal regen_changed(active: bool)
## damage_type = -1 quando o encantamento acaba.
signal enchant_changed(damage_type: int)

const REGEN_TICK := 0.5

var player: Player

var _regen_timer: Timer
var _regen_left := 0.0 # vida que ainda falta curar
var _regen_per_tick := 0.0
var _regen_carry := 0.0 # fração de vida que sobrou do tick anterior

var _enchant_timer: Timer
var _enchant_type: int = -1
var _enchant_ratio := 0.0
var _enchant_flat := 0

func setup(owner_player: Player) -> void:
	player = owner_player
	_regen_timer = _timer(REGEN_TICK, false)
	_regen_timer.timeout.connect(_on_regen_tick)
	_enchant_timer = _timer(1.0, true)
	_enchant_timer.timeout.connect(end_enchant)
	player.died.connect(clear)
	var aura := BuffAura.new()
	aura.name = "BuffAura"
	player.add_child.call_deferred(aura)
	aura.setup.call_deferred(self)

func _timer(wait: float, one_shot: bool) -> Timer:
	var t := Timer.new()
	t.wait_time = wait
	t.one_shot = one_shot
	add_child(t)
	return t

# --- Consultas ---

func is_regenerating() -> bool:
	return _regen_left > 0.0

func enchant_type() -> int:
	return _enchant_type

func enchant_time_left() -> float:
	return _enchant_timer.time_left if _enchant_type >= 0 else 0.0

## Partes extras de um golpe de espada com `hit_damage` de dano físico ({} sem encantamento).
func enchant_parts(hit_damage: int) -> Dictionary:
	if _enchant_type < 0:
		return {}
	var weapon: WeaponData = player.weapons.current if player.weapons != null else null
	var bonus := CombatCalculator.calculate_enchant_bonus(player.stats, hit_damage, _enchant_ratio,
		_enchant_flat, _enchant_type as Damage.Type, weapon)
	return { _enchant_type: bonus } if bonus > 0 else {}

# --- Mudanças ---

## Aplica o efeito de uma magia em si mesmo (MemoryData.self_effect). false se não sabe qual é.
func apply_spell(spell: MemoryData) -> bool:
	match spell.self_effect:
		&"regen":
			start_regen(spell.self_amount, spell.self_duration)
		&"enchant":
			start_enchant(spell.self_damage_type, spell.self_duration, spell.self_amount, 0)
		_:
			push_warning("[PlayerBuffs] efeito desconhecido: %s" % spell.self_effect)
			return false
	return true

## Cura `total` de vida ao longo de `duration` segundos. Lançar de novo recomeça (não soma).
func start_regen(total: float, duration: float) -> void:
	var ticks := maxf(duration / REGEN_TICK, 1.0)
	_regen_left = total
	_regen_per_tick = total / ticks
	_regen_carry = 0.0
	_regen_timer.start()
	regen_changed.emit(true)

## Encanta a espada. ratio > 0: rito/magia (cresce com FÉ/INT); flat > 0: sebo (valor fixo).
func start_enchant(damage_type: Damage.Type, duration: float, ratio: float, flat: int) -> void:
	_enchant_type = damage_type
	_enchant_ratio = ratio
	_enchant_flat = flat
	_enchant_timer.start(duration)
	enchant_changed.emit(_enchant_type)

func end_enchant() -> void:
	if _enchant_type < 0:
		return
	_enchant_type = -1
	_enchant_timer.stop()
	enchant_changed.emit(-1)

func end_regen() -> void:
	if _regen_left <= 0.0:
		return
	_regen_left = 0.0
	_regen_timer.stop()
	regen_changed.emit(false)

func clear() -> void:
	end_regen()
	end_enchant()

func _on_regen_tick() -> void:
	var amount := minf(_regen_per_tick, _regen_left) + _regen_carry
	var whole := int(amount)
	_regen_carry = amount - whole
	_regen_left -= minf(_regen_per_tick, _regen_left)
	if whole > 0:
		player.heal(whole)
	if _regen_left <= 0.001:
		end_regen()

# --- Troca de sala ---

func to_dict() -> Dictionary:
	var data := {}
	if is_regenerating():
		data["regen"] = { "left": _regen_left, "per_tick": _regen_per_tick }
	if _enchant_type >= 0:
		data["enchant"] = { "type": _enchant_type, "time": _enchant_timer.time_left,
			"ratio": _enchant_ratio, "flat": _enchant_flat }
	return data

func from_dict(data: Dictionary) -> void:
	clear()
	var regen: Variant = data.get("regen")
	if regen is Dictionary:
		_regen_left = float(regen.get("left", 0.0))
		_regen_per_tick = float(regen.get("per_tick", 1.0))
		_regen_timer.start()
		regen_changed.emit(true)
	var enchant: Variant = data.get("enchant")
	if enchant is Dictionary:
		start_enchant(int(enchant.get("type", 0)) as Damage.Type, maxf(float(enchant.get("time", 1.0)), 0.1),
			float(enchant.get("ratio", 0.0)), int(enchant.get("flat", 0)))
