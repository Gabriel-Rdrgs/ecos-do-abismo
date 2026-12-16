class_name CartographerMaps

## Os mapas que o Cálamo vende ou dá (docs/01_game_design/mapa_no_jogo.md, seção 3): cada área tem a marca
## da história que diz que o jogador tem o mapa e as salas que ficam DE FORA (onde o Cálamo não chegou:
## segredos, salas perigosas, atrás de habilidades). Sala de fora só aparece no mapa depois de visitada.
## Classe estática (não é autoload).

const MAPS: Dictionary = {
	"ruinas": {
		"flag": "mapa_ruinas",
		# não passou do Guardião
		"skip": ["res://scenes/world/ruinas/ruinas_08_arena.tscn", "res://scenes/world/ruinas/ruinas_09_visao.tscn"],
	},
	"santuario": {
		"flag": "mapa_santuario",
		# a Fenda Leste: "aqui ouvi alguma coisa respirar. voltei."
		"skip": ["res://scenes/world/santuario/santuario_04_fenda.tscn"],
	},
}

## A sala aparece no mapa comprado (sem ter sido visitada)?
static func shows(room: Dictionary) -> bool:
	var map: Dictionary = MAPS.get(room.get("area", ""), {})
	return not map.is_empty() and GameManager.has_flag(map["flag"]) and not (map["skip"] as Array).has(room["scene"])

## Dá o mapa da área (marca da história).
static func give(area: String) -> void:
	if MAPS.has(area):
		GameManager.set_flag(MAPS[area]["flag"])
