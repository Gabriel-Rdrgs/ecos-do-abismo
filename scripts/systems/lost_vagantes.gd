extends RefCounted
class_name LostVagantes

## Três Batidas (Fase 7D, proposta_fase7.md): os Vagantes que bateram na porta de casa e não entraram. Estão vivos
## e perdidos pelo mundo, atrás de paredes (KnockingWall). Classe estática com os dados de cada um.
## Marcas da história: "batida_<id>" (achado) e "soleira_<id>" (o presente da família já foi pego).
## Um novo: ponha aqui, a parede na sala (`knocking_wall` do gerador) e a casa na Vila (`vagante_house`).
## Serão 12; o último é o filho da Dália, casa 17 (dev, 22/12). Textos: docs/guia_de_escrita.md.

const FOUND: String = "batida_"
const GIFT_TAKEN: String = "soleira_"

## gift: "eco" (quantidade), "items" ({id: quantidade}) e/ou "memory_slot" (espaços de memória).
const ALL: Dictionary = {
	"ruinas_ponte": {
		"house": 4,
		"words": "Bati em toda pedra que parecia porta. Esta respondeu.",
		"gift": {"eco": 300},
		"note": "300 de Eco, embrulhados num pano. O pano ainda está morno.",
	},
	"vila_porao": {
		"house": 9,
		"words": "Eu ouvia passos lá em cima. Achei que era a minha casa.",
		"gift": {"items": {"sebo_de_lampadario": 2, "sebo_consagrado": 1}},
		"note": "Dois sebos de lampadário, um consagrado. Embaixo, uma carta aberta.",
	},
	"cavernas_criptas": {
		"house": 12,
		"words": "Aqui embaixo ninguém manda embora quem bate.",
		"gift": {"eco": 600},
		"note": "600 de Eco. No bilhete: \"Eu guardei, sim.\"",
	},
	"cavernas_poco": {
		"house": 21,
		"words": "Subi para ver uma luz acesa. Era só o cristal.",
		"gift": {"memory_slot": 1},
		"note": "Um Fragmento de Memória: +1 espaço de memória.",
	},
}

static func _of(id: String) -> Dictionary:
	return ALL.get(id, {}) as Dictionary

static func house(id: String) -> int:
	return int(_of(id).get("house", 0))

static func words(id: String) -> String:
	return str(_of(id).get("words", ""))

static func note(id: String) -> String:
	return str(_of(id).get("note", ""))

static func is_found(id: String) -> bool:
	return GameManager.has_flag(FOUND + id)

static func gift_waiting(id: String) -> bool:
	return is_found(id) and not GameManager.has_flag(GIFT_TAKEN + id)

static func found_count() -> int:
	var n := 0
	for id: String in ALL:
		if is_found(id):
			n += 1
	return n

## Entrega o presente da família. false (e nada muda) se algum item não couber na bolsa.
static func give_gift(id: String, player: Player) -> bool:
	if not gift_waiting(id):
		return false
	var gift: Dictionary = _of(id).get("gift", {})
	var items: Dictionary = gift.get("items", {})
	for item: String in items:
		if Inventory.room_for(item) < int(items[item]):
			return false
	for item: String in items:
		Inventory.add(item, int(items[item]))
	if gift.has("eco"):
		player.add_eco(int(gift["eco"]))
	for i in int(gift.get("memory_slot", 0)):
		player.memories.add_slot()
	GameManager.set_flag(GIFT_TAKEN + id)
	return true
