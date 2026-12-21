extends Area2D
class_name VilaFrasco

## Frasco de óleo do Lanterneiro Oco (Vila Cerrada). Voa em arco (com gravidade) e quebra no que tocar:
## no player (dano do Lanterneiro: flask_damage) ou no cenário. Onde quebra, o chão pega fogo (VilaFogo, se houver chão logo abaixo).
## É LARANJA: não dá para aparar (HurtBox.take_damage direto, sem try_parry).
## Layer 32 (ataque inimigo) / Mask 4 + 16 (HurtBox do player e cenário). Visual: Sprite2D girando
## (vila_frasco_voo.png, 4 quadros); a quebra e as chamas são do VilaFogo.

const FIRE_SCENE: PackedScene = preload("res://scenes/projectiles/vila_fogo.tscn")
## Até onde procura chão embaixo do ponto da quebra (px): mais fundo que isso (o vale), não há fogo.
const FLOOR_SEARCH := 160.0
## O raio que procura o chão começa esta altura acima da quebra (px).
const FLOOR_LIFT := 40.0
## Quadros por segundo do giro.
const SPIN_FPS := 12.0

@export var damage: int = 61
@export var fall_gravity: float = 900.0
## Some sozinho depois disso (s), se não bateu em nada.
@export var max_lifetime: float = 4.0

var velocity: Vector2 = Vector2.ZERO
var _broken: bool = false
var _age: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

## Velocidade inicial para cair em `target` em `flight_time` s (arco balístico).
static func launch_velocity(from: Vector2, target: Vector2, flight_time: float, g: float) -> Vector2:
	var t := maxf(flight_time, 0.1)
	return Vector2((target.x - from.x) / t, (target.y - from.y - 0.5 * g * t * t) / t)

func _physics_process(delta: float) -> void:
	if _broken:
		return
	velocity.y += fall_gravity * delta
	var from := global_position
	global_position += velocity * delta
	# o cenário: raio do ponto anterior ao novo (rápido demais, a Area2D sozinha atravessava o chão)
	var query := PhysicsRayQueryParameters2D.create(from, global_position, 16)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		global_position = hit["position"]
		_shatter()
		return
	_age += delta
	sprite.frame = int(_age * SPIN_FPS) % sprite.hframes
	if _age >= max_lifetime:
		queue_free()

func _on_body_entered(_body: Node2D) -> void:
	_shatter()

func _on_area_entered(area: Area2D) -> void:
	if _broken or not area is HurtBox:
		return
	(area as HurtBox).take_damage(CombatCalculator.calculate_enemy_damage(damage), global_position)
	_shatter()

## Quebra: fogo no chão logo abaixo (se houver), estilhaço e some.
func _shatter() -> void:
	if _broken:
		return
	_broken = true
	set_deferred("monitoring", false)
	sprite.visible = false
	AudioManager.play(&"vila_frasco", global_position)
	var floor_point: Variant = _floor_below()
	if floor_point != null:
		var fire := FIRE_SCENE.instantiate() as Node2D
		fire.global_position = floor_point
		get_parent().add_child.call_deferred(fire)
	queue_free()

## Ponto do chão embaixo da quebra (ou null). O raio sai de FLOOR_LIFT px acima: quando o frasco bate no
## chão ele já entrou um pouco nele, e um raio que começa dentro da forma não a enxerga.
func _floor_below() -> Variant:
	var query := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -FLOOR_LIFT), global_position + Vector2(0, FLOOR_SEARCH), 16)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return hit.get("position") if not hit.is_empty() else null
