@tool
extends Node2D
class_name HangingSlab

## Laje de pedra pendurada por correntes (regra da auditoria de 14/12: plataforma solta no ar
## sempre tem correntes). A origem do nó é o MEIO DO TOPO da laje.
##   - 2 correntes: fixa. Ao pousar, afunda um pouco e volta (mola), as correntes esticam e sobe poeira.
##   - 1 corrente: instável. Ao pousar, treme por `tip_delay` s, gira e derruba quem está em cima;
##     depois de `reset_time` s volta para o lugar.
## As correntes sobem até o teto (procurado com um raio na Layer 5, até `max_chain_length`).
## Nós (criados aqui): Pivot (gira) > Body (AnimatableBody2D, Layer 5, atravessável por baixo) e Sensor
## (Area2D, Mask 1: sabe quem está em cima para reagir ao sinal `landed` do player).

const TILE := 32.0
const CHAIN_TEX: Texture2D = preload("res://assets/sprites/world/ruinas/deco_corrente.png")
## Corrente mais fina e apagada que a decoração comum: ela é informação de fundo; quem tem que saltar aos
## olhos é a laje (onde pisar). Ajuste aqui se a sala ficar "poluída" de linhas verticais.
const CHAIN_SCALE := 0.4
const CHAIN_TINT := Color(0.7, 0.68, 0.72)
const DUST_VFX: PackedScene = preload("res://scenes/vfx/vfx_dust.tscn")

## Arte da laje: a mesma "skin" do terreno da sala (RuinTerrainArt.SKINS: "ruinas", "santuario").
@export var skin: String = "ruinas":
	set(value):
		skin = value
		_load_skin()
		queue_redraw()
		if _pivot != null:
			_pivot.queue_redraw()
@export_range(1, 2) var chain_count: int = 2:
	set(value):
		chain_count = value
		queue_redraw()
@export_range(2, 12) var width_tiles: int = 4:
	set(value):
		width_tiles = value
		_rebuild()
## Até onde procura o teto para prender as correntes (px). Sem teto: corrente deste tamanho.
@export var max_chain_length: float = 700.0
@export_group("Laje fixa (2 correntes)")
## Quanto afunda ao receber o player (px, cresce com a velocidade da queda).
@export var dip_depth: float = 4.0
@export_group("Laje instável (1 corrente)")
## Tempo tremendo antes de girar (o aviso), quanto gira, e tempo até voltar.
@export var tip_delay: float = 0.55
@export var tip_angle_degrees: float = 75.0
@export var tip_time: float = 0.22
@export var reset_time: float = 2.2

var _pivot: Node2D
var _body: AnimatableBody2D
var _sensor: Area2D
var _chain_tops: Array[float] = [] ## y local onde cada corrente se prende (vazio no editor: 160 px)
var _rider: Player = null
var _tipping: bool = false
var _tween: Tween
var _shake_left: float = 0.0
var _physics_frames: int = 0

func _ready() -> void:
	_rebuild()
	if Engine.is_editor_hint():
		return
	set_physics_process(true) # procura o teto depois que o Terrain entra na física (ver _physics_process)
	_sensor.body_entered.connect(_on_sensor_body_entered)
	_sensor.body_exited.connect(_on_sensor_body_exited)

func _rebuild() -> void:
	if not is_inside_tree():
		return
	var w := width_tiles * TILE
	if _pivot == null:
		_pivot = Node2D.new()
		_pivot.name = "Pivot"
		_pivot.draw.connect(_draw_slab)
		add_child(_pivot)
		_body = AnimatableBody2D.new()
		_body.name = "Body"
		_body.collision_layer = 16
		_body.collision_mask = 0
		_body.sync_to_physics = true
		_body.add_to_group("hanging_slab_body")
		var shape := CollisionShape2D.new()
		shape.one_way_collision = true
		shape.shape = RectangleShape2D.new()
		_body.add_child(shape)
		_pivot.add_child(_body)
		_sensor = Area2D.new()
		_sensor.name = "Sensor"
		_sensor.collision_layer = 0
		_sensor.collision_mask = 1
		_sensor.monitorable = false
		var sensor_shape := CollisionShape2D.new()
		sensor_shape.shape = RectangleShape2D.new()
		_sensor.add_child(sensor_shape)
		_pivot.add_child(_sensor)
	var body_shape := _body.get_child(0) as CollisionShape2D
	(body_shape.shape as RectangleShape2D).size = Vector2(w, 8.0)
	body_shape.position = Vector2(0, 4.0)
	var sensor_shape2 := _sensor.get_child(0) as CollisionShape2D
	(sensor_shape2.shape as RectangleShape2D).size = Vector2(w - 4.0, 12.0)
	sensor_shape2.position = Vector2(0, -6.0)
	queue_redraw()

## Desce (dy > 0) ou sobe a laje inteira; as correntes continuam presas no mesmo ponto do teto (DropBridge).
func shift(dy: float) -> void:
	_body.sync_to_physics = false # com ele ligado, mover um nó acima do corpo não chega à física
	position.y += dy
	for i in _chain_tops.size():
		_chain_tops[i] -= dy
	queue_redraw()

## Assentou no lugar: poeira e o balanço de quem recebe um peso.
func settle() -> void:
	_spawn_dust(1.2)
	_dip(1.5)

## Prende as correntes no teto de verdade (primeiro bloco do Mundo acima da laje).
func _find_ceiling() -> void:
	var space := get_world_2d().direct_space_state
	# a corrente pode se prender embaixo de uma laje fixa, mas nunca numa de uma corrente (ela gira)
	var others: Array[RID] = [_body.get_rid()]
	for b: Node in get_tree().get_nodes_in_group("hanging_slab_body"):
		var slab := b.get_parent().get_parent() as HangingSlab
		if slab != null and slab.chain_count == 1:
			others.append((b as CollisionObject2D).get_rid())
	_chain_tops.clear()
	for x: float in _chain_xs():
		var from := global_position + Vector2(x, -4.0)
		var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, -max_chain_length), 16)
		query.exclude = others
		var hit := space.intersect_ray(query)
		_chain_tops.append(-max_chain_length if hit.is_empty() else (hit.position as Vector2).y - global_position.y)
	queue_redraw()

## Os blocos do Terrain só respondem a raios depois do primeiro passo de física: espera dois.
func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_physics_frames += 1
	if _physics_frames >= 2:
		_find_ceiling()
		set_physics_process(false)

func _chain_xs() -> Array[float]:
	var w := width_tiles * TILE
	if chain_count == 1:
		return [0.0]
	return [-w / 2.0 + 14.0, w / 2.0 - 14.0]

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if _shake_left > 0.0:
		_shake_left -= delta
		if _shake_left > 0.0:
			var k := 1.0 - (_shake_left / maxf(tip_delay, 0.01))
			var amp := 1.4 + 1.4 * k
			_pivot.position.x = randf_range(-amp, amp)
			var pulse := 0.5 + 0.5 * sin(k * PI * 6.0)
			_pivot.modulate = Color.WHITE.lerp(Color(1.18, 0.88, 0.68), 0.35 + 0.45 * pulse * k)
		else:
			_pivot.position.x = 0.0
			_pivot.modulate = Color.WHITE
	if _tween != null and _tween.is_running():
		queue_redraw() # a corrente acompanha a laje

func _draw() -> void:
	# correntes: do teto até o ponto de prender (acompanham a laje quando ela afunda;
	# na laje de uma corrente, o ponto é o pivô, que não sai do lugar quando ela gira)
	var attach_y := _pivot.position.y if _pivot != null else 0.0
	var chain_w := CHAIN_TEX.get_width() * CHAIN_SCALE
	var piece := CHAIN_TEX.get_height() * CHAIN_SCALE
	var xs := _chain_xs()
	for i in xs.size():
		var x := xs[i]
		var y := _chain_tops[i] if i < _chain_tops.size() else -160.0
		var bottom := attach_y + 2.0
		while y < bottom - 1.0:
			var h := minf(piece, bottom - y)
			draw_texture_rect_region(CHAIN_TEX, Rect2(x - chain_w / 2.0, y, chain_w, h),
				Rect2(0, 0, CHAIN_TEX.get_width(), h / CHAIN_SCALE), CHAIN_TINT)
			y += piece
	if _pivot != null:
		_pivot.queue_redraw()

var _slab_left: Texture2D
var _slab_middle: Array[Texture2D] = []
var _slab_right: Texture2D

func _load_skin() -> void:
	var data: Dictionary = RuinTerrainArt.SKINS.get(skin, RuinTerrainArt.SKINS["ruinas"])
	var base: String = data["dir"]
	_slab_left = load(base + "laje_esq.png")
	_slab_middle = [load(base + "laje_meio1.png"), load(base + "laje_meio2.png")]
	_slab_right = load(base + "laje_dir.png")

func _draw_slab() -> void:
	_draw_slab_on(_pivot, width_tiles * TILE)

func _draw_slab_on(canvas: CanvasItem, w: float) -> void:
	var x0 := -w / 2.0
	for i in width_tiles:
		if _slab_left == null:
			_load_skin()
		var tex: Texture2D = _slab_middle[i % _slab_middle.size()]
		if i == 0:
			tex = _slab_left
		elif i == width_tiles - 1:
			tex = _slab_right
		canvas.draw_texture_rect(tex, Rect2(x0 + i * TILE, 0.0, TILE, TILE), false)
	if chain_count == 1:
		# argola de ferro onde a corrente única se prende
		canvas.draw_circle(Vector2(0, 2), 4.0, Color(0.22, 0.2, 0.19))
		canvas.draw_circle(Vector2(0, 2), 2.0, Color(0.4, 0.36, 0.32))

func _on_sensor_body_entered(body: Node2D) -> void:
	var player := body as Player
	if player != null and _rider == null:
		_rider = player
		player.landed.connect(_on_rider_landed)

func _on_sensor_body_exited(body: Node2D) -> void:
	if body == _rider:
		_rider.landed.disconnect(_on_rider_landed)
		_rider = null

## O player que está em cima pousou: se foi nesta laje, ela reage.
func _on_rider_landed(fall_speed: float) -> void:
	if not _rider.is_on_floor() or _rider.get_last_slide_collision() == null:
		return
	if _rider.get_last_slide_collision().get_collider() != _body:
		return
	_spawn_dust(clampf(fall_speed / 500.0, 0.4, 1.4))
	if chain_count == 2:
		_dip(clampf(fall_speed / 450.0, 0.5, 1.5))
	elif not _tipping:
		_start_tip()

func _dip(k: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_SINE)
	_tween.tween_property(_pivot, "position:y", dip_depth * k, 0.07).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_pivot, "position:y", -dip_depth * 0.35 * k, 0.12).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(_pivot, "position:y", 0.0, 0.14).set_ease(Tween.EASE_IN_OUT)

## Treme (aviso), gira para o lado em que o player está e derruba; depois volta.
func _start_tip() -> void:
	_tipping = true
	AudioManager.play(&"slab_creak", global_position) # o rangido é o aviso: vai virar
	var side := 1.0
	if _rider != null and _rider.global_position.x < global_position.x:
		side = -1.0
	_shake_left = tip_delay
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(tip_delay)
	_tween.tween_callback(_set_solid.bind(false)) # quem está em cima escorrega e cai junto com a virada
	_tween.tween_callback(AudioManager.play.bind(&"slab_tip", global_position)) # pedra arrastando ao virar
	_tween.tween_property(_pivot, "rotation", deg_to_rad(tip_angle_degrees) * side, tip_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_interval(reset_time)
	_tween.tween_callback(AudioManager.play.bind(&"slab_return", global_position)) # corrente e pedra assentando
	_tween.tween_property(_pivot, "rotation", 0.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(_set_solid.bind(true))
	_tween.tween_callback(func() -> void: _tipping = false)

func _set_solid(solid: bool) -> void:
	(_body.get_child(0) as CollisionShape2D).set_deferred("disabled", not solid)
	if not solid:
		_spawn_dust(0.8)

func _spawn_dust(strength: float) -> void:
	var dust := DUST_VFX.instantiate() as DustPuff
	dust.strength = strength
	dust.global_position = global_position + Vector2(0, 2)
	get_parent().add_child(dust)
