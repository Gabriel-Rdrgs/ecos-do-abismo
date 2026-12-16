extends Node2D
class_name PostureBar

## Barra fina de postura sobre um inimigo comum (filha do inimigo, na altura da cabeça).
## Só aparece quando a postura foi danificada e some quando ela volta cheia.
## A barra encolhe das pontas para o meio (dourado gasto). Atordoado: fica branco-dourada, pulsando,
## e encolhe com o tempo que falta de atordoamento; três faíscas giram em cima (tontura).
## Só escuta o PostureComponent do pai (sinais); não decide nada de jogo.

const WIDTH: float = 38.0
const HEIGHT: float = 3.0
const BACK_COLOR := Color(0.05, 0.05, 0.06, 0.8)
const FILL_COLOR := Color(0.78, 0.64, 0.38) # dourado gasto
const STUN_COLOR := Color(1.0, 0.95, 0.78) # branco-dourado: aberto para o golpe de misericórdia
## Faíscas da tontura: elipse acima da barra.
const SPARK_RADIUS := Vector2(13.0, 4.0)
const SPARK_Y: float = -9.0

var _posture: PostureComponent
var _ratio: float = 1.0
var _fade: Tween

func _ready() -> void:
	z_index = 20
	modulate.a = 0.0
	set_process(false)
	# o irmão "Posture" (o @onready do inimigo ainda não rodou: os filhos ficam prontos antes do pai)
	var enemy := get_parent() as EnemyBase
	_posture = get_parent().get_node_or_null("Posture") as PostureComponent
	if enemy == null or _posture == null:
		queue_free()
		return
	_posture.posture_changed.connect(_on_posture_changed)
	_posture.broken.connect(_on_broken)
	_posture.recovered.connect(_on_recovered)
	enemy.died.connect(_on_died)

func _on_posture_changed(current: float, maximum: float) -> void:
	_ratio = clampf(current / maximum, 0.0, 1.0)
	queue_redraw()
	if _posture.is_stunned:
		return
	if _ratio < 1.0:
		_show()
	else:
		_hide()

func _on_broken() -> void:
	_show()
	set_process(true)

func _on_recovered() -> void:
	set_process(false)
	queue_redraw()
	_hide()

func _on_died() -> void:
	set_process(false)
	_hide()

## Só roda atordoado: a barra encolhe com o tempo e pulsa.
func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-WIDTH / 2.0 - 1.0, -1.0, WIDTH + 2.0, HEIGHT + 2.0), BACK_COLOR)
	if _posture != null and _posture.is_stunned:
		var left := _posture.stun_left() / maxf(_posture.stun_time, 0.01)
		var pulse := 0.75 + 0.25 * sin(Time.get_ticks_msec() / 60.0)
		var w := WIDTH * left
		draw_rect(Rect2(-w / 2.0, 0.0, w, HEIGHT), Color(STUN_COLOR, pulse))
		var t := Time.get_ticks_msec() / 1000.0 * 5.0
		for i in 3:
			var a := t + TAU * i / 3.0
			var front := sin(a) > 0.0 # na frente da cabeça: maior e mais forte
			var pos := Vector2(cos(a) * SPARK_RADIUS.x, SPARK_Y + sin(a) * SPARK_RADIUS.y)
			draw_circle(pos, 1.8 if front else 1.2, Color(STUN_COLOR, 1.0 if front else 0.55))
		return
	var w2 := WIDTH * _ratio
	draw_rect(Rect2(-w2 / 2.0, 0.0, w2, HEIGHT), FILL_COLOR)

func _show() -> void:
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", 1.0, 0.12)

func _hide() -> void:
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_interval(0.4)
	_fade.tween_property(self, "modulate:a", 0.0, 0.5)
