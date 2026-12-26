class_name CalamoRoute

## Por onde anda o Cálamo (dev, 22/12; mapa_no_jogo.md, seção 3.2). Ele é um só: ou está numa área, ou na banca do
## Santuário.
## - Depois de dar os primeiros mapas, vai para a área nova em que o jogador entrar (um lugar de dentro, nunca a entrada).
## - Vai embora num **descanso**, se o jogador já comprou o mapa da área ou já avançou muito nela (chefe vencido, ou
##   `rooms` salas visitadas). Também vai embora se o jogador entra em outra área.
## - Quem ficou para trás tem a marca `calamo_<área>_saiu` (save): no lugar dele fica um bilhete, e o mapa daquela área
##   passa a ser vendido na banca do Santuário (e onde quer que ele esteja), mais caro.
## Classe estática. Quem avisa: GameManager (sala nova e descanso). Quem usa: Calamo e CalamoPaper (grupo GROUP).

const GROUP: StringName = &"calamo_route"
const READY_FLAG := "calamo_mapas" # já deu os mapas do Santuário e das Ruínas
const LEFT_FLAG := "calamo_%s_saiu"

## rooms: quantas salas visitadas contam como "avançou muito".
const AREAS: Dictionary = {
	"vila": {"folder": "res://scenes/world/vila/", "map": "mapa_vila", "boss": "carrasco_vencido", "rooms": 4},
	"cavernas": {"folder": "res://scenes/world/cavernas/", "map": "mapa_cavernas", "boss": "cristal_vivo_vencido", "rooms": 6},
	"vale": {"folder": "res://scenes/world/vale/", "map": "mapa_vale", "boss": "colosso_veloz_vencido", "rooms": 5},
	"pantano": {"folder": "res://scenes/world/pantano/", "map": "mapa_pantano", "boss": "pantano_respiracao_parada", "rooms": 6},
}

## Área onde ele está agora ("" = na banca do Santuário).
static func current_area() -> String:
	if not GameManager.has_flag(READY_FLAG):
		return ""
	var area := _newest_area()
	return "" if area == "" or has_left(area) else area

static func has_left(area: String) -> bool:
	return GameManager.has_flag(LEFT_FLAG % area)

## Sala nova: quem entra numa área nova deixa as anteriores para trás.
static func on_room_entered() -> void:
	var newest := _newest_area()
	for area: String in AREAS:
		if area != newest and _rooms_visited(area) > 0:
			GameManager.set_flag(LEFT_FLAG % area)
	GameManager.get_tree().call_group(GROUP, "refresh_route")

## Descanso numa Âncora: com o mapa comprado, ou muito adiante, ele volta para o Santuário.
static func on_rest() -> void:
	for area: String in AREAS:
		var info: Dictionary = AREAS[area]
		var visited := _rooms_visited(area)
		if visited > 0 and (GameManager.has_flag(info["map"]) or GameManager.has_flag(info["boss"]) or visited >= info["rooms"]):
			GameManager.set_flag(LEFT_FLAG % area)
	GameManager.get_tree().call_group(GROUP, "refresh_route")

## A última área em que o jogador entrou pela primeira vez (visited_rooms guarda a ordem). "" = nenhuma.
static func _newest_area() -> String:
	var newest := ""
	var best := -1
	for area: String in AREAS:
		for i in GameManager.visited_rooms.size():
			if GameManager.visited_rooms[i].begins_with(AREAS[area]["folder"]):
				if i > best:
					best = i
					newest = area
				break
	return newest

static func _rooms_visited(area: String) -> int:
	var count := 0
	for room: String in GameManager.visited_rooms:
		if room.begins_with(AREAS[area]["folder"]):
			count += 1
	return count
