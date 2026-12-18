extends OneWayDoor
class_name VilaGate

## O portão da muralha da Vila (V1): a porta de um lado só (OneWayDoor: abre por dentro, salva como atalho), com
## a arte pintada no lugar do pilar de pedra. `closed_art` (o portão fechado) é desenhado aqui, com o pé na base
## da colisão e o meio em `art_offset_x`; ao abrir ele some devagar e mostra o portão aberto, que é uma peça do
## fundo (DecorBack) e continua lá depois que a porta sai da sala (aberta antes = já nasce sem a porta).

@export var closed_art: Texture2D
## Onde fica o meio da arte em relação à porta (px): a porta (a colisão) é uma coluna; o portão tem 6.
@export var art_offset_x: float = 0.0

var _art: Sprite2D

func _ready() -> void:
	super._ready()
	if closed_art == null:
		return
	pillar.visible = false
	_art = Sprite2D.new()
	_art.name = "PortaoFechado"
	_art.texture = closed_art
	_art.scale = Vector2(0.5, 0.5)
	_art.offset = Vector2(0, -closed_art.get_height() / 2.0)
	_art.position = Vector2(art_offset_x, PILLAR_TILES * 16.0)
	add_child(_art)

func open() -> void:
	if _opening:
		return
	super.open()
	if _art != null:
		create_tween().tween_property(_art, "modulate:a", 0.0, open_time)
