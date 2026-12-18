extends BossGate
class_name VilaArenaGate

## Portões do porão do Carrasco (Vila Cerrada, V4), com a grade de ferro pintada (grade_fechada/grade_aberta).
## - O da arena (`starts_open` ligado): começa ABERTO (o player entra na arena por ele) e fecha quando o chefe
##   acorda (sinal `awakened`). Abre de novo quando ele cai (BossGate). Se o player morre na luta, a sala recomeça
##   do zero ao voltar: o portão volta a ficar aberto.
## - O da câmara da pedra (`starts_open` desligado): fechado até o chefe cair (como o BossGate).
## Visual: com `closed_art`, o pilar de pedra do BossGate some e a grade fechada é desenhada no lugar (o pé dela na
## base da colisão, `art_height` px de altura). `open_art` (um Sprite2D no fundo, com a moldura e a grade
## levantada) aparece enquanto o portão está aberto e fica depois que ele some.

@export var starts_open: bool = true
@export var closed_art: Texture2D
@export var art_height: float = 128.0
@export var open_art: NodePath

func _ready() -> void:
	super._ready()
	if closed_art != null:
		($Pillar as CanvasItem).visible = false
		var bars := Sprite2D.new()
		bars.name = "Grade"
		bars.texture = closed_art
		var s := art_height / closed_art.get_height()
		bars.scale = Vector2(s, s)
		bars.offset = Vector2(0, -closed_art.get_height() / 2.0)
		bars.position = Vector2(0, PILLAR_TILES * 16.0) # a base da colisão (32 x 128, centrada)
		add_child(bars)
	if starts_open and boss != null and boss.has_signal(&"awakened"):
		_set_open(true)
		boss.connect(&"awakened", _set_open.bind(false))
	else:
		_show_open_art(false)

func _set_open(open: bool) -> void:
	visible = not open
	_show_open_art(open)
	($CollisionShape2D as CollisionShape2D).set_deferred("disabled", open)
	if not open:
		AudioManager.play(&"carrasco_impact", global_position)
		GameFeel.shake(3.0, 0.2)

func _on_boss_died() -> void:
	_show_open_art(true)
	super._on_boss_died()

func _show_open_art(open: bool) -> void:
	var art := get_node_or_null(open_art) as CanvasItem
	if art != null:
		art.visible = open

func is_open() -> bool:
	return not visible
