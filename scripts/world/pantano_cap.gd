extends Node2D
class_name PantanoCap

## Chapéu de cogumelo sobre o lodo (layout_pantano.md, 2.2 e 5 M6; letra `O` no mapa): aceita pogo com qualquer arma
## (grupo `pogo_obstacle`, sem colisão de chão) e incha/murcha suavemente no ritmo da respiração do Pântano.
## Origem: centro do pé do chapéu (na linha do lodo/chão da célula).

const TILE := 32.0
const ART: Texture2D = preload("res://assets/sprites/world/pantano/pantano_chapeu.png")

@export_range(1, 6) var width_tiles: int = 2
## Ponto local (relativo à origem do chapéu) onde o caule se prende na parede ou no chão firme.
@export var stem_anchor: Vector2 = Vector2.ZERO
## Normal da superfície onde o caule nasce (UP = chão, LEFT/RIGHT = parede).
@export var stem_normal: Vector2 = Vector2.UP

var _sprite: Sprite2D
var _stalk: Node2D
var _base_scale := Vector2(0.5, 0.5)
var _breath_scale := 1.0
var _bounce_tween: Tween
var _flex: float = 0.0

func _ready() -> void:
	if stem_anchor.length_squared() > 4.0:
		_stalk = Node2D.new()
		_stalk.name = "Caule"
		_stalk.z_index = -1
		_stalk.draw.connect(_draw_stalk)
		add_child(_stalk)
		_stalk.queue_redraw()

	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.texture = ART
	_sprite.scale = _base_scale
	# pé do caule na origem (0, 0), chapéu subindo ~48 px
	_sprite.offset = Vector2(0.0, -ART.get_height() / 2.0)
	add_child(_sprite)

	var hurt := Area2D.new()
	hurt.name = "PogoBox"
	hurt.set_script(load("res://scripts/systems/hurt_box.gd"))
	hurt.collision_layer = 8
	hurt.collision_mask = 2
	hurt.add_to_group(&"pogo_obstacle")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width_tiles * TILE - 4.0, 26.0)
	shape.shape = rect
	shape.position = Vector2(0.0, -34.0)
	hurt.add_child(shape)
	add_child(hurt)
	hurt.hurt.connect(_on_pogo_hit)
	_connect_breath.call_deferred()

func _connect_breath() -> void:
	var breath := PantanoBreath.of(self)
	if breath == null:
		return
	breath.phase_changed.connect(_on_phase_changed)

func _on_phase_changed(phase: PantanoBreath.Phase) -> void:
	var target := 1.08 if phase == PantanoBreath.Phase.INHALE else (1.04 if phase == PantanoBreath.Phase.EXHALE else 1.0)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(_set_breath_scale, _breath_scale, target, 0.5)

func _set_breath_scale(v: float) -> void:
	_breath_scale = v
	if _bounce_tween == null or not _bounce_tween.is_running():
		_sprite.scale = _base_scale * Vector2(v, v)

## Velocidade vertical do super-quique no chapéu (mais alto que o pogo comum, estilo cogumelos elásticos).
func pogo_bounce_velocity() -> float:
	return -490.0

## Devolve 100% da stamina do golpe ao quicar no chapéu para manter o fluxo divertido.
func pogo_stamina_refund() -> float:
	return 1.0

func _on_pogo_hit(_amount: int, _source: Vector2) -> void:
	AudioManager.play(&"pantano_cap", global_position)
	_spawn_spores()
	if _bounce_tween != null:
		_bounce_tween.kill()
	_sprite.modulate = Color(1.22, 1.32, 1.08, 1.0)
	_bounce_tween = create_tween()
	_bounce_tween.set_parallel(true)
	_bounce_tween.tween_property(_sprite, "scale", _base_scale * Vector2(1.28, 0.66), 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bounce_tween.tween_property(_sprite, "modulate", Color.WHITE, 0.22)
	if _stalk != null:
		_bounce_tween.tween_method(_set_flex, 0.0, 1.0, 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bounce_tween.chain().tween_property(_sprite, "scale", _base_scale * Vector2(0.88, 1.18), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if _stalk != null:
		_bounce_tween.parallel().tween_method(_set_flex, 1.0, -0.35, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bounce_tween.chain().tween_property(_sprite, "scale", _base_scale * Vector2(_breath_scale, _breath_scale), 0.14).set_trans(Tween.TRANS_SINE)
	if _stalk != null:
		_bounce_tween.parallel().tween_method(_set_flex, -0.35, 0.0, 0.14).set_trans(Tween.TRANS_SINE)

func _set_flex(v: float) -> void:
	_flex = v
	if _stalk != null:
		_stalk.queue_redraw()

## Desenha um caule fúngico curvo e orgânico (estilo Ermos Fúngicos de Hollow Knight),
## saindo da base do chapéu até a parede ou chão firme onde está enraizado.
func _draw_stalk() -> void:
	if _stalk == null:
		return
	var p0 := Vector2(0.0, -6.0)
	var p3 := stem_anchor
	var dist := p0.distance_to(p3)
	if dist < 4.0:
		return

	var n := stem_normal.normalized() if stem_normal.length_squared() > 0.01 else Vector2.UP
	var handle := minf(dist * 0.38, 95.0)
	# Sai reto para baixo do caule pintado do chapéu, com leve curva orgânica
	var sway := sin(global_position.x * 0.03 + global_position.y * 0.02) * minf(dist * 0.10, 16.0)
	var p1 := p0 + Vector2(sway * 0.35, handle * 0.85 + _flex * 8.0)
	var p2 := p3 + n * handle + Vector2(-sway * 0.45, _flex * 5.0)

	const SEGS := 16
	var pts: PackedVector2Array = []
	var widths: PackedFloat32Array = []
	var shade_pts: PackedVector2Array = []
	var hi_pts: PackedVector2Array = []

	for i in range(SEGS + 1):
		var t := float(i) / float(SEGS)
		var u := 1.0 - t
		var pt := (u * u * u) * p0 + (3.0 * u * u * t) * p1 + (3.0 * u * t * t) * p2 + (t * t * t) * p3
		var tan_v := (3.0 * u * u) * (p1 - p0) + (6.0 * u * t) * (p2 - p1) + (3.0 * t * t) * (p3 - p2)
		if tan_v.length_squared() < 0.001:
			tan_v = (p3 - p0).normalized()
		else:
			tan_v = tan_v.normalized()
		var perp := Vector2(-tan_v.y, tan_v.x)
		# Largura acompanha o caule pintado do sprite (~13 px) e alarga suavemente até a raiz
		var w := lerpf(13.0, 18.5, t) + pow(t, 3.0) * 9.0
		pts.append(pt)
		widths.append(w)
		shade_pts.append(pt + perp * (w * 0.22))
		hi_pts.append(pt - perp * (w * 0.22))

	# Contorno escuro pintado, corpo bege-oliva, sombra lateral e brilho sutil (paleta do pantano_chapeu.png)
	var col_out := Color(0.18, 0.16, 0.13, 1.0)
	var col_in := Color(0.65, 0.59, 0.49, 1.0)
	var col_shade := Color(0.46, 0.41, 0.33, 0.68)
	for i in range(SEGS):
		var w_out := (widths[i] + widths[i + 1]) * 0.5 + 4.0
		_stalk.draw_line(pts[i], pts[i + 1], col_out, w_out, true)
		_stalk.draw_circle(pts[i], w_out * 0.5, col_out)
	_stalk.draw_circle(pts[SEGS], (widths[SEGS] + 4.0) * 0.5, col_out)
	for i in range(SEGS):
		var w_in := (widths[i] + widths[i + 1]) * 0.5
		_stalk.draw_line(pts[i], pts[i + 1], col_in, w_in, true)
		_stalk.draw_circle(pts[i], w_in * 0.5, col_in)
	_stalk.draw_circle(pts[SEGS], widths[SEGS] * 0.5, col_in)
	for i in range(SEGS):
		var w_sh := (widths[i] + widths[i + 1]) * 0.24
		_stalk.draw_line(shade_pts[i], shade_pts[i + 1], col_shade, w_sh, true)
	_stalk.draw_polyline(hi_pts, Color(0.81, 0.76, 0.65, 0.62), 2.4, true)

	# Base enraizada na pedra/lodo (pequeno bulbo musgoso para nunca parecer cortado)
	var base_dir := Vector2(-n.y, n.x)
	_stalk.draw_circle(p3 - n * 2.0, 12.0, Color(0.22, 0.22, 0.17, 0.92))
	_stalk.draw_circle(p3 - n * 3.0 + base_dir * 7.0, 6.5, Color(0.32, 0.34, 0.24, 0.88))
	_stalk.draw_circle(p3 - n * 3.0 - base_dir * 7.0, 6.5, Color(0.32, 0.34, 0.24, 0.88))

func _spawn_spores() -> void:
	var burst := CPUParticles2D.new()
	burst.emitting = true
	burst.one_shot = true
	burst.explosiveness = 0.9
	burst.amount = 14
	burst.lifetime = 0.55
	burst.position = Vector2(0.0, -34.0)
	burst.direction = Vector2(0.0, -1.0)
	burst.spread = 72.0
	burst.initial_velocity_min = 45.0
	burst.initial_velocity_max = 120.0
	burst.gravity = Vector2(0.0, 90.0)
	burst.scale_amount_min = 2.0
	burst.scale_amount_max = 4.0
	burst.color = Color(0.84, 0.92, 0.56, 0.85)
	add_child(burst)
	get_tree().create_timer(0.7).timeout.connect(func() -> void: if is_instance_valid(burst): burst.queue_free())
