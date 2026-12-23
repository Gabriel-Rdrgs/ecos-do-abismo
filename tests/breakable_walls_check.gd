extends SceneTree

## Teste automático: nada fica flutuando depois que uma parede quebrável cai (dev, 22/12).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/breakable_walls_check.gd
## Em toda sala: tira do Terrain os tiles de cada parede (rachada ou das Três Batidas) e confere se todo beiral que
## encostava nela ainda encosta em pedra. Sem tipos do jogo que citam o GameManager.

const AREAS := ["ruinas", "santuario", "vila", "cavernas"]
const SOLID := Vector2i(0, 0)
const PLATFORM := Vector2i(1, 0)
var fails := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var walls := 0
	for area: String in AREAS:
		var dir := "res://scenes/world/%s/" % area
		for file: String in DirAccess.get_files_at(dir):
			if not file.ends_with(".tscn"):
				continue
			var room: Node = (load(dir + file) as PackedScene).instantiate()
			for wall: Node in room.find_children("*", "Node2D", true, false):
				if wall.get("cells") is Rect2i and wall.get("terrain") != null:
					walls += 1
					var loose := _loose_ledges(wall.get("terrain"), wall.get("cells"))
					print("%s%s %s: beirais soltos %s" % ["OK   " if loose.is_empty() else "FAIL ", file, wall.name, loose])
					fails += 0 if loose.is_empty() else 1
			room.free()
	if walls < 12:
		print("FAIL só achou %d paredes" % walls)
		fails += 1
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

## Beirais encostados na parede que ficam sem pedra em nenhuma das pontas quando ela some.
func _loose_ledges(terrain: TileMapLayer, wall: Rect2i) -> Array[Vector2i]:
	var loose: Array[Vector2i] = []
	for y in range(wall.position.y - 1, wall.end.y + 1):
		for side: int in [-1, 1]:
			var cell := Vector2i(wall.position.x - 1 if side < 0 else wall.end.x, y)
			if terrain.get_cell_atlas_coords(cell) != PLATFORM:
				continue
			var a := cell
			while terrain.get_cell_atlas_coords(a + Vector2i.LEFT) == PLATFORM:
				a += Vector2i.LEFT
			var b := cell
			while terrain.get_cell_atlas_coords(b + Vector2i.RIGHT) == PLATFORM:
				b += Vector2i.RIGHT
			if not _holds(terrain, a + Vector2i.LEFT, wall) and not _holds(terrain, b + Vector2i.RIGHT, wall):
				loose.append(cell)
	return loose

func _holds(terrain: TileMapLayer, cell: Vector2i, wall: Rect2i) -> bool:
	return terrain.get_cell_atlas_coords(cell) == SOLID and not wall.has_point(cell)
