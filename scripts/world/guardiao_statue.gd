extends Node2D
class_name GuardiaoStatue

## O Guardião vencido, na arena das Ruínas: ele encosta a testa na haste da glaive e vira pedra, como as estátuas da
## área (cena de sala, `proposta_cutscenes.md`, parte 3). Só desenho e som. Quem cria e dá o tempo é a GuardiaoArena.
## A origem fica no chão, entre os pés. Quadros: tools/art/build_guardiao_estatua.py.

signal turned_to_stone

const SHEET: Texture2D = preload("res://assets/sprites/enemy/guardiao_estatua.png")
const STONE_SHADER: Shader = preload("res://assets/shaders/guardiao_pedra.gdshader")
## (LOOK_TIME) Ele fica um instante ajoelhado antes de baixar a cabeça.
const SPRITE_SCALE := Vector2(0.5, 0.5) # a mesma do Sprite em boss_guardiao.tscn
const LOOK_TIME := 0.9
const BOW_TIME := 0.5
## Silêncio com a testa na haste, antes de a pedra começar a subir.
const REST_TIME := 0.8
const STONE_TIME := 2.8

var _sprite: Sprite2D
var _stone: ShaderMaterial

func _init() -> void:
	_stone = ShaderMaterial.new()
	_stone.shader = STONE_SHADER
	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.texture = SHEET
	_sprite.hframes = 3
	_sprite.scale = SPRITE_SCALE
	_sprite.offset = Vector2(0.0, BossGuardiaoVisuals.CELL.y / 2.0 - BossGuardiaoVisuals.BASELINE_Y)
	_sprite.material = _stone
	add_child(_sprite)

func face(direction: int) -> void:
	scale.x = -1.0 if direction < 0 else 1.0

func is_stone() -> bool:
	return float(_stone.get_shader_parameter("level")) >= 1.0

## Já estátua (voltando à sala).
func show_stone() -> void:
	_sprite.frame = 2
	_set_level(1.0)

## A cena: olha, baixa a cabeça, silêncio, e a pedra sobe dos pés ao elmo. `tint` = cor do corpo na luta.
func turn_to_stone(tint: Color) -> void:
	_set_level(0.0)
	_sprite.self_modulate = tint
	var t := create_tween()
	t.tween_interval(LOOK_TIME)
	t.tween_callback(_sprite.set_frame.bind(1))
	t.tween_interval(BOW_TIME)
	t.tween_callback(_rest_forehead)
	t.tween_interval(REST_TIME)
	t.tween_callback(func() -> void: AudioManager.play(&"guardiao_sink", global_position, -5.0))
	t.tween_method(_set_level, 0.0, 1.0, STONE_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.parallel().tween_property(_sprite, "self_modulate", Color.WHITE, STONE_TIME)
	t.tween_callback(turned_to_stone.emit)

## O facho de luz chega nele.
func catch_light(seconds: float) -> void:
	var t := create_tween()
	t.tween_property(_sprite, "self_modulate", Color(1.55, 1.5, 1.4), seconds)
	t.tween_property(_sprite, "self_modulate", Color(1.12, 1.1, 1.06), 3.0)

func _rest_forehead() -> void:
	_sprite.frame = 2
	AudioManager.play(&"rock_tick", global_position, -2.0)

func _set_level(value: float) -> void:
	_stone.set_shader_parameter("level", value)
