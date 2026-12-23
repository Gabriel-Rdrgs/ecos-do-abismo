extends Area2D
class_name CavernasGroundHazard

## Perigo marcado no chão (zona): primeiro um brilho LARANJA no ponto por `warn_time` s (não aparável:
## a resposta é sair dali), depois o golpe por `active_time` s e some.
## - `from_above` true: lascas de cristal caem do teto (Lapidário, "lapidar a sala").
## - `from_above` false: espinhos de cristal sobem do chão (Cristal Vivo).
## Ataque inimigo: Layer 32 / Mask 4. A posição é o ponto no chão (pés).
## Criado por código: CavernasGroundHazard.spawn(pai, posição, dano, aviso, de_cima).

signal struck

const TEX_WARN: Texture2D = preload("res://assets/sprites/enemy/cavernas_aviso_chao.png")
const TEX_SPIKES: Texture2D = preload("res://assets/sprites/enemy/cavernas_espinhos_cristal.png")

var damage: int = 30
var warn_time: float = 1.2
var active_time: float = 0.15
var from_above: bool = true
## Tira de 4 quadros (aviso, pontas, cheio, apagado), 2 px por px do jogo, chão 24 px acima da borda de baixo.
## Vazia: o aviso e os espinhos padrão.
var strip: Texture2D = null
var strike_sound: StringName = &"cristal_spike"
var width: float = 48.0
var height: float = 72.0

var _t: float = 0.0
var _hit: bool = false
var _struck_t: float = 0.0

static func spawn(parent: Node, pos: Vector2, amount: int, warn: float, above: bool) -> CavernasGroundHazard:
	var h := CavernasGroundHazard.new()
	h.damage = amount
	h.warn_time = warn
	h.from_above = above
	h.position = pos
	parent.add_child(h)
	return h

func _ready() -> void:
	name = "PerigoNoChao"
	z_index = 4
	collision_layer = 32
	collision_mask = 4
	monitorable = false
	monitoring = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(width, height)
	cs.shape = r
	cs.position = Vector2(0, -height / 2.0)
	add_child(cs)
	area_entered.connect(_on_area_entered)
	var warn := Timer.new()
	warn.one_shot = true
	warn.timeout.connect(_strike)
	add_child(warn)
	warn.start(warn_time)

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _strike() -> void:
	monitoring = true
	struck.emit()
	AudioManager.play(strike_sound, global_position)
	var done := Timer.new()
	done.one_shot = true
	done.timeout.connect(_finish)
	add_child(done)
	done.start(active_time)
	_struck_t = _t

func _finish() -> void:
	set_deferred("monitoring", false)
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	tween.tween_callback(queue_free)

func _on_area_entered(area: Area2D) -> void:
	if _hit or not area is HurtBox:
		return
	_hit = true
	(area as HurtBox).take_damage(CombatCalculator.calculate_enemy_damage(damage), global_position + Vector2(0, -height))

func _draw() -> void:
	if not monitoring and _t < warn_time:
		# aviso pintado: fissura ígnea no chão + facho de calor que pulsa mais rápido perto do golpe
		var k := clampf(_t / warn_time, 0.0, 1.0)
		var pulse := 0.5 + 0.5 * sin(_t * (8.0 + 20.0 * k))
		var warn_w := width * (1.15 + 0.15 * k)
		var warn_h := height * (1.35 if from_above else 0.95)
		var alpha := 0.48 + 0.45 * pulse * (0.4 + 0.6 * k)
		if strip != null:
			_draw_strip(0, clampf(k * 5.0, 0.0, 1.0))
		draw_texture_rect(TEX_WARN, Rect2(-warn_w * 0.5, -warn_h + 6.0, warn_w, warn_h), false, Color(1.0, 1.0, 1.0, alpha * (0.6 if strip != null else 1.0)))
		return
	if strip != null:
		var since := _t - _struck_t
		_draw_strip(1 if since < 0.04 else (2 if since < active_time else 3), 1.0)
		return
	# golpe pintado: feixe de cristais ocupando exatamente a área de impacto
	var spike_w := width * 1.18
	var spike_h := height * 1.12
	if from_above:
		# Lascas caindo do teto: inverte em Y dentro da área [-spike_h, +4] (pontas tocando o chão)
		draw_set_transform(Vector2(0.0, -spike_h * 0.5 + 4.0), 0.0, Vector2(1.0, -1.0))
		draw_texture_rect(TEX_SPIKES, Rect2(-spike_w * 0.5, -spike_h * 0.5, spike_w, spike_h), false, Color.WHITE)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		# Espinhos subindo do chão (Cristal Vivo)
		draw_texture_rect(TEX_SPIKES, Rect2(-spike_w * 0.5, -spike_h + 4.0, spike_w, spike_h), false, Color.WHITE)

func _draw_strip(frame: int, alpha: float) -> void:
	var cell := Vector2(strip.get_width() / 4.0, strip.get_height())
	draw_texture_rect_region(strip, Rect2(-cell.x * 0.25, -cell.y * 0.5 + 12.0, cell.x * 0.5, cell.y * 0.5),
		Rect2(cell.x * frame, 0.0, cell.x, cell.y), Color(1.0, 1.0, 1.0, alpha))
