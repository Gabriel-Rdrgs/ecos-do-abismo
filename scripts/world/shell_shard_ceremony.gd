extends Node2D
class_name ShellShardCeremony

## Depois de ganhar um Estilhaço de Casca: quatro pedaços em volta do player, acesos os que ele já tem, e o letreiro.
## No quarto, a cerimônia é maior: os pedaços se fecham em volta dele, com clarão, tremor e som próprios.
## Não pausa o jogo; segue o player porque é filho dele. Uso: ShellShardCeremony.play(player).

const COLOR := Color(1.0, 0.9, 0.68)
const EMPTY := Color(0.6, 0.58, 0.55, 0.35)
const OPEN_RADIUS := 46.0
const CLOSED_RADIUS := 30.0
const PIECE_ARC := PI / 2.0 - 0.34
const SHOW_TIME := 1.5

var _lit: int = 0
var _radius: float = OPEN_RADIUS
var _new_glow: float = 1.0
var _flash: float = 0.0

static func play(player: Player) -> ShellShardCeremony:
	var fx := ShellShardCeremony.new()
	fx.name = "ShellShardCeremony"
	var have := player.stats.shell_shards % PlayerStats.SHARDS_PER_SHELL
	fx._lit = have if have > 0 else PlayerStats.SHARDS_PER_SHELL
	player.add_child(fx)
	return fx

func _ready() -> void:
	z_index = 20
	var complete := _lit == PlayerStats.SHARDS_PER_SHELL
	var tween := create_tween()
	tween.tween_method(_set_glow, 3.0, 1.0, 0.5)
	if complete:
		tween.tween_method(_set_radius, OPEN_RADIUS, CLOSED_RADIUS, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tween.tween_callback(_close_shell)
		tween.tween_method(_set_flash, 1.0, 0.0, 0.9)
		tween.tween_interval(0.6)
	else:
		_banner("Estilhaço de Casca", "%d de %d" % [_lit, PlayerStats.SHARDS_PER_SHELL])
		tween.tween_interval(SHOW_TIME)
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)

func _close_shell() -> void:
	AudioManager.play(&"eco_recover")
	GameFeel.shake(6.0, 0.35)
	_banner("Casca Inteira", "+%d de vida máxima" % PlayerStats.HP_PER_SHELL)

func _banner(title: String, subtitle: String) -> void:
	get_tree().call_group("rest_menu", "show_banner", title, subtitle)

func _set_glow(value: float) -> void:
	_new_glow = value
	queue_redraw()

func _set_radius(value: float) -> void:
	_radius = value
	queue_redraw()

func _set_flash(value: float) -> void:
	_flash = value
	queue_redraw()

func _draw() -> void:
	if _flash > 0.0:
		for i in 4:
			draw_circle(Vector2.ZERO, _radius + 8.0 + i * 12.0, Color(COLOR, _flash * 0.16))
		draw_arc(Vector2.ZERO, _radius + (1.0 - _flash) * 60.0, 0.0, TAU, 48, Color(COLOR, _flash), 3.0)
	# de cima, no sentido do relógio
	for i in PlayerStats.SHARDS_PER_SHELL:
		var mid := -PI / 2.0 + (i + 0.5) * TAU / PlayerStats.SHARDS_PER_SHELL
		var on := i < _lit
		var width := 6.0 if on else 3.0
		if i == _lit - 1:
			width *= _new_glow
		draw_arc(Vector2.ZERO, _radius, mid - PIECE_ARC / 2.0, mid + PIECE_ARC / 2.0, 14, COLOR if on else EMPTY, width)
