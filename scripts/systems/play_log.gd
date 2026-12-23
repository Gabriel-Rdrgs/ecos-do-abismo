extends Node
class_name PlayLog

## Registro de jogo: tempo por sala, mortes e lutas de chefe, para medir a duração e a dificuldade com
## testadores. Filho do GameManager (`GameManager.play_log`), que avisa das salas e das mortes; a BossHealthBar
## avisa das lutas. Só conta: não muda nada no jogo. Fica no save (`play_log`), e a cada save o SaveManager grava
## o texto de `report()` em user://saves/relatorio_0N.txt. Nada sai do computador do jogador.
## O tempo corre dentro das salas (com menus, conversas e visões). Sem nenhum comando por IDLE_LIMIT s, para:
## quem largou o controle não aumenta a duração.

const IDLE_LIMIT: float = 120.0
## O analógico solto treme um pouco: abaixo disto não é um comando.
const STICK_NOISE: float = 0.3

## Segundos jogados.
var total: float = 0.0
## false = o save é de antes do registro existir: os números não contam o começo.
var complete: bool = true
## { cena da sala: {"time": s, "deaths": n} }
var rooms: Dictionary = {}
## { nome do chefe: {"met_at": s de jogo, "attempts": n, "deaths": n, "time": s lutando, "won_at": s de jogo (-1 = de pé)} }
var bosses: Dictionary = {}
## Uma por morte: {"at": s de jogo, "room": cena, "x", "y", "boss": nome ou ""}
var deaths: Array[Dictionary] = []
## Chegada a cada área: { nome da área: s de jogo }. O save não guarda a ordem das chaves: quem ordena é o report().
var arrivals: Dictionary = {}

var _room: String = ""
var _boss: String = ""
var _idle: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # os menus pausam o jogo, e também são tempo de jogo

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) < STICK_NOISE:
		return
	_idle = 0.0

func _process(delta: float) -> void:
	if GameManager.is_playing():
		tick(delta / maxf(Engine.time_scale, 0.01)) # a câmera lenta dos golpes não encurta o relógio

func tick(seconds: float) -> void:
	_idle += seconds
	if _room.is_empty() or _idle > IDLE_LIMIT:
		return
	total += seconds
	rooms[_room]["time"] += seconds
	if not _boss.is_empty():
		bosses[_boss]["time"] += seconds

func reset(is_complete: bool = true) -> void:
	total = 0.0
	complete = is_complete
	rooms.clear()
	bosses.clear()
	deaths.clear()
	arrivals.clear()
	_room = ""
	_boss = ""
	_idle = 0.0

func enter_room(scene: String) -> void:
	_boss = "" # saiu da arena
	_idle = 0.0
	_room = scene
	if scene.is_empty():
		return
	if not rooms.has(scene):
		rooms[scene] = {"time": 0.0, "deaths": 0}
	var area := LoadingScreen.area_label_for_scene(scene)
	if not area.is_empty() and not arrivals.has(area):
		arrivals[area] = total

func boss_started(boss_name: String) -> void:
	if _boss == boss_name:
		return
	if not bosses.has(boss_name):
		bosses[boss_name] = {"met_at": total, "attempts": 0, "deaths": 0, "time": 0.0, "won_at": -1.0}
	bosses[boss_name]["attempts"] += 1
	_boss = boss_name

func boss_defeated(boss_name: String) -> void:
	if bosses.has(boss_name) and float(bosses[boss_name]["won_at"]) < 0.0:
		bosses[boss_name]["won_at"] = total
	_boss = ""

func player_died(at: Vector2) -> void:
	deaths.append({"at": total, "room": _room, "x": roundi(at.x), "y": roundi(at.y), "boss": _boss})
	if rooms.has(_room):
		rooms[_room]["deaths"] += 1
	if not _boss.is_empty():
		bosses[_boss]["deaths"] += 1
	_boss = ""

# --- Save --------------------------------------------------------------------

func to_dict() -> Dictionary:
	return {"total": total, "complete": complete, "rooms": rooms.duplicate(true), "bosses": bosses.duplicate(true),
		"deaths": deaths.duplicate(true), "arrivals": arrivals.duplicate()}

## Save sem o registro (de antes dele existir): começa do zero, marcado como incompleto.
func from_dict(data: Dictionary) -> void:
	reset(bool(data.get("complete", false)))
	total = float(data.get("total", 0.0))
	for scene: String in data.get("rooms", {}):
		var r: Dictionary = data["rooms"][scene]
		rooms[scene] = {"time": float(r.get("time", 0.0)), "deaths": int(r.get("deaths", 0))}
	for id: String in data.get("bosses", {}):
		var b: Dictionary = data["bosses"][id]
		bosses[id] = {"met_at": float(b.get("met_at", 0.0)), "attempts": int(b.get("attempts", 0)), "deaths": int(b.get("deaths", 0)),
			"time": float(b.get("time", 0.0)), "won_at": float(b.get("won_at", -1.0))}
	for death: Dictionary in data.get("deaths", []):
		deaths.append(death)
	for area: String in data.get("arrivals", {}):
		arrivals[area] = float(data["arrivals"][area])

# --- Relatório ---------------------------------------------------------------

## 3725 s → "1:02:05".
static func clock(seconds: float) -> String:
	var s := int(seconds)
	return "%d:%02d:%02d" % [floori(s / 3600.0), floori(s / 60.0) % 60, s % 60]

## 3725 s → "1h02" (cartão do save).
static func short_clock(seconds: float) -> String:
	var m := floori(seconds / 60.0)
	return "%dh%02d" % [floori(m / 60.0), m % 60] if m >= 60 else "%d min" % m

static func _deaths_text(n: int) -> String:
	return "1 morte" if n == 1 else "%d mortes" % n

func report() -> String:
	var lines: Array[String] = ["ECOS DO ABISMO: registro de jogo", ""]
	if not complete:
		lines.append("INCOMPLETO: este save começou antes do registro existir. O que veio antes não está aqui.\n")
	lines.append("Tempo de jogo: %s (parado por mais de 2 min não conta)" % clock(total))
	lines.append("Mortes: %d" % deaths.size())

	lines.append("\nÁREAS (na ordem em que foram achadas)")
	var areas := arrivals.keys()
	areas.sort_custom(func(a: String, b: String) -> bool: return arrivals[a] < arrivals[b])
	for area: String in areas:
		var time := 0.0
		var died := 0
		for scene: String in rooms:
			if LoadingScreen.area_label_for_scene(scene) == area:
				time += float(rooms[scene]["time"])
				died += int(rooms[scene]["deaths"])
		lines.append("  %s: %s lá dentro, %s, chegou em %s" % [area, clock(time), _deaths_text(died), clock(arrivals[area])])

	lines.append("\nCHEFES")
	if bosses.is_empty():
		lines.append("  nenhum enfrentado")
	var met := bosses.keys()
	met.sort_custom(func(a: String, b: String) -> bool: return bosses[a]["met_at"] < bosses[b]["met_at"])
	for id: String in met:
		var b: Dictionary = bosses[id]
		var end := "vencido em %s" % clock(b["won_at"]) if float(b["won_at"]) >= 0.0 else "NÃO vencido"
		lines.append("  %s: %s, %s, %s lutando, %s" % [id, "1 tentativa" if b["attempts"] == 1 else "%d tentativas" % b["attempts"], _deaths_text(b["deaths"]), clock(b["time"]), end])

	lines.append("\nSALAS")
	var scenes := rooms.keys()
	scenes.sort()
	for scene: String in scenes:
		lines.append("  %s: %s, %s" % [scene.get_file().get_basename(), clock(rooms[scene]["time"]), _deaths_text(rooms[scene]["deaths"])])

	lines.append("\nMORTES")
	for death: Dictionary in deaths:
		var foe := ", contra %s" % death["boss"] if not str(death["boss"]).is_empty() else ""
		lines.append("  %s  %s (x %d, y %d)%s" % [clock(death["at"]), str(death["room"]).get_file().get_basename(), death["x"], death["y"], foe])
	return "\n".join(lines) + "\n"
