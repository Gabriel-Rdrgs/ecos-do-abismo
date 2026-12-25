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
## Cena da morte do chefe (CarrascoFarewell): a vitória é salva na hora, mas a grade só sobe no `finished` dela.
@export var farewell: Node
## Sons do portão (cada área com o seu).
@export var close_sound: StringName = &"carrasco_impact"
@export var lift_sound: StringName = &"carrasco_chain"

## As barras dentro da arte da grade fechada (o resto é a moldura).
const BARS := Rect2(53.0, 41.0, 197.0, 211.0)
const LIFT_TIME := 1.5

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
		_show_open_art(_boss_defeated()) # chefe vencido antes: a sala apaga este nó e a grade levantada fica

func _boss_defeated() -> bool:
	if boss == null:
		return true
	var flag: Variant = boss.get_script().get_script_constant_map().get("DEFEATED_FLAG")
	return flag is String and GameManager.has_flag(flag)

func _set_open(open: bool) -> void:
	visible = not open
	_show_open_art(open)
	($CollisionShape2D as CollisionShape2D).set_deferred("disabled", open)
	if not open:
		AudioManager.play(close_sound, global_position)
		GameFeel.shake(3.0, 0.2)

func _on_boss_died() -> void:
	if farewell == null or is_open():
		_show_open_art(true)
		super._on_boss_died()
		return
	_save_victory()
	farewell.connect(&"finished", _lift, CONNECT_ONE_SHOT)

## A grade sobe para dentro da verga, aos trancos, e o caminho abre.
func _lift() -> void:
	_show_open_art(true)
	($CollisionShape2D as CollisionShape2D).set_deferred("disabled", true)
	AudioManager.play(lift_sound, global_position)
	var bars := get_node_or_null(^"Grade") as Sprite2D
	if bars == null:
		queue_free()
		return
	bars.region_enabled = true
	bars.centered = false
	bars.offset = Vector2.ZERO
	_set_lift(0.0, bars)
	var t := create_tween()
	for step: float in [0.3, 0.62, 1.0]:
		t.tween_method(_set_lift.bind(bars), step - 0.32 if step < 1.0 else 0.62, step, LIFT_TIME / 3.0) \
			.set_trans(Tween.TRANS_BACK if step < 1.0 else Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_callback(AudioManager.play.bind(&"chain", global_position))
	t.tween_callback(AudioManager.play.bind(&"carrasco_impact", global_position, -4.0))
	t.tween_callback(queue_free)

func _set_lift(amount: float, bars: Sprite2D) -> void:
	var cut := clampf(amount, 0.0, 0.98) * BARS.size.y
	bars.region_rect = Rect2(BARS.position + Vector2(0, cut), BARS.size - Vector2(0, cut))
	var top_left := Vector2(-closed_art.get_width() * 0.5, PILLAR_TILES * 16.0 / bars.scale.y - closed_art.get_height())
	bars.position = (top_left + BARS.position) * bars.scale

func _show_open_art(open: bool) -> void:
	var art := get_node_or_null(open_art) as CanvasItem
	if art != null:
		art.visible = open

func is_open() -> bool:
	return not visible
