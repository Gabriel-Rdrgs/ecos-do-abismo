extends CanvasLayer
class_name BossHealthBar

## Barra de vida do chefe, embaixo da tela (como nos Souls): nome + barra larga.
## Aparece quando o chefe acorda e some devagar quando ele morre.
## Escuta os sinais do chefe (awakened, health_changed, died); não decide nada de jogo. Avisa o registro de
## jogo (PlayLog) quando a luta começa e quando ele cai: todo chefe com barra já entra na conta.
## Os nós são montados por código (Root, Name, Back, Trail, Fill, PostureBack, Posture).
## Embaixo, uma faixa fina de postura (dourado gasto), visível só quando danificada; atordoado,
## ela fica branco-dourada.

const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const WIDTH: float = 560.0
const HEIGHT: float = 10.0
const FILL_COLOR := Color(0.62, 0.16, 0.12) # vermelho seco, apagado
const TRAIL_COLOR := Color(0.86, 0.78, 0.6) # off-white envelhecido: o que acabou de perder
const BACK_COLOR := Color(0.06, 0.06, 0.07, 0.85)
const POSTURE_HEIGHT: float = 3.0
const POSTURE_COLOR := Color(0.78, 0.64, 0.38)
const STUN_COLOR := Color(1.0, 0.95, 0.78)

@export var boss_name: String = "Guardião das Sombras"

var root: Control
var fill: ColorRect
var trail: ColorRect
var posture_fill: ColorRect
var posture_back: ColorRect
var _boss: EnemyBase
var _trail_tween: Tween
var _posture_tween: Tween

func _ready() -> void:
	layer = 5
	root = Control.new()
	root.name = "Root"
	root.theme = THEME
	root.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	root.position = Vector2(-WIDTH / 2.0, -64.0)
	root.size = Vector2(WIDTH, 40.0)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var label := Label.new()
	label.name = "Name"
	label.text = boss_name
	label.position = Vector2(0.0, -6.0)
	label.add_theme_color_override("font_color", Color(0.86, 0.82, 0.72))
	root.add_child(label)
	var back := _rect("Back", BACK_COLOR, Vector2(-2.0, 22.0), Vector2(WIDTH + 4.0, HEIGHT + 4.0))
	root.add_child(back)
	trail = _rect("Trail", TRAIL_COLOR, Vector2(0.0, 24.0), Vector2(WIDTH, HEIGHT))
	root.add_child(trail)
	fill = _rect("Fill", FILL_COLOR, Vector2(0.0, 24.0), Vector2(WIDTH, HEIGHT))
	root.add_child(fill)
	posture_back = _rect("PostureBack", BACK_COLOR, Vector2(WIDTH * 0.25 - 1.0, 38.0), Vector2(WIDTH * 0.5 + 2.0, POSTURE_HEIGHT + 2.0))
	root.add_child(posture_back)
	posture_fill = _rect("Posture", POSTURE_COLOR, Vector2(WIDTH * 0.25, 39.0), Vector2(WIDTH * 0.5, POSTURE_HEIGHT))
	posture_back.modulate.a = 0.0
	posture_fill.modulate.a = 0.0
	root.add_child(posture_fill)
	visible = false

func _rect(node_name: String, color: Color, pos: Vector2, rect_size: Vector2) -> ColorRect:
	var r := ColorRect.new()
	r.name = node_name
	r.color = color
	r.position = pos
	r.size = rect_size
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

func setup(boss: EnemyBase) -> void:
	_boss = boss
	boss.health_changed.connect(_on_health_changed)
	boss.died.connect(_on_died)
	if boss.has_signal(&"awakened"):
		boss.connect(&"awakened", _on_awakened)
	if boss.posture != null:
		boss.posture.posture_changed.connect(_on_posture_changed)
		boss.posture.broken.connect(_on_posture_broken)

func _on_awakened() -> void:
	GameManager.play_log.boss_started(boss_name)
	visible = true
	root.modulate.a = 0.0
	create_tween().tween_property(root, "modulate:a", 1.0, 0.6)

## Fração da vida que a barra mostra (o teste lê isto).
func ratio() -> float:
	return fill.size.x / WIDTH

func _on_health_changed(current: int, maximum: int) -> void:
	var w := WIDTH * clampf(float(current) / float(maximum), 0.0, 1.0)
	fill.size.x = w
	if _trail_tween != null:
		_trail_tween.kill()
	_trail_tween = create_tween()
	_trail_tween.tween_interval(0.35)
	_trail_tween.tween_property(trail, "size:x", w, 0.4)

## Postura: encolhe das pontas para o meio, como a barrinha dos inimigos comuns.
func _on_posture_changed(current: float, maximum: float) -> void:
	var r := clampf(current / maximum, 0.0, 1.0)
	var w := WIDTH * 0.5 * r
	posture_fill.size.x = w
	posture_fill.position.x = WIDTH / 2.0 - w / 2.0
	posture_fill.color = POSTURE_COLOR
	_fade_posture(1.0 if r < 1.0 else 0.0)

func _on_posture_broken() -> void:
	posture_fill.size.x = WIDTH * 0.5
	posture_fill.position.x = WIDTH * 0.25
	posture_fill.color = STUN_COLOR
	_fade_posture(1.0)

## Fração da postura que a faixa mostra (o teste lê isto).
func posture_ratio() -> float:
	return posture_fill.size.x / (WIDTH * 0.5)

func _fade_posture(alpha: float) -> void:
	if _posture_tween != null:
		_posture_tween.kill()
	_posture_tween = create_tween().set_parallel()
	var t := 0.12 if alpha > 0.0 else 0.6
	_posture_tween.tween_property(posture_fill, "modulate:a", alpha, t).set_delay(0.0 if alpha > 0.0 else 0.4)
	_posture_tween.tween_property(posture_back, "modulate:a", alpha, t).set_delay(0.0 if alpha > 0.0 else 0.4)

func _on_died() -> void:
	GameManager.play_log.boss_defeated(boss_name)
	var tween := create_tween()
	tween.tween_interval(1.5)
	tween.tween_property(root, "modulate:a", 0.0, 1.2)
