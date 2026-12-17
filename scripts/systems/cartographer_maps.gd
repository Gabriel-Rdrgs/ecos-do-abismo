class_name CartographerMaps

## Os mapas que o Cálamo vende ou dá (docs/01_game_design/mapa_no_jogo.md, seção 3): cada área tem a marca
## da história que diz que o jogador tem o mapa e as salas que ficam DE FORA (onde o Cálamo não chegou:
## segredos, salas perigosas, atrás de habilidades). Sala de fora só aparece no mapa depois de visitada.
## Cada mapa traz as **anotações** do Cálamo, escritas à mão na margem (dev, 16/12): texto e lugar, em tiles,
## a partir do canto de cima à esquerda da sala. Aparecem quando o jogador tem o mapa daquela área, mesmo
## onde a sala ainda não aparece (a nota da Fenda fica onde o desenho para).
## Classe estática (não é autoload).

const MAPS: Dictionary = {
	"ruinas": {
		"flag": "mapa_ruinas",
		# não passou do Guardião
		"skip": ["res://scenes/world/ruinas/ruinas_08_arena.tscn", "res://scenes/world/ruinas/ruinas_09_visao.tscn"],
		"notes": [
			{"scene": "res://scenes/world/ruinas/ruinas_01_despertar.tscn", "at": Vector2(8, 21), "text": "Algo acordou nas cinzas.\nNão me seguiu. Ainda."},
			{"scene": "res://scenes/world/ruinas/ruinas_02_escadaria.tscn", "at": Vector2(4, 42), "text": "Degraus podres no terceiro lance.\nPule, não confie."},
			{"scene": "res://scenes/world/ruinas/ruinas_03_limiar.tscn", "at": Vector2(14, 29), "text": "Lira acendia esta âncora toda noite.\nAinda está morna."},
			{"scene": "res://scenes/world/ruinas/ruinas_04_salao.tscn", "at": Vector2(40, 35), "text": "Os colossos não dormem. Fingem."},
			{"scene": "res://scenes/world/ruinas/ruinas_05_corredor.tscn", "at": Vector2(30, 31), "text": "As correntes rangem antes da laje cair.\nEscute."},
			{"scene": "res://scenes/world/ruinas/ruinas_07_ancora_colosso.tscn", "at": Vector2(4, -14), "text": "Descanse antes do Guardião.\nEu não descansei. Por isso corri."},
		],
	},
	"santuario": {
		"flag": "mapa_santuario",
		# a Fenda Leste: "aqui ouvi alguma coisa respirar. voltei."
		"skip": ["res://scenes/world/santuario/santuario_04_fenda.tscn"],
		"notes": [
			{"scene": "res://scenes/world/santuario/santuario_01_escada.tscn", "at": Vector2(38, 30), "text": "Contei 212 degraus.\nNa volta, 211."},
			{"scene": "res://scenes/world/santuario/santuario_02_praca.tscn", "at": Vector2(-40, 38), "text": "Liriel cura. Elowen pergunta. Eu desenho.\nCada um foge do seu jeito."},
			{"scene": "res://scenes/world/santuario/santuario_04_fenda.tscn", "at": Vector2(30, 6), "text": "Aqui ouvi alguma coisa respirar.\nVoltei."},
			{"scene": "res://scenes/world/santuario/santuario_05_torre.tscn", "at": Vector2(62, 30), "text": "O elevador ainda obedece.\nNão pergunte a quem."},
		],
	},
}

## A sala aparece no mapa comprado (sem ter sido visitada)?
static func shows(room: Dictionary) -> bool:
	var map: Dictionary = MAPS.get(room.get("area", ""), {})
	return not map.is_empty() and GameManager.has_flag(map["flag"]) and not (map["skip"] as Array).has(room["scene"])

## O jogador já tem algum mapa do Cálamo? Sem nenhum, a aba Mapa fica em branco (dev, 17/12).
static func has_any() -> bool:
	for area: String in MAPS:
		if GameManager.has_flag(MAPS[area]["flag"]):
			return true
	return false

## Anotações que o jogador já pode ler (as dos mapas que ele tem). Cada uma: scene, at (tiles), text.
static func notes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for area: String in MAPS:
		if GameManager.has_flag(MAPS[area]["flag"]):
			for n: Dictionary in MAPS[area].get("notes", []):
				out.append(n)
	return out

## Dá o mapa da área (marca da história).
static func give(area: String) -> void:
	if MAPS.has(area):
		GameManager.set_flag(MAPS[area]["flag"])
