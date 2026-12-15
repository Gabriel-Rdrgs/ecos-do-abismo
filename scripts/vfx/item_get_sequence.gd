extends Node2D
class_name ItemGetSequence

## "Item obtido" (itens úteis: Veio de Âmbar, memórias). O jogo pausa por um instante e o item faz
## uma pequena cerimônia: sobe até acima da cabeça do Eco-Vagante girando, brilha com um anel de luz
## que se abre, e mergulha nele (clarão + partículas + tremor). Depois o jogo volta e o letreiro aparece.
## Uso (no pickup): ItemGetSequence.play(self, $Visual, player, cor, vfx) — o Visual do item é levado
## para a sequência; o pickup pode se apagar logo depois. Sinal `finished` quando o jogo volta.
## Roda com o jogo pausado (process_mode = Always); a animação é só de Tweens (sem esperas por código).

signal finished

const RISE_TIME: float = 0.35
const HOLD_TIME: float = 0.45
const DIVE_TIME: float = 0.18
## Altura acima do centro do player onde o item para e brilha.
const ABOVE: float = 64.0
const RING_RADIUS: float = 46.0

var _player: Node2D
var _color: Color
var _vfx: PackedScene
var _ring_t: float = 0.0 # 0..1: anel se abrindo e sumindo
var _flash: float = 0.0  # brilho em volta do item
var _done: bool = false

## Começa a cerimônia. `visual` é o nó do desenho do item (vai ser movido para cá).
static func play(item: Node2D, visual: Node2D, player: Node2D, color: Color, vfx: PackedScene) -> ItemGetSequence:
	var seq := ItemGetSequence.new()
	seq._player = player
	seq._color = color
	seq._vfx = vfx
	item.get_parent().add_child(seq)
	seq.global_position = visual.global_position
	visual.reparent(seq)
	visual.position = Vector2.ZERO
	seq._start(visual)
	return seq

func _start(visual: Node2D) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 20
	get_tree().paused = true
	AudioManager.play(&"item_get")
	var top := _player.global_position + Vector2(0, -ABOVE)
	var tween := create_tween()
	# sobe girando um pouco
	tween.set_parallel()
	tween.tween_property(self, "global_position", top, RISE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(visual, "scale", Vector2.ONE * 1.5, RISE_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(visual, "rotation", TAU, RISE_TIME + HOLD_TIME)
	# brilha: anel se abre e o halo pulsa
	tween.set_parallel(false)
	tween.tween_callback(GameFeel.shake.bind(2.0, 0.15))
	tween.set_parallel()
	tween.tween_method(_set_ring, 0.0, 1.0, HOLD_TIME + 0.2)
	tween.tween_method(_set_flash, 1.0, 0.35, HOLD_TIME)
	# mergulha no player
	tween.set_parallel(false)
	tween.tween_property(self, "global_position", _player.global_position, DIVE_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(visual, "scale", Vector2.ONE * 0.3, DIVE_TIME)
	tween.tween_callback(_absorb)

## Segurança: se a sala trocar no meio (ou o nó sair antes da hora), o jogo não fica pausado.
func _exit_tree() -> void:
	if not _done:
		get_tree().paused = false

func _set_ring(value: float) -> void:
	_ring_t = value
	queue_redraw()

func _set_flash(value: float) -> void:
	_flash = value
	queue_redraw()

func _draw() -> void:
	if _flash > 0.0:
		for i in 4:
			var r := 10.0 + i * 9.0
			draw_circle(Vector2.ZERO, r, Color(_color, _flash * 0.22 / (i + 1)))
		# raios curtos girando em volta do item (brilho de "coisa preciosa")
		for i in 8:
			var a := i * TAU / 8.0 + _ring_t * 1.5
			var inner := 16.0
			var outer := inner + (14.0 if i % 2 else 26.0) * _flash
			draw_line(Vector2.from_angle(a) * inner, Vector2.from_angle(a) * outer, Color(1, 0.97, 0.85, _flash * 0.9), 2.0)
	if _ring_t > 0.0 and _ring_t < 1.0:
		var radius := RING_RADIUS * (0.2 + _ring_t)
		var alpha := 1.0 - _ring_t
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(_color, alpha), 4.0 * alpha + 1.5)
		draw_arc(Vector2.ZERO, radius * 0.7, 0.0, TAU, 48, Color(1, 1, 1, alpha * 0.6), 1.5)

## Chegou no player: clarão, partículas do item e o jogo volta.
func _absorb() -> void:
	_done = true
	get_tree().paused = false
	if _vfx != null:
		var fx := _vfx.instantiate() as Node2D
		get_parent().add_child(fx)
		fx.global_position = _player.global_position
	GameFeel.shake(4.0, 0.2)
	finished.emit()
	queue_free()
