extends Resource
class_name WorldMapData

## O mundo "montado" para a tela de mapa: cada sala com o lugar dela no mundo e a grade do terreno.
## GERADO por tools/map/build_world_map.gd a partir das cenas das salas (não edite à mão):
##     godot --headless --path . -s res://tools/map/build_world_map.gd
## Rode de novo sempre que uma sala mudar (o teste tests/world_map_check.gd avisa se ficou velho).
##
## Cada item de `rooms` é um Dictionary:
##   scene: String        caminho da cena da sala
##   area: String         "ruinas", "santuario"... (pasta da cena)
##   origin: Vector2      onde fica o (0, 0) da sala no mundo (px)
##   cell_origin: Vector2 posição (px, no espaço da sala) do canto de cima à esquerda da grade
##   size: Vector2i       largura e altura da grade, em tiles
##   cells: PackedByteArray  linha por linha: 0 = ar, 1 = pedra, 2 = plataforma
##   anchors: Array       Âncoras da sala: {pos: Vector2 (no espaço da sala), path: caminho do nó, secret: atrás de parede falsa}
##   exits: Array         passagens: {pos, target: cena do outro lado}
##   marks: Array         travas: {icon: ícone do mapa, pos, path; opcionais: `flag` ou `ability` que a abre, `stays` =
##                        o ícone fica depois de aberta (elevador)}

const PATH := "res://data/world_map.tres"
const TILE := 32.0
const AIR := 0
const SOLID := 1
const PLATFORM := 2

@export var rooms: Array[Dictionary] = []

## Item de `rooms` da cena (vazio se a sala não está no mapa).
func room(scene: String) -> Dictionary:
	for r: Dictionary in rooms:
		if r["scene"] == scene:
			return r
	return {}

## Retângulo da grade da sala no mundo (px).
static func world_rect(r: Dictionary) -> Rect2:
	var size: Vector2i = r["size"]
	return Rect2((r["origin"] as Vector2) + (r["cell_origin"] as Vector2), Vector2(size) * TILE)

static func load_default() -> WorldMapData:
	return load(PATH) as WorldMapData if ResourceLoader.exists(PATH) else null
