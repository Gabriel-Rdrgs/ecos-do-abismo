extends Node2D
class_name BellProp

## Sino grande pendurado (só visual): a origem é a face de baixo do teto. Arte A3: canga de madeira,
## correntes e o sino de bronze rachado, com 168 px de altura no jogo.

const ART: Texture2D = preload("res://assets/sprites/world/santuario/sino.png")
const ART_HEIGHT := 168.0

func _draw() -> void:
	var w := ART_HEIGHT * ART.get_width() / ART.get_height()
	draw_texture_rect(ART, Rect2(-w / 2.0, 0.0, w, ART_HEIGHT), false)
