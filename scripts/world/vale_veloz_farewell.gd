extends Node2D
class_name ValeVelozFarewell

## Vale, C4: o fim do Eco do Colosso Veloz, sem lâmina (proposta_vale.md, seção 5). O player continua solto.
## Silêncio; ele tenta correr mais uma vez, tropeça, ajoelha e estende a mão. [E] segura a mão: a Investida.
## Depois ele se desfaz, as pegadas se apagam uma a uma, o portão abre (`finished`, VilaArenaGate), uma pedra do
## joelho cai e vira degrau, e o Fragmento da Chama VI aparece lá em cima.
## A vitória é salva na hora. Quem sai antes de segurar a mão o encontra ajoelhado, esperando.
## Durante a luta, uma parede invisível em cima do joelho impede de lutar de um lugar que ele não alcança.
## O corpo: a última linha da folha dele (VL7): corre, tropeça, de quatro, ajoelhado, a mão estendida.

signal finished

const FIRST_FRAME := 25 # corre; depois tropeça, de quatro, ajoelhado
const OFFER_FRAME := 29
const STUMBLE := 150.0

@export var boss: ValeVeloz
@export var fragment: Node2D
@export var trails: Array[NodePath] = []
@export var floor_y: float = 523.0
@export var arena_x: Vector2 = Vector2(128, 1664)
## Célula de cima, à esquerda, do degrau de pedra (2 x 2), no espaço do mapa.
@export var step_cell: Vector2i = Vector2i(4, 14)

var _body: Sprite2D
var _zone: Area2D
var _prompt: WorldPrompt
var _barrier: StaticBody2D
var _near: Player = null
var _taking: bool = false

func _ready() -> void:
	if GameManager.has_flag(ValeFootprint.CALM_FLAG):
		_make_step()
		return
	_set_fragment(false)
	if GameManager.has_flag(ValeVeloz.DEFEATED_FLAG):
		_make_body((arena_x.x + arena_x.y) / 2.0, 1, OFFER_FRAME)
		_offer()
	elif boss != null:
		_barrier = _make_barrier()
		boss.died.connect(_on_boss_died)
		boss.awakened.connect(_set_wind_calm.bind(true))

func _on_boss_died() -> void:
	boss.death_timer.timeout.disconnect(boss.queue_free)
	boss.death_timer.stop()
	var from := boss.global_position.x
	var side := 1 if from < (arena_x.x + arena_x.y) / 2.0 else -1 # corre para o lado aberto
	_make_body(from, side, FIRST_FRAME)
	var camera := get_viewport().get_camera_2d() as GameCamera
	if camera != null:
		camera.scene_zoom(1.12)
	var t := create_tween()
	t.tween_interval(1.3)
	t.tween_callback(AudioManager.play.bind(&"veloz_corre", Vector2(from, floor_y), -8.0))
	t.tween_property(_body, "position:x", from + side * STUMBLE * 0.7, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(_body, "frame", FIRST_FRAME + 1, 0.0) # tropeça
	t.tween_property(_body, "position:x", from + side * STUMBLE, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void:
		AudioManager.play(&"veloz_ajoelha", Vector2(_body.position.x, floor_y))
		GameFeel.shake(4.0, 0.3)
		ValeRollingStone.dust(self, Vector2(_body.position.x, floor_y - 6.0), 16, 0.0))
	t.tween_property(_body, "frame", FIRST_FRAME + 2, 0.0)
	t.tween_interval(1.1)
	t.tween_callback(_look_up) # olha para alguém, pela primeira vez
	t.tween_interval(1.0)
	t.tween_property(_body, "frame", OFFER_FRAME, 0.0)
	t.tween_interval(0.3)
	t.tween_callback(_offer)

## Na luta o vento é ele: a ventania da sala para, e volta depois que ele vai embora.
func _set_wind_calm(on: bool) -> void:
	var wind := get_node_or_null("../Foreground/Ventania") as VilaWindGust
	if wind != null:
		wind.set_calm(on)

# ---------------------------------------------------------------- a mão
func _make_body(x: float, side: int, frame: int) -> void:
	_body = Sprite2D.new()
	_body.name = "VelozAjoelhado"
	_body.texture = ValeVelozVisuals.SMALL
	_body.hframes = ValeVelozVisuals.SMALL_COLUMNS
	_body.vframes = ValeVelozVisuals.SMALL_ROWS
	_body.frame = frame
	_body.scale = Vector2(ValeVelozVisuals.SMALL_SCALE * side, ValeVelozVisuals.SMALL_SCALE)
	_body.offset.y = (0.5 - ValeVelozVisuals.SMALL_ANCHOR.y) * _body.texture.get_height() / ValeVelozVisuals.SMALL_ROWS
	_body.position = Vector2(x, floor_y)
	add_child(_body)

func _look_up() -> void:
	_body.frame = FIRST_FRAME + 3
	var player := GameManager.current_player()
	if player != null:
		_body.scale.x = absf(_body.scale.x) * (1.0 if player.global_position.x > _body.global_position.x else -1.0)

## A mão estendida espera o quanto for preciso.
func _offer() -> void:
	_prompt = (preload("res://scenes/world/world_prompt.tscn") as PackedScene).instantiate() as WorldPrompt
	_prompt.name = "Prompt"
	_prompt.position = _body.position + Vector2(0, -98)
	add_child(_prompt)
	_zone = Area2D.new()
	_zone.name = "Mao"
	_zone.collision_layer = 0
	_zone.collision_mask = 1
	_zone.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(120, 80)
	shape.shape = rect
	_zone.add_child(shape)
	_zone.position = _body.position + Vector2(signf(_body.scale.x) * 34.0, -52)
	_zone.body_entered.connect(func(body: Node2D) -> void:
		if body is Player and not _taking:
			_near = body as Player
			_prompt.show_text("Segurar a mão", true))
	_zone.body_exited.connect(func(body: Node2D) -> void:
		if body == _near:
			_near = null
			_prompt.hide())
	add_child(_zone)
	var breath := _body.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	breath.tween_property(_body, "modulate:a", 0.78, 1.3)
	breath.tween_property(_body, "modulate:a", 1.0, 1.3)

func _unhandled_input(event: InputEvent) -> void:
	if _near == null or _taking or not _near.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		take_hand(_near)

func take_hand(player: Player) -> void:
	_taking = true
	_prompt.hide()
	player.transition.hold()
	player.face(1 if _body.position.x > player.global_position.x else -1)
	player.abilities.unlock(PlayerCharge.ABILITY)
	GameManager.set_flag(ValeFootprint.CALM_FLAG)
	GameManager.save_progress()
	AudioManager.play(&"veloz_mao_dada", _body.global_position)
	var light := _make_light()
	var t := create_tween()
	t.tween_interval(0.6)
	t.tween_property(light, "modulate:a", 1.0, 1.6).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(light, "scale", Vector2(3.4, 3.4), 1.6).set_trans(Tween.TRANS_SINE)
	t.tween_callback(_show_ability.bind(player, light))

func _show_ability(player: Player, light: Node2D) -> void:
	var item := ItemData.find(String(PlayerCharge.ABILITY))
	var actions: Array[StringName] = [&"move_down", &"dash"]
	var screen := AbilityGetScreen.open(get_tree(), item.display_name, item.description, item.icon, actions, item.lore)
	screen.closed.connect(_let_go.bind(player, light))

## Ele se desfaz em luz, e as pegadas se apagam atrás dele.
func _let_go(player: Player, light: Node2D) -> void:
	player.transition.release()
	var camera := get_viewport().get_camera_2d() as GameCamera
	if camera != null:
		camera.scene_zoom(1.0)
	AudioManager.play(&"veloz_some", _body.global_position)
	_motes(_body.position + Vector2(0, -34))
	for path in trails:
		(get_node(path) as ValePrintTrail).fade_out(3.2)
	var gone := _body
	_body = null
	var t := create_tween()
	t.tween_property(gone, "self_modulate:a", 0.0, 1.8)
	t.parallel().tween_property(light, "modulate:a", 0.0, 1.8)
	t.tween_callback(gone.queue_free)
	t.tween_callback(light.queue_free)
	t.tween_interval(1.0)
	t.tween_callback(_finish)

func _finish() -> void:
	if _barrier != null:
		_barrier.queue_free()
	_make_step()
	var at := Vector2(32.0 * (step_cell.x + 1), floor_y - 32.0)
	ValeRollingStone.dust(self, at, 40, 0.0)
	AudioManager.play(&"vale_pedra_quebra", at)
	GameFeel.shake(4.0, 0.3)
	_set_fragment(true)
	if boss != null:
		boss.queue_free()
	_set_wind_calm(false)
	finished.emit()

# ---------------------------------------------------------------- peças
func _set_fragment(on: bool) -> void:
	if is_instance_valid(fragment):
		fragment.visible = on
		(fragment as Area2D).set_deferred("monitoring", on)

## O degrau que cai do joelho: a pedra do cenário, 2 x 2.
func _make_step() -> void:
	var step := StaticBody2D.new()
	step.name = "DegrauDoJoelho"
	step.collision_layer = 16
	step.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(64, 64)
	shape.shape = rect
	shape.position = Vector2(32, 32)
	step.add_child(shape)
	var tiles := TileMapLayer.new()
	tiles.tile_set = load("res://assets/tilesets/ruinas_tileset.tres")
	tiles.collision_enabled = false
	for c in 2:
		for r in 2:
			tiles.set_cell(Vector2i(c, r), 0, RuinTerrainArt.SOLID)
	var art := RuinTerrainArt.new()
	art.skin = "vale"
	tiles.add_child(art)
	step.add_child(tiles)
	step.position = Vector2(32.0 * step_cell.x, floor_y - 64.0)
	add_child(step)

func _make_barrier() -> StaticBody2D:
	var wall := StaticBody2D.new()
	wall.name = "ParedeDeVento"
	wall.collision_layer = 16
	wall.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 700)
	shape.shape = rect
	shape.position = Vector2(arena_x.x - 8.0, floor_y - 128.0 - 350.0)
	wall.add_child(shape)
	add_child(wall)
	return wall

func _make_light() -> Sprite2D:
	var tex := GradientTexture2D.new()
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 96
	tex.height = 96
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	g.colors = PackedColorArray([Color(0.95, 1.0, 1.0, 0.9), Color(0.45, 1.0, 0.95, 0.45), Color(0.45, 1.0, 0.95, 0.0)])
	tex.gradient = g
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var s := Sprite2D.new()
	s.texture = tex
	s.material = mat
	s.modulate.a = 0.0
	s.position = _body.position + Vector2(signf(_body.scale.x) * 34.0, -52.0)
	add_child(s)
	return s

func _motes(at: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.position = at
	p.one_shot = true
	p.amount = 70
	p.lifetime = 2.6
	p.explosiveness = 0.35
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(16, 34)
	p.direction = Vector2(-1, -0.4) # o vento da corrida leva
	p.spread = 14.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 150.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.6
	var fade := Gradient.new()
	fade.colors = PackedColorArray([Color(0.6, 1.0, 0.95, 0.9), Color(0.6, 1.0, 0.95, 0.0)])
	p.color_ramp = fade
	p.finished.connect(p.queue_free)
	add_child(p)
	p.emitting = true
