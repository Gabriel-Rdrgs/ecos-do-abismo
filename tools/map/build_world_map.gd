extends SceneTree

## Monta o mundo para a tela de mapa (data/world_map.tres, WorldMapData) a partir das cenas das salas.
## Como rodar (na raiz do projeto), sempre que uma sala mudar:
##     godot --headless --path . -s res://tools/map/build_world_map.gd
##
## Ninguém escreve a posição das salas à mão: a primeira sala fica em (0, 0) e cada vizinha é encaixada
## pela PORTA que as liga (busca em largura pelas RoomExit). Porta na borda direita da sala A: a borda
## esquerda da sala B encosta na direita de A, e a altura das duas saídas da porta (a de A e a de volta,
## em B) fica igual. Poço (borda de cima ou de baixo): o mesmo, na vertical.
## No fim confere: toda porta encaixa (erro em px) e nenhuma sala fica por cima de outra.

const AREAS := ["res://scenes/world/ruinas/", "res://scenes/world/santuario/", "res://scenes/world/vila/",
		"res://scenes/world/cavernas/", "res://scenes/world/vale/", "res://scenes/world/pantano/"]
const FIRST := "res://scenes/world/ruinas/ruinas_00_leito.tscn"
const SOLID_ATLAS := Vector2i(0, 0)
const PLATFORM_ATLAS := Vector2i(1, 0)
## Sem tipos do jogo (RoomExit, Checkpoint): eles usam o GameManager, que ainda não existe quando
## este script é compilado (ver room_transition_check.gd).
const CHECKPOINT_SCRIPT := "res://scripts/world/checkpoint.gd"
## Travas que entram no mapa: arquivo do script -> ícone. (As paredes falsas são segredo: ficam de fora.)
const LOCKS := {"one_way_door": "trancada", "vila_gate": "trancada", "cavernas_crystal_gate": "trancada",
		"sealed_floor": "alcapao", "sealed_hatch": "alcapao", "elevator_console": "elevador", "vila_passage": "alcapao"}

## Por cena: {limits: Rect2, exits: [{pos, target, entry, side}], entries: {id: pos}, ...}
var info: Dictionary = {}
var problems: Array[String] = []

func _initialize() -> void:
	_run.call_deferred() # depois dos autoloads (as salas usam o GameManager)

func _run() -> void:
	var data := build()
	var err := ResourceSaver.save(data, WorldMapData.PATH)
	print("salas no mapa: %d (salvo em %s, erro %d)" % [data.rooms.size(), WorldMapData.PATH, err])
	for p in problems:
		print("ATENÇÃO: ", p)
	quit(1 if err != OK else 0)

## Monta os dados (o teste usa isto para ver se o arquivo salvo está atualizado).
func build() -> WorldMapData:
	var scenes: Array[String] = []
	for dir_path: String in AREAS:
		for f in DirAccess.get_files_at(dir_path):
			# só as salas (<área>_NN_<nome>.tscn): a Vila guarda na mesma pasta o fundo e a frente das cenas
			if f.ends_with(".tscn") and _is_room_file(f):
				scenes.append(dir_path + f)
	scenes.sort()
	var rooms: Dictionary = {}
	for scene in scenes:
		rooms[scene] = _read_room(scene)
	var origins := _place(rooms)
	var data := WorldMapData.new()
	for scene in scenes:
		if not origins.has(scene):
			problems.append("%s não liga com nenhuma sala do mapa" % scene)
			continue
		var r: Dictionary = rooms[scene]
		data.rooms.append({
			"scene": scene,
			"area": scene.get_base_dir().get_file(),
			"origin": origins[scene],
			"cell_origin": r["cell_origin"],
			"size": r["size"],
			"cells": r["cells"],
			"anchors": r["anchors"],
			"exits": r["exits"].map(func(e: Dictionary) -> Dictionary: return {"pos": e["pos"], "target": e["target"]}),
			"marks": r["marks"],
		})
	_check(rooms, origins)
	return data

## "vila_03_capela.tscn" é sala; "vila_capela_backdrop.tscn" não é.
static func _is_room_file(f: String) -> bool:
	var parts := f.get_basename().split("_")
	return parts.size() >= 3 and parts[1].length() == 2 and parts[1].is_valid_int()

func _read_room(scene: String) -> Dictionary:
	var room: Node = (load(scene) as PackedScene).instantiate()
	var cam := room.get_node("GameCamera") as Camera2D
	var limits := Rect2(cam.limit_left, cam.limit_top, cam.limit_right - cam.limit_left, cam.limit_bottom - cam.limit_top)
	var trim: Vector2 = room.get_meta("map_trim", Vector2.ZERO) # (esquerda, direita): um nicho que não entra no desenho do mapa
	limits = limits.grow_individual(-trim.x, 0, -trim.y, 0)
	# (cima, baixo): a câmera vê além do retângulo que o mapa usa para encaixar a sala
	var trim_y: Vector2 = room.get_meta("map_trim_y", Vector2.ZERO)
	limits = limits.grow_individual(0, -trim_y.x, 0, -trim_y.y)
	var terrain := room.get_node("Terrain") as TileMapLayer
	var used := terrain.get_used_rect()
	var cells := PackedByteArray()
	cells.resize(used.size.x * used.size.y)
	for cell: Vector2i in terrain.get_used_cells():
		var atlas := terrain.get_cell_atlas_coords(cell)
		var i := (cell.y - used.position.y) * used.size.x + (cell.x - used.position.x)
		cells[i] = WorldMapData.PLATFORM if atlas == PLATFORM_ATLAS else WorldMapData.SOLID
	var secrets: Array[Rect2] = []
	# os vãos secretos (paredes rachadas e Três Batidas) ficam como pedra: o mapa não entrega onde eles estão
	for wall: Node in room.get_children():
		if not wall.get("secret_rect") is Rect2i:
			continue
		var hidden: Rect2i = (wall.get("secret_rect") as Rect2i).intersection(used)
		secrets.append(Rect2(terrain.position + Vector2(hidden.position) * WorldMapData.TILE, Vector2(hidden.size) * WorldMapData.TILE).grow(8.0))
		for y in range(hidden.position.y, hidden.end.y):
			for x in range(hidden.position.x, hidden.end.x):
				cells[(y - used.position.y) * used.size.x + (x - used.position.x)] = WorldMapData.SOLID
	var exits: Array[Dictionary] = []
	for e: Node in room.get_node("Exits").get_children():
		var target := str(e.get("target_scene")) if e.get("target_scene") != null else ""
		if not target.is_empty() and target != scene: # atalho dentro da própria sala não é porta
			var pos := (e as Node2D).position
			exits.append({"pos": pos, "target": target, "entry": str(e.get("target_entry")), "side": _side(pos, limits)})
	var entries: Dictionary = {}
	for n: Node in room.get_node("Entries").get_children():
		if n.get("entry_id") != null:
			entries[str(n.get("entry_id"))] = (n as Node2D).position
	var anchors: Array = []
	for c: Node in room.find_children("*", "", true, false):
		if c.get_script() != null and (c.get_script() as Script).resource_path == CHECKPOINT_SCRIPT:
			var at := (c as Node2D).position
			anchors.append({"pos": at, "path": str(room.get_path_to(c)),
				"secret": secrets.any(func(s: Rect2) -> bool: return s.has_point(at + Vector2(0, -8)))})
	var marks := _read_marks(room)
	var cell_origin := terrain.position + Vector2(used.position) * WorldMapData.TILE
	room.free()
	return {
		"limits": limits,
		"cell_origin": cell_origin,
		"size": used.size,
		"cells": cells,
		"exits": exits,
		"entries": entries,
		"anchors": anchors,
		"marks": marks,
	}

func _read_marks(room: Node) -> Array:
	var marks: Array = []
	var lifts: Array[Node] = [] # um elevador tem dois painéis: marca uma vez
	for n: Node in room.find_children("*", "", true, false):
		if n.get_script() == null:
			continue
		var icon: String = LOCKS.get((n.get_script() as Script).resource_path.get_file().get_basename(), "")
		if icon.is_empty() or n.get("lock_during_fight") == true: # portão de luta não é trava
			continue
		if n.get("verb") != null and (str(n.get("open_flag")).is_empty() or n.get("unlocks") == true): # passagem sempre aberta
			continue
		var mark := {"icon": icon, "pos": _in_room(n, room), "path": str(room.get_path_to(n))}
		if n.get("size") is Vector2: # portão de cristal: a origem é o canto
			mark["pos"] += (n.get("size") as Vector2) * 0.5
		if str(n.get("open_flag")) != "<null>" and not str(n.get("open_flag")).is_empty():
			mark["flag"] = str(n.get("open_flag"))
		if icon == "elevador":
			var lift := n.get_node_or_null(n.get("platform_path") as NodePath)
			if lift == null or lifts.has(lift):
				continue
			lifts.append(lift)
			mark["stays"] = true
			var lock := n.get_node_or_null(n.get("lock_path") as NodePath)
			mark["path"] = str(room.get_path_to(lock)) if lock != null else ""
			if not str(n.get("required_ability")).is_empty():
				mark["ability"] = str(n.get("required_ability"))
		marks.append(mark)
	return marks

## Posição no espaço da sala (a cena não está na árvore: soma os pais).
func _in_room(n: Node, room: Node) -> Vector2:
	var at := Vector2.ZERO
	while n != room and n != null:
		if n is Node2D:
			at += (n as Node2D).position
		n = n.get_parent()
	return at

## Em que borda da sala a saída está: "left", "right", "top" ou "bottom".
func _side(pos: Vector2, limits: Rect2) -> String:
	var d := {
		"left": absf(pos.x - limits.position.x), "right": absf(pos.x - limits.end.x),
		"top": absf(pos.y - limits.position.y), "bottom": absf(pos.y - limits.end.y),
	}
	var best := "left"
	for k: String in d:
		if d[k] < d[best]:
			best = k
	return best

const OPPOSITE := {"left": "right", "right": "left", "top": "bottom", "bottom": "top"}

## A saída de volta: em `to`, a que leva para `from`, na borda oposta. {} se for de mão única.
func _back_exit(rooms: Dictionary, from: String, exit: Dictionary) -> Dictionary:
	var to: String = exit["target"]
	if not rooms.has(to):
		return {}
	var best: Dictionary = {}
	var best_dist: float = INF
	var entries: Dictionary = rooms[to]["entries"]
	var has_entry: bool = entries.has(exit["entry"])
	var entry_pos: Vector2 = entries[exit["entry"]] if has_entry else Vector2.ZERO
	for e: Dictionary in rooms[to]["exits"]:
		if e["target"] == from and e["side"] == OPPOSITE[exit["side"]]:
			if not has_entry:
				return e
			var d: float = (e["pos"] as Vector2).distance_to(entry_pos)
			if d < best_dist:
				best_dist = d
				best = e
	return best

## Onde fica a origem da sala de destino, dada a origem da sala de saída.
func _target_origin(rooms: Dictionary, from: String, from_origin: Vector2, exit: Dictionary) -> Variant:
	if not rooms.has(exit["target"]):
		return null
	# ponto da sala de destino que fica "na mesma porta": a saída de volta; numa passagem de mão
	# única (queda), a entrada onde o player aparece
	var back := _back_exit(rooms, from, exit)
	var q: Vector2
	if not back.is_empty():
		q = back["pos"]
	elif (rooms[exit["target"]]["entries"] as Dictionary).has(exit["entry"]):
		q = rooms[exit["target"]]["entries"][exit["entry"]]
	else:
		return null
	var a: Rect2 = rooms[from]["limits"]
	var b: Rect2 = rooms[exit["target"]]["limits"]
	var p: Vector2 = exit["pos"]
	match exit["side"]:
		"right":
			return from_origin + Vector2(a.end.x - b.position.x, p.y - q.y)
		"left":
			return from_origin + Vector2(a.position.x - b.end.x, p.y - q.y)
		"bottom":
			return from_origin + Vector2(p.x - q.x, a.end.y - b.position.y)
		_:
			return from_origin + Vector2(p.x - q.x, a.position.y - b.end.y)

## Poços verticais longos que ligam o alto e a base de uma área (ex.: a laje do Ombro C6 cai até o Pé C1
## pelo corpo do Colosso): não forçam as duas salas a encostar na vertical.
const LONG_SHAFTS := {
	"vale_06_ombro.tscn->vale_01_pe.tscn": true,
	"vale_01_pe.tscn->vale_06_ombro.tscn": true,
	# a chaminé da M4 sobe até o Pé do Vale: o Vale já está encaixado pelas próprias portas
	"pantano_04_estufas.tscn->vale_01_pe.tscn": true,
	"vale_01_pe.tscn->pantano_04_estufas.tscn": true,
	# a cova da M6 desce a câmera; a Lagoa já entra pela porta da Torre, e o poço não empilha as duas
	"pantano_06_brejo.tscn->pantano_07_lagoa.tscn": true,
	"pantano_07_lagoa.tscn->pantano_06_brejo.tscn": true,
	# passagem interna ligando o 3º andar da Oficina do Sineiro (V6, acima da V2) ao Coro Alto da Capela (V3)
	"vila_06_oficina.tscn->vila_03_capela.tscn": true,
	"vila_03_capela.tscn->vila_06_oficina.tscn": true,
}

static func _is_long_shaft(from: String, to: String) -> bool:
	return LONG_SHAFTS.has("%s->%s" % [from.get_file(), to.get_file()])

func _place(rooms: Dictionary) -> Dictionary:
	var origins: Dictionary = {FIRST: Vector2.ZERO}
	var queue: Array[String] = [FIRST]
	while not queue.is_empty():
		var scene: String = queue.pop_front()
		for exit: Dictionary in rooms[scene]["exits"]:
			var target: String = exit["target"]
			if origins.has(target) or not rooms.has(target) or _is_long_shaft(scene, target):
				continue
			var origin: Variant = _target_origin(rooms, scene, origins[scene], exit)
			if origin == null:
				continue
			origins[target] = origin
			queue.append(target)
	return origins

func _check(rooms: Dictionary, origins: Dictionary) -> void:
	for scene: String in origins:
		for exit: Dictionary in rooms[scene]["exits"]:
			if not origins.has(exit["target"]) or _is_long_shaft(scene, exit["target"]):
				continue
			var expected: Variant = _target_origin(rooms, scene, origins[scene], exit)
			if expected != null and (expected as Vector2).distance_to(origins[exit["target"]]) > 1.0:
				problems.append("porta %s -> %s não encaixa (erro %s px)" % [scene.get_file(), (exit["target"] as String).get_file(),
					(expected as Vector2) - (origins[exit["target"]] as Vector2)])
	var keys := origins.keys()
	for i in keys.size():
		for j in range(i + 1, keys.size()):
			var a: Rect2 = (rooms[keys[i]]["limits"] as Rect2)
			var b: Rect2 = (rooms[keys[j]]["limits"] as Rect2)
			a.position += origins[keys[i]]
			b.position += origins[keys[j]]
			var overlap := a.intersection(b)
			if overlap.size.x > 1.0 and overlap.size.y > 1.0:
				problems.append("%s e %s se sobrepõem (%s)" % [(keys[i] as String).get_file(), (keys[j] as String).get_file(), overlap.size])
