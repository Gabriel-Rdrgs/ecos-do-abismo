extends Area2D
class_name PantanoMist

## Névoa do Pântano (layout_pantano.md, 2.1): cobre um trecho do chão (`,` no mapa) até 2 tiles de altura quando o
## brejo expira (PantanoBreath). Dentro dela, o 1º segundo é de graça; depois, um golpe de apoio da faixa (46 na F2)
## a cada 1,2 s. Saiu, parou: não existe "envenenado". No alto (um toco de 2), não chega.
## `always_on` (`:` no mapa): a névoa que nunca baixa, até a marca `until_flag` (o Rei vencido).
## A origem é o canto de BAIXO à ESQUERDA, em cima do chão. Arte provisória: desenhada aqui (manchas que respiram).
## Collision: Layer 0, Mask 1 (corpo do player).

const TILE := 32.0
const GRACE_TIME := 1.0
const TICK_TIME := 1.2
## Peso do golpe de apoio (DifficultyTiers): 0,6 de um golpe comum = 46 na F2.
const SUPPORT_WEIGHT := 0.6
const FOG_COLOR := Color(0.62, 0.68, 0.44)

signal activated(on: bool)

@export_range(1, 60) var width_tiles: int = 4
@export_range(1, 8) var height_tiles: int = 2
## Bocas da névoa: colunas (em tiles, contadas a partir da borda esquerda) onde ela sai do chão.
@export var vents: PackedInt32Array = PackedInt32Array()
## Sempre ligada (não segue a respiração) até `until_flag` existir no save.
@export var always_on: bool = false
@export var until_flag: String = ""
## Controlada pelo chefe da arena (M8), não pelo relógio global da área.
@export var manual_control: bool = false

var active: bool = false
## 0 = sem névoa, 1 = cheia (anima a entrada e a saída).
var density: float = 0.0:
	set(value):
		density = value
		queue_redraw()

var _player: Player
var _grace: Timer
var _tick: Timer
var _tween: Tween
var _time: float = 0.0

func _ready() -> void:
	# Névoa não deve receber PointLight2D (evita cintilação sobre o Eco-Vagante e inimigos)
	light_mask = 0
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unshaded
	add_to_group(&"pantano_mist") # o Fungo procura a névoa ligada em cima dele para cuspir mais
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width_tiles * TILE - 8.0, height_tiles * TILE)
	shape.shape = rect
	shape.position = Vector2(width_tiles * TILE / 2.0, -height_tiles * TILE / 2.0)
	add_child(shape)
	_grace = _make_timer(GRACE_TIME, true, _on_grace_timeout)
	_tick = _make_timer(TICK_TIME, false, _hurt)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if manual_control:
		_set_active(false, true)
		return
	if always_on:
		_set_active(until_flag.is_empty() or not GameManager.has_flag(until_flag), true)
		return
	_connect_breath.call_deferred()

func set_boss_active(on: bool) -> void:
	_set_active(on, false)

## A névoa do Rei sobe um tile na fase 3: a galeria baixa deixa de ser abrigo inteiro.
func set_height_tiles(tiles: int) -> void:
	height_tiles = tiles
	var shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape != null and shape.shape is RectangleShape2D:
		var rect := shape.shape as RectangleShape2D
		rect.size = Vector2(width_tiles * TILE - 8.0, height_tiles * TILE)
		shape.position = Vector2(width_tiles * TILE / 2.0, -height_tiles * TILE / 2.0)
	queue_redraw()

## O ponto (global) está dentro da área da névoa (mesmo desligada)?
func covers(point: Vector2) -> bool:
	var local := to_local(point)
	return local.x >= 0.0 and local.x <= width_tiles * TILE and local.y <= 0.0 and local.y >= -height_tiles * TILE

func _make_timer(time: float, one_shot: bool, callback: Callable) -> Timer:
	var t := Timer.new()
	t.wait_time = time
	t.one_shot = one_shot
	t.timeout.connect(callback)
	add_child(t)
	return t

func _connect_breath() -> void:
	var breath := PantanoBreath.of(self)
	if breath == null:
		return
	breath.phase_changed.connect(_on_phase_changed)
	# entrou na sala no meio de uma expiração: a névoa já está lá
	_set_active(breath.phase == PantanoBreath.Phase.EXHALE and not breath.stopped, true)

func _on_phase_changed(phase: PantanoBreath.Phase) -> void:
	_set_active(phase == PantanoBreath.Phase.EXHALE, false)

func _set_active(on: bool, instant: bool) -> void:
	if on == active and not instant:
		return
	active = on
	if _tween != null:
		_tween.kill()
	if instant:
		density = 1.0 if on else 0.0
	else:
		_tween = create_tween()
		_tween.tween_property(self, "density", 1.0 if on else 0.0, 0.6 if on else 1.0)
	set_process(true)
	if on and _player != null:
		_grace.start()
	elif not on:
		_grace.stop()
		_tick.stop()
	activated.emit(on)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		if active:
			_grace.start()

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		_grace.stop()
		_tick.stop()

func _on_grace_timeout() -> void:
	_hurt()
	_tick.start()

func _hurt() -> void:
	if _player == null or not active or _player.is_dead:
		_tick.stop()
		return
	_player.take_damage(damage(), true) # sem tranco: a névoa arde, não empurra

## Dano de um tique: o golpe de apoio da faixa da sala.
func damage() -> int:
	var scene := get_tree().current_scene
	var tier := DifficultyTiers.tier_of_scene(scene.scene_file_path if scene != null else "")
	return CombatCalculator.enemy_damage(tier, DifficultyTiers.Threat.COMMON, SUPPORT_WEIGHT)

func _process(delta: float) -> void:
	_time += delta
	if density > 0.0 or not vents.is_empty():
		queue_redraw()

## A boca da T5 (processar_arte.py): o buraco com os lábios de fungo; o chão dela fica a VENT_FLOOR_TOP px do topo.
const VENT_ART: Texture2D = preload("res://assets/sprites/world/pantano/pantano_boca_nevoa.png")
const VENT_FLOOR_TOP := 14.6

func _draw() -> void:
	var w := width_tiles * TILE
	var h := height_tiles * TILE
	# as bocas: buracos no chão com lábio de fungo; soltam um fio de névoa enquanto o brejo respira
	var quiet := GameManager.has_flag(PantanoBreath.STOP_FLAG)
	for v: int in vents:
		var x := v * TILE + TILE / 2.0
		var size := VENT_ART.get_size() / 2.0
		draw_texture_rect(VENT_ART, Rect2(Vector2(x - size.x / 2.0, -VENT_FLOOR_TOP), size), false)
		if not quiet:
			var wisp := 0.15 + 0.1 * sin(_time * 2.0 + v)
			draw_circle(Vector2(x + sin(_time + v) * 3.0, -10.0), 7.0, Color(FOG_COLOR, wisp))
	if density <= 0.0:
		return
	# a névoa: manchas macias que sobem e descem devagar, mais densas embaixo, com topo irregular
	var puff := _puff_texture()
	var step := 26.0
	var i := 0
	var x0 := 0.0
	while x0 < w:
		var phase := float(i) * 1.7
		var top := h * (0.8 + 0.15 * sin(_time * 0.9 + phase))
		for k in 3:
			var center := Vector2(x0 + 9.0 * sin(_time * 0.6 + phase + k), -top * (0.2 + 0.3 * k))
			var r := 34.0 + 8.0 * sin(_time * 1.3 + phase + k)
			draw_texture_rect(puff, Rect2(center - Vector2(r, r), Vector2(r, r) * 2.0), false,
				Color(FOG_COLOR, density * (0.55 - 0.12 * k)))
		x0 += step
		i += 1

## Mancha redonda de borda macia (branca no meio, transparente na borda), criada uma vez e dividida por todas.
static var _puff: Texture2D
static func _puff_texture() -> Texture2D:
	if _puff == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 0.9))
		g.set_color(1, Color(1, 1, 1, 0.0))
		var tex := GradientTexture2D.new()
		tex.gradient = g
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(0.5, 0.0)
		tex.width = 64
		tex.height = 64
		_puff = tex
	return _puff
