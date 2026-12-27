# GERADO por tools/art/process_art.py (build_map_art). Não edite à mão.
class_name MapArtLayout

## Pintura do mapa por área: px da textura por tile, margem (px) e canto do mundo (px) que fica
## no canto da margem. px da textura = margem + (mundo - canto) / 32 * px_por_tile.
const AREAS := {
	"ruinas": {"ppt": 3.0, "margin": Vector2(213.0, 509.0), "world_top_left": Vector2(-192.0, -757.0), "size": Vector2(2199, 1237)},
	"santuario": {"ppt": 5.0, "margin": Vector2(197.0, 178.0), "world_top_left": Vector2(12896.0, -5557.0), "size": Vector2(2034, 1143)},
	"vila": {"ppt": 2.0, "margin": Vector2(148.0, 366.0), "world_top_left": Vector2(-352.0, -5589.0), "size": Vector2(1532, 862)},
	"cavernas": {"ppt": 8.0, "margin": Vector2(207.0, 160.0), "world_top_left": Vector2(23072.0, -3861.0), "size": Vector2(2142, 1652)},
	"pantano": {"ppt": 3.0, "margin": Vector2(163.0, 317.0), "world_top_left": Vector2(-1232.0, -3381.0), "size": Vector2(1688, 949)},
}

const DIR := "res://assets/ui/mapa/"
