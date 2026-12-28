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
			{"scene": "res://scenes/world/ruinas/ruinas_06_galeria.tscn", "at": Vector2(14, -40), "text": "Descanse antes do Guardião.\nEu não descansei. Por isso corri."},
			# as marcas da Lira (roteiro 3.8): aparecem depois que o Cálamo fala da marca
			{"scene": "res://scenes/world/ruinas/ruinas_09_visao.tscn", "at": Vector2(12, 4), "text": "Ela passou daqui.\nEu não.", "requires": "calamo_marca_1"},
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
			{"scene": "res://scenes/world/santuario/santuario_04_fenda.tscn", "at": Vector2(70, 12), "text": "Ela foi mais um pouco.\nSó um pouco.", "requires": "calamo_marca_2"},
			{"scene": "res://scenes/world/santuario/santuario_05_torre.tscn", "at": Vector2(62, 30), "text": "O elevador ainda obedece.\nNão pergunte a quem."},
		],
	},
	"vila": {
		"flag": "mapa_vila",
		# não desceu ao porão arrombado do Coletor (onde o Carrasco vigia)
		"skip": ["res://scenes/world/vila/vila_04_porao.tscn"],
		"notes": [
			{"scene": "res://scenes/world/vila/vila_01_portoes.tscn", "at": Vector2(44, 2), "text": "As janelas fecham quando passo.\nMelhor que o silêncio das Ruínas."},
			{"scene": "res://scenes/world/vila/vila_02_ruas.tscn", "at": Vector2(18, 28), "text": "Bateram na casa de baixo.\nNão desci para ver quem sobrou."},
			{"scene": "res://scenes/world/vila/vila_03_capela.tscn", "at": Vector2(36, -6), "text": "O sino da capela não toca.\nMas alguém ainda reza atrás da grade."},
			{"scene": "res://scenes/world/vila/vila_05_ponte.tscn", "at": Vector2(120, -4), "text": "A ponte cedeu no meio.\nSó os sinos de ferro ainda aguentam."},
		],
	},
	"cavernas": {
		"flag": "mapa_cavernas",
		# não passou do Cristal Vivo nem desceu pelo gelo do K8
		"skip": ["res://scenes/world/cavernas/cavernas_07_coracao.tscn", "res://scenes/world/cavernas/cavernas_08_descida.tscn"],
		"notes": [
			{"scene": "res://scenes/world/cavernas/cavernas_01_galeria.tscn", "at": Vector2(14, -4), "text": "Tudo aqui brilha bonito.\nE tudo que brilha foi tirado de alguém."},
			{"scene": "res://scenes/world/cavernas/cavernas_02_mina.tscn", "at": Vector2(30, 26), "text": "Os picaretas ainda cantam.\nNão há mineiros."},
			{"scene": "res://scenes/world/cavernas/cavernas_04_laboratorio.tscn", "at": Vector2(22, -4), "text": "Os assistentes repetem o corte.\nMesmo sem mesa."},
			{"scene": "res://scenes/world/cavernas/cavernas_06_espelhos.tscn", "at": Vector2(18, 22), "text": "Não olhe tempo demais para o cristal.\nEle devolve o que você esqueceu."},
		],
	},
	"vale": {
		"flag": "mapa_vale",
		# não entrou na pista do Eco do Colosso Veloz
		"skip": ["res://scenes/world/vale/vale_04_leito.tscn"],
		"notes": [
			{"scene": "res://scenes/world/vale/vale_01_pe.tscn", "at": Vector2(18, 4), "text": "Céu aberto. Vento seco.\nO chão inteiro tem o formato de um pé."},
			{"scene": "res://scenes/world/vale/vale_02_braco.tscn", "at": Vector2(22, 4), "text": "A mão na ponta do braço está fechada.\nAlguém bateu lá de dentro."},
			{"scene": "res://scenes/world/vale/vale_03_peito.tscn", "at": Vector2(56, 3), "text": "Medi este lugar três vezes.\nDeu três tamanhos."},
			{"scene": "res://scenes/world/vale/vale_05_rosto.tscn", "at": Vector2(12, 18), "text": "Um velho limpa o rosto a cinzel.\nNinguém avisou a ele que a pedra é morna."},
			{"scene": "res://scenes/world/vale/vale_06_ombro.tscn", "at": Vector2(36, 4), "text": "O capim deita antes do vento chegar.\nEscute o chão."},
			{"scene": "res://scenes/world/vale/vale_07_mirante.tscn", "at": Vector2(24, 3), "text": "Daqui se vê a Torre do Sino.\nO mundo é menor do que parecia lá embaixo."},
		],
	},
	"pantano": {
		"flag": "mapa_pantano",
		# não entrou no Trono do Rei nem desceu ao Canal
		"skip": ["res://scenes/world/pantano/pantano_08_trono.tscn", "res://scenes/world/pantano/pantano_09_canal.tscn"],
		"notes": [
			{"scene": "res://scenes/world/pantano/pantano_01_margem.tscn", "at": Vector2(36, 4), "text": "O chão aqui respira.\nConte até seis e corra."},
			{"scene": "res://scenes/world/pantano/pantano_03_academia.tscn", "at": Vector2(44, 6), "text": "A água da fonte é a única limpa.\nO resto virou fungo."},
			{"scene": "res://scenes/world/pantano/pantano_04_estufas.tscn", "at": Vector2(46, 4), "text": "Uma estufa ainda tem vidro inteiro.\nDescansei ali até o chiado passar."},
			{"scene": "res://scenes/world/pantano/pantano_07_lagoa.tscn", "at": Vector2(14, 4), "text": "Os sapos pulam o lodo.\nEu parei antes do canal."},
			{"scene": "res://scenes/world/pantano/pantano_09_canal.tscn", "at": Vector2(1, 28), "text": "A grade não é o único vão.\nO túnel fica acima do fundo.", "requires_ability": "pulo_duplo"},
			{"scene": "res://scenes/world/pantano/pantano_10_patio.tscn", "at": Vector2(8, 2), "text": "O âmbar fica onde o chão acaba.", "requires": "pantano_viu_veio_patio"},
		],
	},
}

## A sala aparece no mapa comprado (sem ter sido visitada)?
static func shows(room: Dictionary) -> bool:
	var map: Dictionary = MAPS.get(room.get("area", ""), {})
	return not map.is_empty() and GameManager.has_flag(map["flag"]) and not (map["skip"] as Array).has(room["scene"])

## O jogador tem o mapa desta área?
static func has_map(area: String) -> bool:
	return MAPS.has(area) and GameManager.has_flag(MAPS[area]["flag"])

## O jogador já tem algum mapa do Cálamo? Sem nenhum, a aba Mapa fica em branco (dev, 17/12).
static func has_any() -> bool:
	for area: String in MAPS:
		if GameManager.has_flag(MAPS[area]["flag"]):
			return true
	return false

## Anotações que o jogador já pode ler (as dos mapas que ele tem). Cada uma: scene, at (tiles), text e,
## opcional, requires (marca da história: a nota só aparece com ela, ex.: as marcas da Lira).
static func notes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for area: String in MAPS:
		if GameManager.has_flag(MAPS[area]["flag"]):
			for n: Dictionary in MAPS[area].get("notes", []):
				if n.has("requires") and not GameManager.has_flag(str(n["requires"])):
					continue
				if n.has("requires_ability") and not _has_ability(str(n["requires_ability"])):
					continue
				out.append(n)
	return out

## A habilidade está com o jogador agora (o mapa abre durante o jogo).
static func _has_ability(id: String) -> bool:
	var player := GameManager.current_player()
	return player != null and player.abilities.has(StringName(id))

## Dá o mapa da área (marca da história).
static func give(area: String) -> void:
	if MAPS.has(area):
		GameManager.set_flag(MAPS[area]["flag"])
