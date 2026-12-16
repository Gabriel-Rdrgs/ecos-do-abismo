extends SceneTree

## Gera os MOLDES do mapa pintado, um por área, a partir do mundo montado (data/world_map.tres):
##     godot --headless --path . -s res://tools/map/build_map_molds.gd
## Saída em assets/source/moldes/: mapa_<area>_molde.png (vai para o Gemini junto com o prompt de
## docs/05_ai_handoffs/prompts_arte_mapa.md) e mapa_<area>_molde.json (escala e posição: o process_art.py
## usa para alinhar a pintura de volta com as salas do jogo).
##
## Cores do molde: branco = papel (fora das salas); cinza claro = vão das salas (onde se anda);
## preto = paredes (a pedra que encosta no vão); cinza escuro = plataformas finas.
## Margem de 12% em volta para a moldura, a rosa dos ventos e as anotações do Cartógrafo; a imagem fica
## no máximo 16:9 (área muito larga, como as Ruínas, ganha papel em cima e embaixo).

const OUT := "res://assets/source/moldes/"
## Lado maior do desenho das salas (sem a margem), em px.
const MAX_SIDE := 1800.0
const MARGIN := 0.12
const PAPER := Color.WHITE
const ROOM := Color(0.706, 0.706, 0.706)
const WALL := Color.BLACK
const PLATFORM := Color(0.31, 0.31, 0.31)

func _initialize() -> void:
	var data := load(WorldMapData.PATH) as WorldMapData
	var areas: Dictionary = {}
	for r: Dictionary in data.rooms:
		(areas.get_or_add(r["area"], []) as Array).append(r)
	for area: String in areas:
		_build_area(area, areas[area])
	quit()

func _build_area(area: String, rooms: Array) -> void:
	var bounds := Rect2()
	for r: Dictionary in rooms:
		var wr := WorldMapData.world_rect(r)
		bounds = wr if bounds.size == Vector2.ZERO else bounds.merge(wr)
	var tiles := bounds.size / WorldMapData.TILE
	var ppt := floorf(MAX_SIDE / maxf(tiles.x, tiles.y)) # px do molde por tile (inteiro: bordas retas)
	var margin := Vector2(roundf(tiles.x * ppt * MARGIN), roundf(tiles.y * ppt * MARGIN)).max(Vector2(120, 120))
	# no máximo 16:9 (o formato largo que o Gemini gera): a sobra vira papel em cima e embaixo
	var min_h := (tiles.x * ppt + margin.x * 2.0) * 9.0 / 16.0
	margin.y = maxf(margin.y, roundf((min_h - tiles.y * ppt) / 2.0))
	var size := Vector2i(tiles * ppt + margin * 2.0)
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGB8)
	img.fill(PAPER)
	for r: Dictionary in rooms:
		var wr := WorldMapData.world_rect(r)
		var top_left := margin + (wr.position - bounds.position) / WorldMapData.TILE * ppt
		var room_size: Vector2i = r["size"]
		var cells: PackedByteArray = r["cells"]
		for y in room_size.y:
			for x in room_size.x:
				var v := cells[y * room_size.x + x]
				var c := PAPER
				if v == WorldMapData.AIR:
					c = ROOM
				elif v == WorldMapData.PLATFORM:
					c = PLATFORM
				elif _near_air(cells, room_size, x, y):
					c = WALL
				if c != PAPER:
					img.fill_rect(Rect2i(Vector2i(top_left + Vector2(x, y) * ppt), Vector2i(int(ppt), int(ppt))), c)
	var base := ProjectSettings.globalize_path(OUT + "mapa_%s_molde" % area)
	img.save_png(base + ".png")
	var meta := {
		"area": area,
		"px_per_tile": ppt,
		"size": [size.x, size.y],
		"margin": [margin.x, margin.y],
		"world_top_left": [bounds.position.x, bounds.position.y],
	}
	var f := FileAccess.open(base + ".json", FileAccess.WRITE)
	f.store_string(JSON.stringify(meta, "  "))
	print("%s: %d x %d px, %d px por tile" % [area, size.x, size.y, ppt])

## Pedra a até 1 tile do vão (a parede que aparece no mapa).
func _near_air(cells: PackedByteArray, size: Vector2i, x: int, y: int) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var n := Vector2i(x + dx, y + dy)
			if n.x >= 0 and n.y >= 0 and n.x < size.x and n.y < size.y and cells[n.y * size.x + n.x] != WorldMapData.SOLID:
				return true
	return false
