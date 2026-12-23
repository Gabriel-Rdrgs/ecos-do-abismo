extends Node2D
class_name MartaForge

## A oficina da Marta (arte MF2 a MF4, prompts_marta.md). Criada pelo NpcSpot, atrás dela, só enquanto ela está lá.
## - Praça: o abrigo, a fornalha acesa, a bigorna de cristal, a tina, as armas quebradas e o âmbar; a lanterna do poste vai
##   para o gancho. Antes de ela chegar, só a fornalha apagada (NpcSpot).
## - Mina (`at_mine`): só uma roda de fogo e uma laje de cristal numa roda de carrinho.
## O calor é do jogo: luz âmbar que treme, brasas que sobem e o som da fornalha. Origem no chão.

const FOLDER := "res://assets/sprites/world/forja/%s.png"
const ART_SCALE := 0.5 # a arte tem 2x o tamanho do jogo
const EMBER := Color(1.0, 0.62, 0.25)
const SPARK := Color(0.6, 0.98, 0.92)
const FIRE_SOUND := "res://assets/audio/sfx/ia_marta_fornalha.wav"
const FIRE_DB := -17.0
## A Praça é clara: ali a luz da brasa é menor e mais fraca que na Mina.
const LIGHT_MINE := Vector2(3.0, 0.5) # tamanho, energia
const LIGHT_SQUARE := Vector2(1.7, 0.2)
## Gancho do abrigo, onde fica a lanterna acesa.
const HOOK := Vector2(32, -54)
const LANTERN_HEIGHT := 24.0

## Meio da fornalha na Praça (a boca fica 10 px à direita dele).
const FURNACE_X := 42.0

var at_mine := false
## Onde o martelo cai (x).
var strike_x := 0.0

var _light: PointLight2D
var _sparks: CPUParticles2D

func _ready() -> void:
	if at_mine:
		_piece("bancada_mina", strike_x + 13.0)
		_piece("brasa", -44.0)
		_build_fire(Vector2(-44, -8))
	else:
		_piece("fornalha_acesa", FURNACE_X)
		_piece("abrigo", 0.0)
		_piece("suporte", -72.0)
		_piece("tina", -42.0)
		_piece("caixa", 88.0)
		_piece("bigorna", strike_x)
		_build_fire(Vector2(FURNACE_X + 10.0, -18))
		_build_lantern()
	_build_sparks()

## A faísca teal da martelada.
func spark(at: Vector2) -> void:
	_sparks.global_position = at
	_sparks.restart()
	_sparks.emitting = true

func _piece(file: String, x: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = file.to_pascal_case()
	s.texture = load(FOLDER % file)
	s.scale = Vector2.ONE * ART_SCALE
	s.position = Vector2(x, 2.0 - s.texture.get_height() * ART_SCALE / 2.0) # 2 px entram no chão
	add_child(s)
	return s

## `at`: o meio da brasa.
func _build_fire(at: Vector2) -> void:
	var fire := LIGHT_MINE if at_mine else LIGHT_SQUARE
	_light = _glow(at + Vector2(0, -6), EMBER, fire.x, fire.y)
	var flicker := create_tween().set_loops()
	for step: Array in [[0.8, 0.35], [1.1, 0.22], [0.9, 0.4], [1.0, 0.28]]:
		flicker.tween_property(_light, "energy", fire.y * float(step[0]), float(step[1])).set_trans(Tween.TRANS_SINE)
	var embers := CPUParticles2D.new()
	embers.name = "Brasas"
	embers.position = at
	embers.amount = 7
	embers.lifetime = 2.2
	embers.preprocess = 2.2
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(5, 1)
	embers.direction = Vector2.UP
	embers.spread = 14.0
	embers.gravity = Vector2(3, -5)
	embers.initial_velocity_min = 7.0
	embers.initial_velocity_max = 16.0
	embers.scale_amount_min = 0.6
	embers.scale_amount_max = 1.2
	embers.color = EMBER
	embers.color_ramp = _fade_ramp()
	add_child(embers)
	var sound := AudioStreamPlayer2D.new()
	sound.name = "SomDaFornalha"
	var loop := (load(FIRE_SOUND) as AudioStreamWAV).duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = int(loop.get_length() * loop.mix_rate)
	sound.stream = loop
	sound.bus = &"Ambience"
	sound.volume_db = FIRE_DB
	sound.max_distance = 420.0
	sound.position = at
	sound.autoplay = true
	add_child(sound)

func _build_sparks() -> void:
	_sparks = CPUParticles2D.new()
	_sparks.name = "Faiscas"
	_sparks.emitting = false
	_sparks.one_shot = true
	_sparks.explosiveness = 1.0
	_sparks.amount = 9
	_sparks.lifetime = 0.45
	_sparks.direction = Vector2.UP
	_sparks.spread = 62.0
	_sparks.gravity = Vector2(0, 240)
	_sparks.initial_velocity_min = 35.0
	_sparks.initial_velocity_max = 85.0
	_sparks.scale_amount_min = 0.6
	_sparks.scale_amount_max = 1.3
	_sparks.color = SPARK
	_sparks.color_ramp = _fade_ramp()
	_sparks.z_index = 1
	add_child(_sparks)

func _fade_ramp() -> Gradient:
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	return ramp

func _build_lantern() -> void:
	# uma lanterna da Mina: ela a trouxe de lá
	var lantern := Sprite2D.new()
	lantern.name = "Lanterna"
	lantern.texture = load("res://assets/sprites/world/cavernas/mina_lanterna.png")
	lantern.scale = Vector2.ONE * LANTERN_HEIGHT / lantern.texture.get_height()
	lantern.position = HOOK + Vector2(0, LANTERN_HEIGHT / 2.0 - 3.0)
	add_child(lantern)
	var flame := CandleFlames.new()
	flame.name = "Chama"
	flame.position = lantern.position
	flame.points = PackedVector2Array([Vector2(0, 5)])
	flame.flame_height = 5.0
	flame.glow_radius = 9.0
	add_child(flame)
	_glow(HOOK + Vector2(0, 11), Color(1.0, 0.78, 0.45), 1.0, 0.18)

func _glow(at: Vector2, color: Color, size: float, energy: float) -> PointLight2D:
	var tex := GradientTexture2D.new()
	tex.gradient = _fade_ramp()
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 128
	tex.height = 128
	var light := PointLight2D.new()
	light.texture = tex
	light.texture_scale = size
	light.color = color
	light.energy = energy
	light.position = at
	add_child(light)
	return light
